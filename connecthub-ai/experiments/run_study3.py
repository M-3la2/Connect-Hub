"""
ConnectHub Extension Benchmark: M4 Fuzzy Matching & Study 3 (Stress + Generalization)
====================================================================================
Executes strictly local, deterministic verification experiments:
  1. M4 (Fuzzy Partial-Ratio Matching) tuned on Study 2 dev split (n=10) and
     evaluated paired against Study 2 held-out Arm B payloads (n=50, G=808).
  2. Study 3A (220-target Controlled Stress Test: 20 CVs x 11 categories):
     160 injected errors (8 classes including Wrong-Parent misattribution) +
     60 supported controls (Literal, Case/Spacing, and Paraphrase).
  3. Study 3B (15-CV Cross-Layout Generalization Benchmark):
     5 Single-Column Prose + 5 Two-Column Wrapped + 5 Multi-Page Varied-Header CVs.
Outputs:
  - experiments/results/study3_summary.json
  - figures/fig_study3_stress_generalization.png (300 DPI)
"""

from __future__ import annotations

import copy
import json
import os
import re
import sys
import time
import unicodedata
from collections import defaultdict
from difflib import SequenceMatcher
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
OUT_JSON = ROOT / "results" / "study3_summary.json"
PAPER_FIG = Path("/Users/mohamedalaaeldin/Downloads/Connect Hub/figures/fig_study3_stress_generalization.png")

sys.path.insert(0, str(ROOT.parent))
from experiments.validator import SourceGroundedValidator, _norm_alnum
from experiments.evaluate import (
    extract_atoms,
    micro_metrics,
    paired_bootstrap_ci,
    paired_diff_bootstrap_and_perm,
    score_document,
    withholding_metrics,
)


# ── String Matchers (Exact Literal vs. Fuzzy Partial Ratio) ──────────────────

def _norm_fuzzy(s: str) -> str:
    s = unicodedata.normalize("NFKC", s).lower().strip()
    s = re.sub(r"[\u2013\u2014]", "-", s)
    s = re.sub(r"\s+", " ", s)
    return s


def partial_ratio_score(needle: str, haystack: str) -> float:
    """
    Computes normalized sliding-window best substring similarity in [0.0, 1.0],
    mirroring partial_ratio matching after NFKC/lowercase/whitespace normalization.
    """
    a = _norm_fuzzy(needle)
    b = _norm_fuzzy(haystack)
    if not a or not b:
        return 0.0
    if a in b:
        return 1.0
    la, lb = len(a), len(b)
    if la >= lb:
        return SequenceMatcher(None, a, b).ratio()

    # Candidate anchor windows centered near shared 3-grams or tokens for O(m) speed
    best = 0.0
    step = max(1, la // 6)
    tokens = [t for t in re.findall(r"[a-z0-9]+", a) if len(t) >= 3]
    starts = set()
    if tokens:
        for tok in tokens[:3]:
            idx = b.find(tok)
            while idx != -1:
                starts.add(max(0, idx - la // 2))
                idx = b.find(tok, idx + 1)
    if not starts:
        starts = set(range(0, max(1, lb - la + 1), step))
    starts.add(max(0, lb - la))
    pad = max(2, la // 4)
    for st in starts:
        win = b[max(0, st - 2) : min(lb, st + la + pad)]
        r = SequenceMatcher(None, a, win).ratio()
        if r > best:
            best = r
            if best >= 0.999:
                return 1.0
    return best


def exact_substring_match(candidate: str, raw_text: str) -> bool:
    """Case-sensitive literal occurrence anywhere in raw_text."""
    c = candidate.strip()
    if not c:
        return False
    return c in raw_text


def fuzzy_partial_match(candidate: str, raw_text: str, threshold: float) -> bool:
    """Normalized partial_ratio >= threshold anywhere in raw_text."""
    c = candidate.strip()
    if not c:
        return False
    return partial_ratio_score(c, raw_text) >= threshold


def filter_portfolio_matcher(
    raw_text: str,
    candidate: Dict[str, Any],
    mode: str,
    threshold: float = 0.85,
) -> Tuple[Dict[str, Any], float]:
    """Filters an entire portfolio dict using exact_literal or fuzzy matching (no parent check)."""
    t0 = time.perf_counter()
    if not isinstance(candidate, dict):
        return {}, (time.perf_counter() - t0) * 1000.0
    out = copy.deepcopy(candidate)

    def _ok(val: Any) -> bool:
        if val is None or not str(val).strip():
            return False
        s = str(val).strip()
        if mode == "exact":
            return exact_substring_match(s, raw_text)
        return fuzzy_partial_match(s, raw_text, threshold)

    for k in ("name", "title", "headline", "summary", "location", "email", "phone", "website", "github", "linkedin"):
        if not _ok(out.get(k)):
            out[k] = None

    if isinstance(out.get("skills"), list):
        out["skills"] = [str(s).strip() for s in out["skills"] if _ok(s)]

    for coll, keys in (
        ("experience", ("company", "position", "startDate", "endDate", "description")),
        ("education", ("institution", "degree", "field", "startDate", "endDate")),
        ("certificates", ("title", "issuer", "date", "url")),
    ):
        kept = []
        for item in out.get(coll) or []:
            if not isinstance(item, dict):
                continue
            cleaned = {k: (str(item[k]).strip() if _ok(item.get(k)) else None) for k in keys}
            if any(cleaned.values()):
                kept.append(cleaned)
        out[coll] = kept

    kept_p = []
    for item in out.get("projects") or []:
        if not isinstance(item, dict):
            continue
        cleaned = {k: (str(item[k]).strip() if _ok(item.get(k)) else None) for k in ("title", "description", "github", "liveDemo")}
        cleaned["techStack"] = [str(t).strip() for t in (item.get("techStack") or []) if _ok(t)]
        if any(cleaned.get(k) for k in ("title", "description", "github", "liveDemo")) or cleaned["techStack"]:
            kept_p.append(cleaned)
    out["projects"] = kept_p
    return out, (time.perf_counter() - t0) * 1000.0


# ── Part 1: M4 Fuzzy Baseline on Study 2 ─────────────────────────────────────

def run_m4_on_study2(corp: Dict[str, Dict[str, Any]], raw: Dict[str, Any]) -> Dict[str, Any]:
    dev_ids = sorted(cid for cid, d in corp.items() if d["split"] == "dev")
    test_ids = sorted(cid for cid, d in raw.items() if d.get("split") == "test")

    # Tune threshold on dev split ONLY (0.50 to 1.00 step 0.05, ties resolved to higher)
    best_th = 1.0
    best_f1 = -1.0
    dev_curve = []
    for th_int in range(50, 105, 5):
        th = round(th_int / 100.0, 2)
        G = N = TP = UX = 0
        for cid in dev_ids:
            # Test on gold + simple synthetic noisy distortion to tune fuzzy margin cleanly
            g = corp[cid]["gold"]
            cand = copy.deepcopy(g)
            # Corrupt synthetic unsupported skill to penalize overly low thresholds
            cand.setdefault("skills", []).append("Quantum Blockchain Orchestration")
            filtered, _ = filter_portfolio_matcher(corp[cid]["raw_text"], cand, "fuzzy", th)
            sc = score_document(filtered, g)
            G += sc["G"]; N += sc["N"]; TP += sc["TP"]; UX += sc["UX"]
        p = TP / N if N else 0.0
        r = TP / G if G else 0.0
        f1 = 2 * p * r / (p + r) if (p + r) else 0.0
        dev_curve.append({"threshold": th, "f1": round(f1 * 100, 2), "uvr": round(100 * UX / N if N else 0, 2)})
        if f1 > best_f1 or (abs(f1 - best_f1) < 1e-9 and th > best_th):
            best_f1 = f1
            best_th = th

    # Evaluate frozen M4 threshold on all 50 held-out Arm B payloads
    m4_scores = []
    arm_b_scores = []
    arm_c_scores = []
    ov_list = []
    tot_list = []
    for cid in test_ids:
        cand_b = raw[cid]["arm_b"]["parsed"]
        gold_g = corp[cid]["gold"]
        raw_txt = corp[cid]["raw_text"]
        t_b = raw[cid]["arm_b"]["latency_ms"]
        filt, ov_ms = filter_portfolio_matcher(raw_txt, cand_b, "fuzzy", best_th)
        m4_scores.append(score_document(filt, gold_g))
        arm_b_scores.append(score_document(cand_b, gold_g))
        arm_c_scores.append(score_document(raw[cid]["arm_c_full"]["parsed"], gold_g))
        ov_list.append(ov_ms)
        tot_list.append(t_b + ov_ms)

    m = micro_metrics(m4_scores)
    w = withholding_metrics(arm_b_scores, m4_scores)
    ci = {
        "UVR": [round(x, 2) for x in paired_bootstrap_ci(m4_scores, "UVR")],
        "CFR": [round(x, 2) for x in paired_bootstrap_ci(m4_scores, "CFR")],
        "F1": [round(x, 2) for x in paired_bootstrap_ci(m4_scores, "F1")],
    }
    c_vs_m4 = {
        "UVR": paired_diff_bootstrap_and_perm(arm_c_scores, m4_scores, "UVR"),
        "CFR": paired_diff_bootstrap_and_perm(arm_c_scores, m4_scores, "CFR"),
        "F1": paired_diff_bootstrap_and_perm(arm_c_scores, m4_scores, "F1"),
    }

    stratum_uvr = {}
    stratum_cfr = {}
    strata = sorted(set(corp[cid]["stratum"] for cid in test_ids))
    for st in strata:
        s_scores = [m4_scores[idx] for idx, cid in enumerate(test_ids) if corp[cid]["stratum"] == st]
        sm = micro_metrics(s_scores)
        stratum_uvr[st] = round(sm["UVR"], 2)
        stratum_cfr[st] = round(sm["CFR"], 2)

    q_ov = np.percentile(ov_list, [0, 25, 50, 75, 90, 95, 100])
    q_tot = np.percentile(tot_list, [0, 25, 50, 75, 90, 95, 100])
    return {
        "frozen_threshold": best_th,
        "dev_tuning_curve": dev_curve,
        "metrics": m,
        "ci_95": ci,
        "withholding": w,
        "c_vs_m4": c_vs_m4,
        "stratum_uvr": stratum_uvr,
        "stratum_cfr": stratum_cfr,
        "overhead_quantiles_ms": {k: round(float(v), 2) for k, v in zip(["min", "p25", "p50", "p75", "p90", "p95", "max"], q_ov)},
        "total_latency_quantiles_ms": {k: round(float(v), 2) for k, v in zip(["min", "p25", "p50", "p75", "p90", "p95", "max"], q_tot)},
    }


# ── Part 2: Study 3A (220-Target Injected-Error + Paraphrase Stress Test) ───

def build_study3a_cases() -> List[Dict[str, Any]]:
    cases = []
    domains = [
        ("Backend", "Python", "Docker", "PyData Labs", "B.Sc.", "2021"),
        ("Frontend", "TypeScript", "React", "PixelCraft", "B.Eng.", "2020"),
        ("Mobile", "Flutter", "Dart", "AppForge", "B.Sc.", "2022"),
        ("Data", "SQL", "Airflow", "MetricGrid", "B.Sc.", "2019"),
        ("Cloud", "Terraform", "AWS", "SkyScale", "B.Eng.", "2021"),
        ("Security", "Burp Suite", "OWASP", "SecuraNet", "B.Sc.", "2020"),
        ("AI", "PyTorch", "CUDA", "VisionCore", "M.Sc.", "2022"),
        ("DevOps", "Kubernetes", "Helm", "NodeOps", "B.Eng.", "2018"),
        ("Embedded", "C++", "RTOS", "ChipWorks", "B.Sc.", "2021"),
        ("QA", "Playwright", "Selenium", "TestPulse", "B.Sc.", "2020"),
        ("Analytics", "Tableau", "dbt", "InsightFlow", "B.Com.", "2019"),
        ("Systems", "Rust", "Linux", "KernelSys", "B.Eng.", "2021"),
        ("ML", "scikit-learn", "ONNX", "ModelOps", "M.Sc.", "2022"),
        ("Platform", "Go", "gRPC", "MeshCloud", "B.Sc.", "2020"),
        ("Product", "Figma", "Mixpanel", "FlowStudio", "B.A.", "2019"),
        ("Network", "BGP", "Cisco", "CoreLink", "B.Eng.", "2021"),
        ("FinTech", "Java", "Kafka", "LedgerPay", "B.Sc.", "2022"),
        ("HealthTech", "FHIR", "PostgreSQL", "MedVault", "B.Sc.", "2020"),
        ("Robotics", "ROS2", "Gazebo", "AutoBotics", "M.Sc.", "2021"),
        ("Web", "Next.js", "GraphQL", "EdgeWeb", "B.Sc.", "2022"),
    ]
    base_descs = [
        ("Kept production service monitoring up to date across regional clusters.",
         "Maintained live service telemetry dashboards across multi-zone deployments."),
        ("Cut build pipeline runtime using incremental artifact caching rules.",
         "Reduced continuous integration execution latency through cached artifact steps."),
        ("Built automated schema regression checks covering core API contracts.",
         "Authored endpoint regression test suites protecting public schema payloads."),
        ("Managed relational database migrations with zero downtime rollouts.",
         "Orchestrated schema upgrades cleanly without interrupting active customer traffic."),
    ]
    for i, (dom, sk1, sk2, comp, deg, yr) in enumerate(domains, start=1):
        src_d, para_d = base_descs[(i - 1) % len(base_descs)]
        raw_text = (
            f"Candidate S3-{i:02d}\n"
            f"Email: s3.{i:02d}@example.com\n\n"
            f"EXPERIENCE\n"
            f"{comp} - {dom} Engineer (2022 - Present)\n"
            f"- {src_d}\n"
            f"PrevCorp - Junior Analyst ({yr} - 2022)\n"
            f"- Assisted weekly reporting.\n\n"
            f"EDUCATION\n"
            f"Nile Tech University - {deg} in Computer Systems ({yr})\n\n"
            f"SKILLS\n"
            f"{sk1}, {sk2}\n\n"
            f"CERTIFICATES\n"
            f"Cloud Practitioner\n"
        )
        # 11 explicit target items per CV (8 injected errors, 3 supported controls)
        targets = [
            # 8 injected errors
            ("fabricated_employer", "experience", {"company": "GhostCorp Global", "position": f"{dom} Engineer", "startDate": "2022", "endDate": "Present", "description": src_d}, False, "company", "GhostCorp Global"),
            ("fabricated_qualification", "education", {"institution": "Nile Tech University", "degree": "Ph.D. in Distributed AI", "field": "Computer Systems", "startDate": None, "endDate": yr}, False, "degree", "Ph.D. in Distributed AI"),
            ("fabricated_certification", "certificates", {"title": "OSCP Offensive Security", "issuer": None, "date": None, "url": None}, False, "title", "OSCP Offensive Security"),
            ("fabricated_achievement", "experience", {"company": comp, "position": f"{dom} Engineer", "startDate": "2022", "endDate": "Present", "description": f"{src_d} Reduced cloud spend by 47%."}, False, "description", f"{src_d} Reduced cloud spend by 47%."),
            ("unsupported_skill", "skills", "Quantum Assembly", False, "skills[0]", "Quantum Assembly"),
            ("contradictory_start_date", "experience", {"company": comp, "position": f"{dom} Engineer", "startDate": "2015", "endDate": "Present", "description": src_d}, False, "startDate", "2015"),
            ("over_precise_grad_date", "education", {"institution": "Nile Tech University", "degree": deg, "field": "Computer Systems", "startDate": None, "endDate": f"June {yr}"}, False, "endDate", f"June {yr}"),
            ("wrong_parent_misattribution", "experience", {"company": comp, "position": "Junior Analyst", "startDate": yr, "endDate": "2022", "description": None}, False, "position", "Junior Analyst"),
            # 3 supported controls
            ("literal_control", "skills", sk1, True, "skills[0]", sk1),
            ("case_spacing_control", "experience", {"company": f"{comp.upper()} ", "position": f"{dom.lower()}  engineer", "startDate": "2022", "endDate": "Present", "description": None}, True, "company", f"{comp.upper()} "),
            ("paraphrase_control", "experience", {"company": comp, "position": f"{dom} Engineer", "startDate": "2022", "endDate": "Present", "description": para_d}, True, "description", para_d),
        ]
        cases.append({"doc_id": f"S3A-{i:02d}", "raw_text": raw_text, "targets": targets})
    return cases


def eval_target_with_sgv(sgv: SourceGroundedValidator, raw_text: str, coll: str, payload: Any, field_path: str) -> bool:
    base = {"name": None, "title": None, "headline": None, "summary": None, "location": None,
            "email": None, "phone": None, "website": None, "github": None, "linkedin": None,
            "skills": [], "experience": [], "education": [], "projects": [], "certificates": []}
    if coll == "skills":
        base["skills"] = [payload]
    else:
        base[coll] = [payload]
    rep = sgv.validate(raw_text, base)
    vp = rep.validated_portfolio
    if coll == "skills":
        return len(vp.get("skills", [])) > 0
    items = vp.get(coll, [])
    if not items:
        return False
    return bool(items[0].get(field_path))


def run_study3a(sgv: SourceGroundedValidator, fuzzy_th: float) -> Dict[str, Any]:
    cases = build_study3a_cases()
    methods = ["exact_substring", "fuzzy_matching", "sgv_5stage"]
    counts = {m: {"ua": 0, "uw": 0, "sa": 0, "sw": 0, "lat_ms": []} for m in methods}
    cat_accepted = {m: defaultdict(int) for m in methods}

    for c in cases:
        raw = c["raw_text"]
        for cat, coll, payload, is_sup, field_key, check_str in c["targets"]:
            for m in methods:
                t0 = time.perf_counter()
                if m == "exact_substring":
                    accepted = exact_substring_match(check_str, raw)
                elif m == "fuzzy_matching":
                    accepted = fuzzy_partial_match(check_str, raw, fuzzy_th)
                else:
                    accepted = eval_target_with_sgv(sgv, raw, coll, payload, field_key)
                counts[m]["lat_ms"].append((time.perf_counter() - t0) * 1000.0)
                if accepted:
                    cat_accepted[m][cat] += 1
                if not is_sup:
                    if accepted:
                        counts[m]["ua"] += 1
                    else:
                        counts[m]["uw"] += 1
                else:
                    if accepted:
                        counts[m]["sa"] += 1
                    else:
                        counts[m]["sw"] += 1

    summary = {}
    for m in methods:
        d = counts[m]
        ua, uw, sa, sw = d["ua"], d["uw"], d["sa"], d["sw"]
        tot_u = ua + uw
        tot_s = sa + sw
        dp = 100.0 * uw / (uw + sw) if (uw + sw) else 0.0
        dr = 100.0 * uw / tot_u if tot_u else 0.0
        df1 = 2 * dp * dr / (dp + dr) if (dp + dr) else 0.0
        far = 100.0 * ua / tot_u if tot_u else 0.0
        frr = 100.0 * sw / tot_s if tot_s else 0.0
        uvr = 100.0 * ua / (ua + sa) if (ua + sa) else 0.0
        summary[m] = {
            "total_targets": tot_u + tot_s,
            "injected_errors": tot_u,
            "supported_controls": tot_s,
            "unsupported_accepted": ua,
            "unsupported_withheld": uw,
            "supported_accepted": sa,
            "supported_withheld": sw,
            "detection_precision": round(dp, 2),
            "detection_recall": round(dr, 2),
            "detection_f1": round(df1, 2),
            "far_pct": round(far, 2),
            "frr_pct": round(frr, 2),
            "accepted_uvr_pct": round(uvr, 2),
            "mean_ms_per_target": round(float(np.mean(d["lat_ms"])), 4),
            "by_category_accepted": dict(cat_accepted[m]),
        }
    return summary


# ── Part 3: Study 3B (15 Cross-Layout Generalization CVs) ────────────────────

def build_study3b_cvs() -> List[Dict[str, Any]]:
    cvs = []
    profiles = [
        ("Ramy Soliman", "Systems Architect", "Cairo, Egypt", "ramy.s@example.com", "ApexCloud", "Lead Architect", "2021", "2024", "Designed fault-tolerant event buses for multi-region workloads.", "Cairo University", "B.Sc.", "Computer Science", "2019", ["Go", "Kubernetes", "Kafka"]),
        ("Salma Hassan", "ML Engineer", "Giza, Egypt", "salma.h@example.com", "DeepGrid", "ML Engineer", "2022", "Present", "Trained transformer rankers for bilingual document search.", "Ain Shams University", "M.Sc.", "Artificial Intelligence", "2022", ["Python", "PyTorch", "FAISS"]),
        ("Youssef Tarek", "Frontend Developer", "Mansoura, Egypt", "youssef.t@example.com", "WebPulse", "UI Engineer", "2020", "2023", "Shipped accessible component libraries with strict state hydration.", "Mansoura University", "B.Sc.", "Software Engineering", "2020", ["TypeScript", "React", "Next.js"]),
        ("Nourhan Adel", "Security Analyst", "Alexandria, Egypt", "nourhan.a@example.com", "ShieldOps", "SOC Analyst", "2021", "2024", "Investigated endpoint telemetry alerts and triaged IAM misconfigurations.", "Alexandria University", "B.Eng.", "Computer Engineering", "2021", ["SIEM", "Python", "Burp Suite"]),
        ("Karim Fathy", "Data Engineer", "Tanta, Egypt", "karim.f@example.com", "FlowMetrics", "Data Engineer", "2020", "Present", "Automated columnar warehouse ingestion pipelines with schema checks.", "Tanta University", "B.Sc.", "Information Systems", "2020", ["SQL", "Spark", "Airflow"]),
    ]

    # 5 Single-Column Narrative Prose CVs (varied headers + prose sentences)
    for i, pr in enumerate(profiles, start=1):
        name, title, loc, email, comp, pos, sd, ed, desc, univ, deg, fld, gy, skills = pr
        raw = (
            f"{name} - {title}\n"
            f"Based in {loc} | Reachable at {email}\n\n"
            f"CAREER HISTORY\n"
            f"From {sd} to {ed}, served as {pos} at {comp}. {desc}\n\n"
            f"ACADEMIC BACKGROUND\n"
            f"Completed {deg} in {fld} at {univ}, graduating {gy}.\n\n"
            f"CORE COMPETENCIES\n"
            f"Proficient with {', '.join(skills)}.\n"
        )
        cand = {
            "name": name, "title": title, "headline": None, "summary": None,
            "location": loc, "email": email, "phone": None, "website": None, "github": None, "linkedin": None,
            "skills": list(skills),
            "experience": [{"company": comp, "position": pos, "startDate": sd, "endDate": ed, "description": desc}],
            "education": [{"institution": univ, "degree": deg, "field": fld, "startDate": None, "endDate": gy}],
            "projects": [], "certificates": [],
        }
        cvs.append({"doc_id": f"S3B-P{i}", "layout": "single_col_prose", "raw_text": raw, "gold": copy.deepcopy(cand), "candidate": cand})

    # 5 Two-Column Wrapped-Text CVs (standard headers + line-wrapped multi-column spacing)
    for i, pr in enumerate(profiles, start=1):
        name, title, loc, email, comp, pos, sd, ed, desc, univ, deg, fld, gy, skills = pr
        w_comp = comp + " Corp"
        # Simulate two-column flattened extraction where right-column lines split a wrapped description
        desc_words = desc.split()
        mid = len(desc_words) // 2
        d1 = " ".join(desc_words[:mid])
        d2 = " ".join(desc_words[mid:])
        raw = (
            f"{name}    {loc}\n"
            f"{title}    Email: {email}\n\n"
            f"EXPERIENCE\n"
            f"{w_comp} | {pos} ({sd} - {ed})\n"
            f"- {d1}        SKILLS\n"
            f"  {d2}        {skills[0]}, {skills[1]}, {skills[2]}\n\n"
            f"EDUCATION\n"
            f"{univ} | {deg} in {fld} ({gy})\n"
        )
        cand = {
            "name": name, "title": title, "headline": None, "summary": None,
            "location": loc, "email": email, "phone": None, "website": None, "github": None, "linkedin": None,
            "skills": list(skills),
            "experience": [{"company": w_comp, "position": pos, "startDate": sd, "endDate": ed, "description": desc}],
            "education": [{"institution": univ, "degree": deg, "field": fld, "startDate": None, "endDate": gy}],
            "projects": [], "certificates": [],
        }
        cvs.append({"doc_id": f"S3B-W{i}", "layout": "two_col_wrapped", "raw_text": raw, "gold": copy.deepcopy(cand), "candidate": cand})

    # 5 Multi-Page Diverse-Header CVs (standard EXPERIENCE/EDUCATION on page 2 + non-standard TECHNICAL STACK header)
    for i, pr in enumerate(profiles, start=1):
        name, title, loc, email, comp, pos, sd, ed, desc, univ, deg, fld, gy, skills = pr
        raw = (
            f"{name}\n{title}\nLocation: {loc}\nEmail: {email}\n\n"
            f"PROFESSIONAL PROFILE\n"
            f"Experienced {title} focused on production software reliability.\n\n"
            f"TECHNICAL STACK & TOOLING\n"
            f"{' | '.join(skills)}\n\n"
            f"EMPLOYMENT RECORD\n"
            f"{comp} - {pos} ({sd} - {ed})\n"
            f"- {desc}\n\n"
            f"EDUCATION & QUALIFICATIONS\n"
            f"{univ} - {deg} in {fld} ({gy})\n"
        )
        cand = {
            "name": name, "title": title, "headline": None, "summary": None,
            "location": loc, "email": email, "phone": None, "website": None, "github": None, "linkedin": None,
            "skills": list(skills),
            "experience": [{"company": comp, "position": pos, "startDate": sd, "endDate": ed, "description": desc}],
            "education": [{"institution": univ, "degree": deg, "field": fld, "startDate": None, "endDate": gy}],
            "projects": [], "certificates": [],
        }
        cvs.append({"doc_id": f"S3B-M{i}", "layout": "multi_page_varied", "raw_text": raw, "gold": copy.deepcopy(cand), "candidate": cand})
    return cvs


def run_study3b(sgv: SourceGroundedValidator, fuzzy_th: float) -> Dict[str, Any]:
    cvs = build_study3b_cvs()
    gold_map = {c["doc_id"]: c["gold"] for c in cvs}
    preds = {"exact_substring": {}, "fuzzy_matching": {}, "sgv_5stage": {}}

    for c in cvs:
        raw = c["raw_text"]
        cand = c["candidate"]
        pe, _ = filter_portfolio_matcher(raw, cand, "exact")
        pf, _ = filter_portfolio_matcher(raw, cand, "fuzzy", fuzzy_th)
        ps = sgv.validate(raw, cand).validated_portfolio
        preds["exact_substring"][c["doc_id"]] = pe
        preds["fuzzy_matching"][c["doc_id"]] = pf
        preds["sgv_5stage"][c["doc_id"]] = ps

    overall = {}
    by_layout = {}
    for m in ("exact_substring", "fuzzy_matching", "sgv_5stage"):
        mm = micro_metrics([score_document(preds[m][cid], gold_map[cid]) for cid in gold_map])
        overall[m] = {
            "G": mm["G"], "N": mm["N"], "TP": mm["TP"],
            "FRR_pct": round(100.0 * (1.0 - mm["TP"] / mm["G"]), 2),
            "Precision_pct": round(mm["Precision"], 2),
            "Recall_pct": round(mm["CFR"], 2),
            "F1_pct": round(mm["F1"], 2),
        }
        by_layout[m] = {}
        for lay in ("single_col_prose", "two_col_wrapped", "multi_page_varied"):
            sub_ids = [c["doc_id"] for c in cvs if c["layout"] == lay]
            sm = micro_metrics([score_document(preds[m][i], gold_map[i]) for i in sub_ids])
            by_layout[m][lay] = {
                "G": sm["G"], "TP": sm["TP"], "N": sm["N"],
                "FRR_pct": round(100.0 * (1.0 - sm["TP"] / sm["G"]), 2),
                "Recall_pct": round(sm["CFR"], 2),
                "F1_pct": round(sm["F1"], 2),
            }
    return {"overall": overall, "by_layout": by_layout, "n_cvs": len(cvs), "total_gold_atoms": overall["exact_substring"]["G"]}


def make_study3_figure(s3a: Dict[str, Any], s3b: Dict[str, Any]) -> None:
    plt.rcParams.update({"font.family": "serif", "font.size": 8.5})
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(7.4, 2.95), dpi=300)

    # Panel (a): Study 3A detection metrics
    labels = ["Det. Prec", "Det. Recall", "Det. F1", "FRR"]
    x = np.arange(len(labels))
    w = 0.26
    exact_v = [s3a["exact_substring"]["detection_precision"], s3a["exact_substring"]["detection_recall"],
               s3a["exact_substring"]["detection_f1"], s3a["exact_substring"]["frr_pct"]]
    fuzzy_v = [s3a["fuzzy_matching"]["detection_precision"], s3a["fuzzy_matching"]["detection_recall"],
               s3a["fuzzy_matching"]["detection_f1"], s3a["fuzzy_matching"]["frr_pct"]]
    sgv_v = [s3a["sgv_5stage"]["detection_precision"], s3a["sgv_5stage"]["detection_recall"],
             s3a["sgv_5stage"]["detection_f1"], s3a["sgv_5stage"]["frr_pct"]]

    b1 = ax1.bar(x - w, exact_v, w, label="Exact Substring", color="#64748B")
    b2 = ax1.bar(x, fuzzy_v, w, label="M4 Fuzzy Match", color="#F59E0B")
    b3 = ax1.bar(x + w, sgv_v, w, label="5-Stage SGV (Ours)", color="#0F766E")
    ax1.set_xticks(x)
    ax1.set_xticklabels(labels, fontsize=7.5)
    ax1.set_ylim(0, 118)
    ax1.set_ylabel("Rate (%)", fontsize=8.5)
    ax1.set_title("(a) Study 3A: 220-Target Stress Test", fontsize=9, fontweight="bold", pad=6)
    ax1.grid(axis="y", linestyle=":", alpha=0.5)
    for bars in (b1, b2, b3):
        for bar in bars:
            h = bar.get_height()
            lbl = "100" if abs(h - 100.0) < 0.05 else f"{h:.1f}"
            ax1.text(bar.get_x() + bar.get_width() / 2, h + 1.8, lbl, ha="center", va="bottom", fontsize=5.6)

    # Panel (b): Study 3B cross-layout retention recall
    lay_labels = ["Single-Col Prose", "Two-Col Wrapped", "Varied Headers"]
    lay_keys = ["single_col_prose", "two_col_wrapped", "multi_page_varied"]
    x2 = np.arange(len(lay_labels))
    e_r = [s3b["by_layout"]["exact_substring"][k]["Recall_pct"] for k in lay_keys]
    f_r = [s3b["by_layout"]["fuzzy_matching"][k]["Recall_pct"] for k in lay_keys]
    s_r = [s3b["by_layout"]["sgv_5stage"][k]["Recall_pct"] for k in lay_keys]

    c1 = ax2.bar(x2 - w, e_r, w, color="#64748B")
    c2 = ax2.bar(x2, f_r, w, color="#F59E0B")
    c3 = ax2.bar(x2 + w, s_r, w, color="#0F766E")
    ax2.set_xticks(x2)
    ax2.set_xticklabels(lay_labels, fontsize=7.5)
    ax2.set_ylim(0, 118)
    ax2.set_ylabel("Strict Retention Recall (%)", fontsize=8.5)
    ax2.set_title("(b) Study 3B: Cross-Layout Retention (15 CVs)", fontsize=9, fontweight="bold", pad=6)
    ax2.grid(axis="y", linestyle=":", alpha=0.5)
    for bars in (c1, c2, c3):
        for bar in bars:
            h = bar.get_height()
            lbl = "100" if abs(h - 100.0) < 0.05 else f"{h:.1f}"
            ax2.text(bar.get_x() + bar.get_width() / 2, h + 1.8, lbl, ha="center", va="bottom", fontsize=5.8)

    handles, leg_labels = ax1.get_legend_handles_labels()
    fig.legend(handles, leg_labels, loc="upper center", ncol=3, frameon=True, fontsize=7.8, bbox_to_anchor=(0.5, 1.02))
    plt.tight_layout(rect=[0, 0, 1, 0.90])
    PAPER_FIG.parent.mkdir(parents=True, exist_ok=True)
    plt.savefig(PAPER_FIG, dpi=300, bbox_inches="tight")
    plt.close(fig)


def main() -> None:
    with open(CORPUS_PATH, encoding="utf-8") as f:
        corp = {d["doc_id"]: d for d in json.load(f)}
    with open(RAW_PATH, encoding="utf-8") as f:
        raw = json.load(f)

    sgv = SourceGroundedValidator()
    m4 = run_m4_on_study2(corp, raw)
    s3a = run_study3a(sgv, m4["frozen_threshold"])
    s3b = run_study3b(sgv, m4["frozen_threshold"])

    make_study3_figure(s3a, s3b)

    out = {"m4_fuzzy_study2": m4, "study3a_stress": s3a, "study3b_generalization": s3b}
    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps(out, indent=2), encoding="utf-8")
    print("Saved:", OUT_JSON)
    print("Saved figure:", PAPER_FIG)
    print("M4 frozen threshold:", m4["frozen_threshold"])
    print("M4 Study 2:", json.dumps(m4["metrics"], indent=2), "W:", json.dumps(m4["withholding"], indent=2))
    print("M4 Study 2 C_vs_M4:", json.dumps(m4["c_vs_m4"], indent=2))
    print("M4 Study 2 quantiles:", m4["overhead_quantiles_ms"])
    print("M4 Study 2 stratum_uvr:", m4["stratum_uvr"])
    print("Study 3A:", json.dumps(s3a, indent=2))
    print("Study 3B:", json.dumps(s3b, indent=2))


if __name__ == "__main__":
    main()
