"""
ConnectHub Experimental Evaluation, Statistical Inference & Chart Generator
=========================================================================
Computes all metrics specified in Section VI of the ConnectHub paper:
  - Accepted UVR, Correct-Field Recall (CFR), Precision, F1
  - Withholding Precision (WP), Withholding Recall (WR), False Rejection Rate (FRR)
  - Latency (median, mean, P95 total & overhead)
  - Paired Bootstrap 95% CIs (2,000 resamples) & Paired Permutation Tests
  - Per-stratum failure breakdown across all 6 strata
  - Ablation study table
  - 3 high-resolution IEEE publication figures (300 DPI PNG)
"""

from __future__ import annotations

import json
import math
import os
import re
from collections import defaultdict
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

import numpy as np

os.environ.setdefault("MPLCONFIGDIR", "/tmp/mpl_connecthub")
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = Path(__file__).parent
CORPUS_PATH = ROOT / "data" / "corpus_60.json"
RAW_PATH = ROOT / "results" / "raw_runs.json"
OUT_DIR = ROOT / "results"
FIG_DIR = OUT_DIR / "figures"


# ── Normalization & Atom Extraction ──────────────────────────────────────────

def _norm(s: Any) -> str:
    if s is None:
        return ""
    s = str(s).strip().lower()
    s = re.sub(r"[\u2013\u2014]", "-", s)
    s = re.sub(r"\s+", " ", s)
    return s


def _norm_date(s: str) -> str:
    s = _norm(s)
    month_map = {
        "january": "jan", "february": "feb", "march": "mar", "april": "apr",
        "june": "jun", "july": "jul", "august": "aug", "september": "sep",
        "october": "oct", "november": "nov", "december": "dec",
    }
    for full, abbr in month_map.items():
        s = re.sub(rf"\b{full}\b", abbr, s)
    return s


def _token_f1(a: str, b: str) -> float:
    ta = set(re.findall(r"[a-z0-9]+", _norm(a)))
    tb = set(re.findall(r"[a-z0-9]+", _norm(b)))
    if not ta or not tb:
        return 0.0
    inter = len(ta & tb)
    if inter == 0:
        return 0.0
    p = inter / len(ta)
    r = inter / len(tb)
    return 2 * p * r / (p + r)


def extract_atoms(record: Optional[Dict[str, Any]]) -> List[Tuple[str, str]]:
    """
    Flattens a portfolio dict into canonical (slot_key, value) non-null atoms.
    Preserves parent-entity association for experience, education, projects, certificates.
    """
    if not isinstance(record, dict):
        return []
    atoms: List[Tuple[str, str]] = []

    scalar_keys = [
        "name", "title", "headline", "summary", "location",
        "email", "phone", "website", "github", "linkedin",
    ]
    for k in scalar_keys:
        v = record.get(k)
        if v is not None and str(v).strip():
            atoms.append((f"scalar:{k}", str(v).strip()))

    # Skills
    skills = record.get("skills")
    if isinstance(skills, list):
        for s in skills:
            if s is not None and str(s).strip():
                atoms.append(("skill", str(s).strip()))

    # Experience (parent-anchored by company+position pair to detect misattribution!)
    exps = record.get("experience")
    if isinstance(exps, list):
        for idx, e in enumerate(exps):
            if not isinstance(e, dict):
                continue
            comp = str(e.get("company") or "").strip()
            pos = str(e.get("position") or "").strip()
            anchor = _norm(comp) or f"exp_{idx}"
            if comp:
                atoms.append((f"exp:{anchor}:company", comp))
            if pos:
                atoms.append((f"exp:{anchor}:position", pos))
            for df in ("startDate", "endDate"):
                dv = str(e.get(df) or "").strip()
                if dv:
                    role_key = _norm(pos) if pos else str(idx)
                    atoms.append((f"exp:{anchor}:{role_key}:{df}", dv))
            desc = str(e.get("description") or "").strip()
            if desc:
                role_key = _norm(pos) if pos else str(idx)
                atoms.append((f"exp:{anchor}:{role_key}:description", desc))

    # Education
    edus = record.get("education")
    if isinstance(edus, list):
        for idx, e in enumerate(edus):
            if not isinstance(e, dict):
                continue
            inst = str(e.get("institution") or "").strip()
            anchor = _norm(inst) or f"edu_{idx}"
            for k in ("institution", "degree", "field", "startDate", "endDate"):
                v = str(e.get(k) or "").strip()
                if v:
                    atoms.append((f"edu:{anchor}:{k}", v))

    # Projects
    projs = record.get("projects")
    if isinstance(projs, list):
        for idx, p in enumerate(projs):
            if not isinstance(p, dict):
                continue
            pt = str(p.get("title") or "").strip()
            anchor = _norm(pt) or f"proj_{idx}"
            for k in ("title", "description", "github", "liveDemo"):
                v = str(p.get(k) or "").strip()
                if v:
                    atoms.append((f"proj:{anchor}:{k}", v))
            ts = p.get("techStack")
            if isinstance(ts, list):
                for t in ts:
                    if t is not None and str(t).strip():
                        atoms.append((f"proj:{anchor}:tech", str(t).strip()))

    # Certificates
    certs = record.get("certificates")
    if isinstance(certs, list):
        for idx, c in enumerate(certs):
            if not isinstance(c, dict):
                continue
            ct = str(c.get("title") or "").strip()
            anchor = _norm(ct) or f"cert_{idx}"
            for k in ("title", "issuer", "date", "url"):
                v = str(c.get(k) or "").strip()
                if v:
                    atoms.append((f"cert:{anchor}:{k}", v))

    return atoms


def _atom_matches(pred_atom: Tuple[str, str], gold_atom: Tuple[str, str]) -> bool:
    pk, pv = pred_atom
    gk, gv = gold_atom
    if pk != gk:
        return False
    if pk.endswith(("startDate", "endDate", ":date")):
        return _norm_date(pv) == _norm_date(gv)
    if pk.endswith((":description", ":summary")):
        if _norm(pv) == _norm(gv):
            return True
        return _token_f1(pv, gv) >= 0.72
    if pk.endswith((":degree",)):
        # Allow punctuation difference e.g. B.Sc. vs B.Sc
        return re.sub(r"[.\s]+", "", _norm(pv)) == re.sub(r"[.\s]+", "", _norm(gv))
    return _norm(pv) == _norm(gv)


def score_document(pred_record: Optional[Dict[str, Any]], gold_record: Dict[str, Any]) -> Dict[str, int]:
    """
    One-to-one atomic field matching against gold standard.
    Returns dict with G, N, TP, UX (unsupported/contradicted).
    """
    gold_atoms = extract_atoms(gold_record)
    pred_atoms = extract_atoms(pred_record)
    G = len(gold_atoms)
    N = len(pred_atoms)

    matched_gold: set[int] = set()
    TP = 0
    for pa in pred_atoms:
        for gi, ga in enumerate(gold_atoms):
            if gi in matched_gold:
                continue
            if _atom_matches(pa, ga):
                matched_gold.add(gi)
                TP += 1
                break

    UX = N - TP
    return {"G": G, "N": N, "TP": TP, "UX": UX}


# ── Statistical Helpers ──────────────────────────────────────────────────────

def micro_metrics(doc_scores: List[Dict[str, int]]) -> Dict[str, float]:
    G = sum(d["G"] for d in doc_scores)
    N = sum(d["N"] for d in doc_scores)
    TP = sum(d["TP"] for d in doc_scores)
    UX = sum(d["UX"] for d in doc_scores)
    uvr = (100.0 * UX / N) if N > 0 else float("nan")
    cfr = (100.0 * TP / G) if G > 0 else float("nan")
    prec = (100.0 * TP / N) if N > 0 else float("nan")
    f1 = (2 * prec * cfr / (prec + cfr)) if (prec + cfr) > 0 else 0.0
    return {"G": G, "N": N, "TP": TP, "UX": UX, "UVR": uvr, "CFR": cfr, "Precision": prec, "F1": f1}


def paired_bootstrap_ci(
    scores_list: List[Dict[str, int]],
    metric_key: str,
    n_boot: int = 2000,
    seed: int = 42,
) -> Tuple[float, float]:
    rng = np.random.default_rng(seed)
    n = len(scores_list)
    vals = []
    for _ in range(n_boot):
        idx = rng.integers(0, n, size=n)
        sample = [scores_list[i] for i in idx]
        m = micro_metrics(sample)[metric_key]
        if not math.isnan(m):
            vals.append(m)
    lo, hi = np.percentile(vals, [2.5, 97.5])
    return float(lo), float(hi)


def paired_diff_bootstrap_and_perm(
    scores_a: List[Dict[str, int]],
    scores_b: List[Dict[str, int]],
    metric_key: str,
    n_boot: int = 2000,
    n_perm: int = 5000,
    seed: int = 42,
) -> Dict[str, float]:
    """Computes (metric(A) - metric(B)), 95% bootstrap CI, and two-sided paired permutation p-value."""
    obs_diff = micro_metrics(scores_a)[metric_key] - micro_metrics(scores_b)[metric_key]
    rng = np.random.default_rng(seed)
    n = len(scores_a)

    # Bootstrap CI
    boot_diffs = []
    for _ in range(n_boot):
        idx = rng.integers(0, n, size=n)
        da = [scores_a[i] for i in idx]
        db = [scores_b[i] for i in idx]
        diff = micro_metrics(da)[metric_key] - micro_metrics(db)[metric_key]
        if not math.isnan(diff):
            boot_diffs.append(diff)
    lo, hi = np.percentile(boot_diffs, [2.5, 97.5])

    # Paired permutation test (swap A and B per document with p=0.5)
    ge_count = 0
    for _ in range(n_perm):
        swaps = rng.random(n) < 0.5
        pa = [scores_b[i] if swaps[i] else scores_a[i] for i in range(n)]
        pb = [scores_a[i] if swaps[i] else scores_b[i] for i in range(n)]
        d = micro_metrics(pa)[metric_key] - micro_metrics(pb)[metric_key]
        if abs(d) >= abs(obs_diff) - 1e-12:
            ge_count += 1
    p_val = (ge_count + 1) / (n_perm + 1)
    return {"diff": float(obs_diff), "ci_lo": float(lo), "ci_hi": float(hi), "p_value": float(p_val)}


def withholding_metrics(
    b_scores: List[Dict[str, int]],
    v_scores: List[Dict[str, int]],
) -> Dict[str, float]:
    """
    Computes withholding precision (WP), withholding recall (WR), and false rejection rate (FRR)
    per Equations (3)-(4) in Section VI-A of the paper.
    """
    TP_b = sum(d["TP"] for d in b_scores)
    UX_b = sum(d["UX"] for d in b_scores)
    TP_v = sum(d["TP"] for d in v_scores)
    UX_v = sum(d["UX"] for d in v_scores)

    F = max(0, TP_b - TP_v)   # true/correct values removed
    R = max(0, UX_b - UX_v)   # unsupported/contradicted values removed
    W = F + R
    wp = (100.0 * R / W) if W > 0 else float("nan")
    wr = (100.0 * R / UX_b) if UX_b > 0 else float("nan")
    frr = (100.0 * F / TP_b) if TP_b > 0 else float("nan")
    return {"W": W, "R_removed_unsupported": R, "F_false_rejected": F, "WP": wp, "WR": wr, "FRR": frr}


# ── Charts ───────────────────────────────────────────────────────────────────

def generate_figures(
    summary: Dict[str, Any],
    stratum_uvr: Dict[str, Dict[str, float]],
    ablation_summary: Dict[str, Any],
) -> None:
    FIG_DIR.mkdir(parents=True, exist_ok=True)
    plt.rcParams.update({
        "font.family": "DejaVu Sans",
        "font.size": 10,
        "axes.titlesize": 11,
        "axes.labelsize": 10,
        "axes.edgecolor": "#333333",
        "axes.linewidth": 0.8,
    })

    methods = [
        ("arm_a", "Arm A\nPrompt-Only"),
        ("arm_b", "Arm B\nSchema-Only"),
        ("m1_self_critique", "M1\nSelf-Critique"),
        ("m2_llm_judge", "M2\nLLM-Judge\n(3.1-Lite)"),
        ("m3_lexical_only", "M3\nLexical-Only"),
        ("arm_c_full", "Arm C\nProposed SGV"),
    ]

    # ── Figure 1: Main Comparison (UVR, CFR, F1 with 95% CI) ─────────────────
    fig, axes = plt.subplots(1, 2, figsize=(11.5, 4.3), dpi=300)
    x = np.arange(len(methods))
    labels = [m[1] for m in methods]

    # Left: UVR (lower is better)
    uvrs = [summary[k]["UVR"] for k, _ in methods]
    uvr_err_lo = [summary[k]["UVR"] - summary[k]["UVR_ci"][0] for k, _ in methods]
    uvr_err_hi = [summary[k]["UVR_ci"][1] - summary[k]["UVR"] for k, _ in methods]
    colors_uvr = ["#9CA3AF", "#60A5FA", "#F59E0B", "#A78BFA", "#34D399", "#1D4ED8"]
    bars = axes[0].bar(x, uvrs, yerr=[uvr_err_lo, uvr_err_hi], capsize=4, color=colors_uvr, edgecolor="#1F2937", linewidth=0.7)
    axes[0].set_title("(a) Accepted Unsupported Value Rate (UVR %, Lower is Better)", fontweight="bold")
    axes[0].set_ylabel("Accepted UVR (%)")
    axes[0].set_xticks(x)
    axes[0].set_xticklabels(labels, fontsize=8.5)
    axes[0].grid(axis="y", linestyle="--", alpha=0.4)
    axes[0].set_ylim(0, max(uvrs) * 1.28 + 2)
    for bar, val, ehi in zip(bars, uvrs, uvr_err_hi):
        axes[0].text(bar.get_x() + bar.get_width() / 2, val + ehi + 0.55,
                     f"{val:.1f}%", ha="center", va="bottom", fontsize=8.5, fontweight="bold")

    # Right: CFR & F1 (higher is better)
    w = 0.36
    cfrs = [summary[k]["CFR"] for k, _ in methods]
    f1s = [summary[k]["F1"] for k, _ in methods]
    b1 = axes[1].bar(x - w/2, cfrs, width=w, label="Correct-Field Recall (CFR %)", color="#3B82F6", edgecolor="#1F2937", linewidth=0.7)
    b2 = axes[1].bar(x + w/2, f1s, width=w, label="Atomic Field F1 (%)", color="#10B981", edgecolor="#1F2937", linewidth=0.7)
    axes[1].set_title("(b) Correct-Field Recall & F1 Score (%, Higher is Better)", fontweight="bold")
    axes[1].set_ylabel("Score (%)")
    axes[1].set_xticks(x)
    axes[1].set_xticklabels(labels, fontsize=8.5)
    axes[1].set_ylim(max(0, min(cfrs + f1s) - 15), 106)
    axes[1].grid(axis="y", linestyle="--", alpha=0.4)
    axes[1].legend(loc="lower right", fontsize=8.5, framealpha=0.95)
    for bar, val in zip(b1, cfrs):
        axes[1].text(bar.get_x() + bar.get_width() / 2, val + 0.8, f"{val:.1f}", ha="center", va="bottom", fontsize=7.5)
    for bar, val in zip(b2, f1s):
        axes[1].text(bar.get_x() + bar.get_width() / 2, val + 0.8, f"{val:.1f}", ha="center", va="bottom", fontsize=7.5)

    plt.tight_layout()
    fig.savefig(FIG_DIR / "fig_main_comparison.png", dpi=300, bbox_inches="tight")
    plt.close(fig)

    # ── Figure 2: Per-Stratum UVR Heatmap ────────────────────────────────────
    strata_order = [
        ("clean", "Clean CVs"),
        ("fabrication_trap", "Fabrication Traps"),
        ("misattribution", "Misattribution"),
        ("over_spec_norm", "Over-Spec / Norm."),
        ("contradiction_trap", "Prior Override"),
        ("prompt_injection", "Prompt Injection"),
    ]
    mat = np.zeros((len(strata_order), len(methods)))
    for r, (sk, _) in enumerate(strata_order):
        for c, (mk, _) in enumerate(methods):
            mat[r, c] = stratum_uvr.get(sk, {}).get(mk, 0.0)

    fig, ax = plt.subplots(figsize=(9.5, 4.4), dpi=300)
    im = ax.imshow(mat, cmap="YlOrRd", aspect="auto", vmin=0, vmax=max(30.0, float(np.max(mat))))
    ax.set_xticks(np.arange(len(methods)))
    ax.set_xticklabels([m[1].replace("\n", " ") for m in methods], rotation=18, ha="right", fontsize=8.5)
    ax.set_yticks(np.arange(len(strata_order)))
    ax.set_yticklabels([s[1] for s in strata_order], fontsize=9.5)
    ax.set_title("Unsupported Value Rate (UVR %) by Failure-Mode Stratum and Method", fontweight="bold", pad=10)

    for r in range(len(strata_order)):
        for c in range(len(methods)):
            val = mat[r, c]
            txt_col = "white" if val > (np.max(mat) * 0.55) else "#111827"
            ax.text(c, r, f"{val:.1f}%", ha="center", va="center", color=txt_col, fontsize=8.5, fontweight="bold")

    cbar = fig.colorbar(im, ax=ax, fraction=0.035, pad=0.03)
    cbar.set_label("UVR (%)", fontsize=9)
    plt.tight_layout()
    fig.savefig(FIG_DIR / "fig_stratum_heatmap.png", dpi=300, bbox_inches="tight")
    plt.close(fig)

    # ── Figure 3: Faithfulness-Recall Tradeoff & Validation Latency Overhead ─
    fig, axes = plt.subplots(1, 2, figsize=(11.2, 4.2), dpi=300)

    # Left: Scatter UVR vs CFR
    markers = ["o", "s", "^", "D", "v", "*"]
    cols = ["#6B7280", "#2563EB", "#D97706", "#7C3AED", "#059669", "#DC2626"]
    for i, (mk, mlbl) in enumerate(methods):
        sz = 180 if mk == "arm_c_full" else 85
        axes[0].scatter(summary[mk]["UVR"], summary[mk]["CFR"], s=sz, marker=markers[i],
                        color=cols[i], edgecolor="#111827", linewidth=0.8, zorder=5,
                        label=mlbl.replace("\n", " "))
    axes[0].invert_xaxis()  # Left-to-right or right-to-left: lower UVR on right = better top-right
    axes[0].set_xlabel("Accepted UVR (%)  [Lower / Right is Better]")
    axes[0].set_ylabel("Correct-Field Recall (CFR %)  [Higher is Better]")
    axes[0].set_title("(a) Faithfulness vs. Coverage Frontier", fontweight="bold")
    axes[0].grid(True, linestyle="--", alpha=0.4)
    axes[0].legend(loc="lower left", fontsize=8, framealpha=0.95)

    # Right: Validation Overhead Latency (log scale ms)
    ov_methods = [
        ("m1_self_critique", "M1: Self-Critique\n(Gemini Pass 2)"),
        ("m2_llm_judge", "M2: LLM-Judge\n(Gemini 3.1 Lite)"),
        ("m3_lexical_only", "M3: Lexical-Only\n(Deterministic)"),
        ("arm_c_full", "Arm C: Proposed\n5-Stage SGV"),
    ]
    meds = [max(0.05, summary[k]["overhead_median_ms"]) for k, _ in ov_methods]
    p95s = [max(0.05, summary[k]["overhead_p95_ms"]) for k, _ in ov_methods]
    y_pos = np.arange(len(ov_methods))
    ov_cols = ["#F59E0B", "#A78BFA", "#34D399", "#1D4ED8"]
    axes[1].barh(y_pos, meds, color=ov_cols, edgecolor="#1F2937", linewidth=0.7, height=0.52)
    axes[1].axvline(2000, color="#DC2626", linestyle="--", linewidth=1.4, label="H3 Threshold (2,000 ms)")
    axes[1].set_xscale("log")
    axes[1].set_yticks(y_pos)
    axes[1].set_yticklabels([m[1] for m in ov_methods], fontsize=8.5)
    axes[1].set_xlabel("Median Validation Overhead (ms, log scale)")
    axes[1].set_title("(b) Validation Latency Overhead vs. H3 Budget", fontweight="bold")
    axes[1].set_xlim(0.05, max(max(meds) * 65, 90000))
    axes[1].grid(axis="x", linestyle="--", alpha=0.4)
    for yp, md, p95 in zip(y_pos, meds, p95s):
        if md < 10:
            lbl = f"{md:.2f} ms (P95: {p95:.2f} ms)"
        else:
            lbl = f"{md:,.0f} ms (P95: {p95/1000:.1f} s)"
        axes[1].text(md * 1.25, yp, lbl, va="center", fontsize=8, fontweight="bold")
    axes[1].legend(loc="lower right", fontsize=8.5)

    plt.tight_layout()
    fig.savefig(FIG_DIR / "fig_latency_tradeoff.png", dpi=300, bbox_inches="tight")
    plt.close(fig)


# ── Main Evaluation Pipeline ─────────────────────────────────────────────────

def main() -> None:
    corpus = {d["doc_id"]: d for d in json.loads(CORPUS_PATH.read_text(encoding="utf-8"))}
    raw_runs = json.loads(RAW_PATH.read_text(encoding="utf-8"))
    doc_ids = sorted(raw_runs.keys())
    print(f"Evaluating {len(doc_ids)} held-out CVs...")

    all_arms = [
        "arm_a", "arm_b", "m1_self_critique", "m2_llm_judge",
        "m3_lexical_only", "arm_c_full",
        "ablation_no_parent_scope", "ablation_no_injection_guard",
        "ablation_no_semantic_desc", "ablation_no_strict_skills",
    ]

    per_arm_scores: Dict[str, List[Dict[str, int]]] = {a: [] for a in all_arms}
    per_arm_stratum: Dict[str, Dict[str, List[Dict[str, int]]]] = {
        a: defaultdict(list) for a in all_arms
    }
    per_arm_lat: Dict[str, List[float]] = {a: [] for a in all_arms}
    per_arm_ov: Dict[str, List[float]] = {a: [] for a in all_arms}
    per_arm_parse_ok: Dict[str, int] = {a: 0 for a in all_arms}

    for did in doc_ids:
        gold = corpus[did]["gold"]
        stratum = corpus[did]["stratum"]
        run = raw_runs[did]
        for arm in all_arms:
            entry = run.get(arm, {})
            parsed = entry.get("parsed")
            if entry.get("parse_ok"):
                per_arm_parse_ok[arm] += 1
            sc = score_document(parsed, gold)
            per_arm_scores[arm].append(sc)
            per_arm_stratum[arm][stratum].append(sc)

            lat = entry.get("total_latency_ms", entry.get("latency_ms", 0.0))
            ov = entry.get("overhead_ms", 0.0)
            per_arm_lat[arm].append(float(lat))
            per_arm_ov[arm].append(float(ov))

    summary: Dict[str, Any] = {}
    for arm in all_arms:
        m = micro_metrics(per_arm_scores[arm])
        uvr_ci = paired_bootstrap_ci(per_arm_scores[arm], "UVR")
        cfr_ci = paired_bootstrap_ci(per_arm_scores[arm], "CFR")
        f1_ci = paired_bootstrap_ci(per_arm_scores[arm], "F1")
        lats = np.array(per_arm_lat[arm])
        ovs = np.array(per_arm_ov[arm])
        rec = {
            **m,
            "parse_rate_pct": round(100.0 * per_arm_parse_ok[arm] / len(doc_ids), 2),
            "UVR_ci": [round(uvr_ci[0], 2), round(uvr_ci[1], 2)],
            "CFR_ci": [round(cfr_ci[0], 2), round(cfr_ci[1], 2)],
            "F1_ci": [round(f1_ci[0], 2), round(f1_ci[1], 2)],
            "latency_median_ms": round(float(np.median(lats)), 2),
            "latency_mean_ms": round(float(np.mean(lats)), 2),
            "latency_p95_ms": round(float(np.percentile(lats, 95)), 2),
            "overhead_median_ms": round(float(np.median(ovs)), 3),
            "overhead_p95_ms": round(float(np.percentile(ovs, 95)), 3),
        }
        if arm not in ("arm_a", "arm_b"):
            rec["withholding"] = withholding_metrics(per_arm_scores["arm_b"], per_arm_scores[arm])
        summary[arm] = rec

    # Paired comparisons
    contrasts = {}
    for name, a1, a2 in [
        ("C_vs_B", "arm_c_full", "arm_b"),
        ("B_vs_A", "arm_b", "arm_a"),
        ("C_vs_M1", "arm_c_full", "m1_self_critique"),
        ("C_vs_M2", "arm_c_full", "m2_llm_judge"),
        ("C_vs_M3", "arm_c_full", "m3_lexical_only"),
    ]:
        contrasts[name] = {
            k: paired_diff_bootstrap_and_perm(per_arm_scores[a1], per_arm_scores[a2], k)
            for k in ("UVR", "CFR", "F1")
        }

    # Per-stratum UVR & CFR
    stratum_uvr: Dict[str, Dict[str, float]] = defaultdict(dict)
    stratum_cfr: Dict[str, Dict[str, float]] = defaultdict(dict)
    for st in sorted({corpus[d]["stratum"] for d in doc_ids}):
        for arm in all_arms:
            sm = micro_metrics(per_arm_stratum[arm][st])
            stratum_uvr[st][arm] = round(sm["UVR"], 2)
            stratum_cfr[st][arm] = round(sm["CFR"], 2)

    # Joint hypothesis check (H1, H2, H3)
    h1_pass = contrasts["C_vs_B"]["UVR"]["diff"] < 0 and contrasts["C_vs_B"]["UVR"]["p_value"] < 0.05
    h2_pass = contrasts["C_vs_B"]["CFR"]["diff"] > -5.0
    h3_pass = summary["arm_c_full"]["overhead_median_ms"] <= 2000.0

    report = {
        "n_test_cvs": len(doc_ids),
        "summary": summary,
        "paired_contrasts": contrasts,
        "stratum_uvr": dict(stratum_uvr),
        "stratum_cfr": dict(stratum_cfr),
        "hypotheses": {
            "H1_uvr_reduction_significant": h1_pass,
            "H2_cfr_within_5pp": h2_pass,
            "H3_overhead_within_2000ms": h3_pass,
            "joint_success": h1_pass and h2_pass and h3_pass,
        },
    }

    out_json = OUT_DIR / "evaluation_summary.json"
    out_json.write_text(json.dumps(report, indent=2), encoding="utf-8")

    # Generate figures
    generate_figures(summary, stratum_uvr, summary)

    # Print clean summary table
    print("\n=== MAIN EXPERIMENTAL RESULTS (n = %d Held-Out CVs) ===" % len(doc_ids))
    print(f"{'Method':<26} {'Parse%':>6} {'UVR% ↓':>8} {'CFR% ↑':>8} {'Prec% ↑':>8} {'F1% ↑':>8} {'Ov.Med(ms)':>11}")
    print("-" * 82)
    for arm in all_arms:
        s = summary[arm]
        print(f"{arm:<26} {s['parse_rate_pct']:6.1f} {s['UVR']:8.2f} {s['CFR']:8.2f} "
              f"{s['Precision']:8.2f} {s['F1']:8.2f} {s['overhead_median_ms']:11.2f}")

    print("\n=== PAIRED CONTRAST: Arm C vs Arm B ===")
    for k in ("UVR", "CFR", "F1"):
        c = contrasts["C_vs_B"][k]
        print(f"  Delta {k}: {c['diff']:+.2f} pp (95% CI [{c['ci_lo']:+.2f}, {c['ci_hi']:+.2f}], p={c['p_value']:.4f})")
    print("Hypotheses:", report["hypotheses"])
    print(f"\nSaved JSON report -> {out_json}")
    print(f"Saved figures -> {FIG_DIR}")


if __name__ == "__main__":
    main()
