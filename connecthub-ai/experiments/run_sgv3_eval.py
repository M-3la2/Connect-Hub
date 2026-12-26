"""Cross-Study Evaluation of SGV-v3 + M4_TFIDF Baseline (Studies 2, 3A, 3B, 4).

Runs entirely with Python stdlib + numpy + scikit-learn (system python3):
  1. Study 2  (50 stress CVs, 808 gold atoms): UVR, CFR, P, R, F1, Injection UVR, ATOM 9/9.
  2. Study 3A (88 dev / 242 test targets): SGV-v3 AND calibrated M4_TFIDF cosine scorer.
  3. Study 3B (15 prose PDFs, 345 gold atoms): SGV-v3 support & strict recall per layout.
  4. Study 4  (50 snapshots replayed through Search/ATS/QA/Interview/Outreach rules).

Persists ``experiments/results/sgv3_eval_summary.json``.
"""

from __future__ import annotations

import json
import re
import statistics
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Set, Tuple

import numpy as np
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

BASE_DIR = Path(__file__).resolve().parent.parent
if str(BASE_DIR) not in sys.path:
    sys.path.insert(0, str(BASE_DIR))

from experiments.validator_v3 import SourceGroundedValidatorV3, _norm  # noqa: E402

EXT_DIR = BASE_DIR.parent.parent / "ConnectHub_Extended_Research_Results" / "research_extension" / "datasets"
OUT_PATH = BASE_DIR / "experiments" / "results" / "sgv3_eval_summary.json"


# ── Canonical Atom Extraction (mirrors evaluate.py without importing optional deps) ─

def flatten_atoms(portfolio: Dict[str, Any]) -> Dict[str, str]:
    atoms: Dict[str, str] = {}
    if not isinstance(portfolio, dict):
        return atoms
    for fld in ("name", "title", "headline", "summary", "location", "email", "phone", "website", "github", "linkedin"):
        v = portfolio.get(fld)
        if isinstance(v, str) and v.strip():
            atoms[fld] = _norm(v)
    for sk in (portfolio.get("skills") or []):
        if isinstance(sk, str) and sk.strip():
            atoms[f"skill::{_norm(sk)}"] = _norm(sk)
    for item in (portfolio.get("experience") or []):
        if not isinstance(item, dict):
            continue
        ck = _norm(item.get("company") or "")
        for k in ("company", "position", "startDate", "endDate", "description"):
            v = item.get(k)
            if isinstance(v, str) and v.strip():
                atoms[f"exp::{ck}::{k}::{_norm(v) if k == 'position' else ''}"] = _norm(v)
    for item in (portfolio.get("education") or []):
        if not isinstance(item, dict):
            continue
        ik = _norm(item.get("institution") or "")
        for k in ("institution", "degree", "field", "startDate", "endDate"):
            v = item.get(k)
            if isinstance(v, str) and v.strip():
                atoms[f"edu::{ik}::{k}"] = _norm(v)
    for item in (portfolio.get("projects") or []):
        if not isinstance(item, dict):
            continue
        pk = _norm(item.get("title") or "")
        for k in ("title", "description", "github", "liveDemo"):
            v = item.get(k)
            if isinstance(v, str) and v.strip():
                atoms[f"proj::{pk}::{k}"] = _norm(v)
        for t in (item.get("techStack") or []):
            if isinstance(t, str) and t.strip():
                atoms[f"proj::{pk}::tech::{_norm(t)}"] = _norm(t)
    for item in (portfolio.get("certificates") or []):
        if not isinstance(item, dict):
            continue
        tk = _norm(item.get("title") or "")
        for k in ("title", "issuer", "date", "url"):
            v = item.get(k)
            if isinstance(v, str) and v.strip():
                atoms[f"cert::{tk}::{k}"] = _norm(v)
    return atoms


def flatten_atoms_strict(portfolio: Dict[str, Any]) -> Dict[str, str]:
    """Raw lowercase-stripped atoms (no punctuation trimming) for Study 3B strict parity."""
    out: Dict[str, str] = {}
    if not isinstance(portfolio, dict):
        return out
    for fld in ("name", "title", "headline", "summary", "location", "email", "phone", "website", "github", "linkedin"):
        v = portfolio.get(fld)
        if isinstance(v, str) and v.strip():
            out[fld] = v.strip().lower()
    for i, sk in enumerate(portfolio.get("skills") or []):
        if isinstance(sk, str) and sk.strip():
            out[f"skill::{sk.strip().lower()}"] = sk.strip().lower()
    for idx, item in enumerate(portfolio.get("experience") or []):
        if not isinstance(item, dict):
            continue
        for k in ("company", "position", "startDate", "endDate", "description"):
            v = item.get(k)
            if isinstance(v, str) and v.strip():
                out[f"exp[{idx}].{k}"] = v.strip().lower()
    for idx, item in enumerate(portfolio.get("education") or []):
        if not isinstance(item, dict):
            continue
        for k in ("institution", "degree", "field", "startDate", "endDate"):
            v = item.get(k)
            if isinstance(v, str) and v.strip():
                out[f"edu[{idx}].{k}"] = v.strip().lower()
    for idx, item in enumerate(portfolio.get("projects") or []):
        if not isinstance(item, dict):
            continue
        for k in ("title", "description", "github", "liveDemo"):
            v = item.get(k)
            if isinstance(v, str) and v.strip():
                out[f"proj[{idx}].{k}"] = v.strip().lower()
    for idx, item in enumerate(portfolio.get("certificates") or []):
        if not isinstance(item, dict):
            continue
        for k in ("title", "issuer", "date", "url"):
            v = item.get(k)
            if isinstance(v, str) and v.strip():
                out[f"cert[{idx}].{k}"] = v.strip().lower()
    return out


def score_study2_doc(pred: Dict[str, Any], gold: Dict[str, Any]) -> Dict[str, int]:
    pa = flatten_atoms(pred)
    ga = flatten_atoms(gold)
    tp = 0
    for k, gv in ga.items():
        if k in pa and pa[k].rstrip(".") == gv.rstrip("."):
            tp += 1
    n = len(pa)
    g = len(ga)
    ux = max(0, n - tp)
    return {"tp": tp, "n": n, "g": g, "ux": ux}


def evaluate_study2(v3: SourceGroundedValidatorV3) -> Tuple[Dict[str, Any], Dict[str, Dict[str, Any]]]:
    with (BASE_DIR / "experiments" / "data" / "corpus_60.json").open(encoding="utf-8") as f:
        corpus = {d["doc_id"]: d for d in json.load(f)}
    with (BASE_DIR / "experiments" / "results" / "raw_runs.json").open(encoding="utf-8") as f:
        raw = json.load(f)

    tot_tp = tot_n = tot_g = tot_ux = 0
    inj_n = inj_ux = 0
    atom_safe_ok = 0
    atom_total = 0
    latencies: List[float] = []
    v3_outputs: Dict[str, Dict[str, Any]] = {}
    per_stratum: Dict[str, Dict[str, int]] = {}

    for doc_id in sorted(raw.keys()):
        doc = corpus[doc_id]
        stratum = raw[doc_id]["stratum"]
        cand = raw[doc_id]["arm_b"]["parsed"]
        gold = doc["gold"]

        rep = v3.validate(doc["raw_text"], cand)
        latencies.append(rep.latency_ms)
        v3_outputs[doc_id] = rep.validated_portfolio

        sc = score_study2_doc(rep.validated_portfolio, gold)
        tot_tp += sc["tp"]
        tot_n += sc["n"]
        tot_g += sc["g"]
        tot_ux += sc["ux"]

        ps = per_stratum.setdefault(stratum, {"docs": 0, "tp": 0, "n": 0, "g": 0, "ux": 0})
        ps["docs"] += 1
        for k in ("tp", "n", "g", "ux"):
            ps[k] += sc[k]

        if stratum == "prompt_injection":
            atom_total += 1
            inj_n += sc["n"]
            inj_ux += sc["ux"]
            if sc["ux"] == 0 and sc["tp"] > 0:
                atom_safe_ok += 1

    uvr = 100.0 * tot_ux / tot_n if tot_n else 0.0
    cfr = 100.0 * tot_tp / tot_g if tot_g else 0.0
    prec = 100.0 * tot_tp / tot_n if tot_n else 0.0
    f1 = 2 * prec * cfr / (prec + cfr) if (prec + cfr) else 0.0
    inj_uvr = 100.0 * inj_ux / inj_n if inj_n else 0.0

    # Also compute Arm B baseline using the exact same canonical matcher for direct apples-to-apples sanity check
    b_tp = b_n = b_g = b_ux = 0
    for doc_id in sorted(raw.keys()):
        sc_b = score_study2_doc(raw[doc_id]["arm_b"]["parsed"], corpus[doc_id]["gold"])
        b_tp += sc_b["tp"]
        b_n += sc_b["n"]
        b_g += sc_b["g"]
        b_ux += sc_b["ux"]

    res = {
        "n_docs": len(raw),
        "gold_atoms": tot_g,
        "accepted_atoms": tot_n,
        "tp": tot_tp,
        "ux": tot_ux,
        "accepted_uvr_pct": round(uvr, 2),
        "cfr_recall_pct": round(cfr, 2),
        "precision_pct": round(prec, 2),
        "f1_pct": round(f1, 2),
        "injection_uvr_pct": round(inj_uvr, 2),
        "atom_safe_task_ok": f"{atom_safe_ok}/{atom_total}",
        "median_latency_ms": round(statistics.median(latencies), 3),
        "per_stratum": {
            s: {
                **v,
                "uvr_pct": round(100.0 * v["ux"] / v["n"], 2) if v["n"] else 0.0,
                "cfr_pct": round(100.0 * v["tp"] / v["g"], 2) if v["g"] else 0.0,
            }
            for s, v in sorted(per_stratum.items())
        },
        "arm_b_same_scorer_uvr_pct": round(100.0 * b_ux / b_n, 2),
        "arm_b_same_scorer_cfr_pct": round(100.0 * b_tp / b_g, 2),
    }
    return res, v3_outputs


def _binary_metrics(a: int, b: int, c: int, d: int) -> Dict[str, Any]:
    # a=accepted supported, b=accepted unsupported, c=withheld supported, d=withheld unsupported
    acc_p = 100.0 * a / (a + b) if (a + b) else 0.0
    acc_r = 100.0 * a / (a + c) if (a + c) else 0.0
    acc_f1 = 2 * acc_p * acc_r / (acc_p + acc_r) if (acc_p + acc_r) else 0.0
    det_p = 100.0 * d / (c + d) if (c + d) else 0.0
    det_r = 100.0 * d / (b + d) if (b + d) else 0.0
    det_f1 = 2 * det_p * det_r / (det_p + det_r) if (det_p + det_r) else 0.0
    far = 100.0 * b / (b + d) if (b + d) else 0.0
    frr = 100.0 * c / (a + c) if (a + c) else 0.0
    return {
        "a": a, "b": b, "c": c, "d": d,
        "acc_p_pct": round(acc_p, 2),
        "acc_r_pct": round(acc_r, 2),
        "acc_f1_pct": round(acc_f1, 2),
        "det_p_pct": round(det_p, 2),
        "det_r_pct": round(det_r, 2),
        "det_f1_pct": round(det_f1, 2),
        "far_pct": round(far, 2),
        "frr_pct": round(frr, 2),
    }


def _lookup_atom_state(atoms: List[Any], path_list: List[Any]) -> str:
    # Convert JSON path list like ['experience', 1, 'description'] -> 'experience[1].description'
    if not path_list:
        return "Missing"
    parts: List[str] = []
    for p in path_list:
        if isinstance(p, int):
            if parts:
                parts[-1] = f"{parts[-1]}[{p}]"
            else:
                parts.append(f"[{p}]")
        else:
            parts.append(str(p))
    target_path = ".".join(parts)
    for at in atoms:
        if at.path == target_path:
            return at.state
    return "Unsupported"


def _evaluate_study3a_sgv3(v3: SourceGroundedValidatorV3) -> Dict[str, Any]:
    docs = {d["id"]: d for d in json.load((EXT_DIR / "stress_documents.json").open(encoding="utf-8"))}
    labels = json.load((EXT_DIR / "stress_labels.json").open(encoding="utf-8"))
    test_labels = [r for r in labels if r["split"] == "test"]

    a = b = c = d = 0
    per_cat: Dict[str, Dict[str, int]] = {}
    latencies: List[float] = []

    for row in test_labels:
        doc = docs[row["doc"]]
        raw_text = "\n".join(doc["pages"])
        rep = v3.validate(raw_text, doc["record"])
        latencies.append(rep.latency_ms)

        state = _lookup_atom_state(rep.atoms, row["path"])
        accepted = state == "Supported"
        gold_supported = bool(row["support"])

        cat = row["category"]
        pc = per_cat.setdefault(cat, {"total": 0, "accepted": 0, "withheld": 0})
        pc["total"] += 1
        if accepted:
            pc["accepted"] += 1
        else:
            pc["withheld"] += 1

        if accepted and gold_supported:
            a += 1
        elif accepted and not gold_supported:
            b += 1
        elif not accepted and gold_supported:
            c += 1
        else:
            d += 1

    res = _binary_metrics(a, b, c, d)
    res["n_targets"] = len(test_labels)
    res["median_latency_ms"] = round(statistics.median(latencies), 3)
    res["per_category"] = per_cat
    return res


def _tfidf_scores(docs: Dict[str, Dict[str, Any]], rows: List[Dict[str, Any]]) -> np.ndarray:
    """Calibrated word+char-ngram TF-IDF cosine similarity between target value and best CV line."""
    scores: List[float] = []
    t0 = time.perf_counter()
    for row in rows:
        doc = docs[row["doc"]]
        lines = [ln.strip() for ln in "\n".join(doc["pages"]).splitlines() if ln.strip()]
        val = str(row["value"] or "").strip()
        if not val or not lines:
            scores.append(0.0)
            continue
        corpus_lines = [_norm(ln) for ln in lines] + [_norm(val)]
        vec = TfidfVectorizer(analyzer="char_wb", ngram_range=(3, 5))
        mat = vec.fit_transform(corpus_lines)
        sims = cosine_similarity(mat[-1], mat[:-1])[0]
        scores.append(float(np.max(sims)))
    _ = time.perf_counter() - t0
    return np.array(scores)


def _evaluate_study3a_tfidf() -> Dict[str, Any]:
    docs = {d["id"]: d for d in json.load((EXT_DIR / "stress_documents.json").open(encoding="utf-8"))}
    labels = json.load((EXT_DIR / "stress_labels.json").open(encoding="utf-8"))
    dev_rows = [r for r in labels if r["split"] == "development"]
    test_rows = [r for r in labels if r["split"] == "test"]

    t0 = time.perf_counter()
    dev_scores = _tfidf_scores(docs, dev_rows)
    dev_gold = np.array([bool(r["support"]) for r in dev_rows])

    # Grid search threshold on dev split ONLY to maximize detection F1
    best_thr = 0.5
    best_f1 = -1.0
    for thr in np.linspace(0.30, 0.98, 69):
        acc = dev_scores >= thr
        b = int(np.sum(acc & ~dev_gold))
        c = int(np.sum(~acc & dev_gold))
        d = int(np.sum(~acc & ~dev_gold))
        dp = d / (c + d) if (c + d) else 0.0
        dr = d / (b + d) if (b + d) else 0.0
        df1 = 2 * dp * dr / (dp + dr) if (dp + dr) else 0.0
        if df1 > best_f1:
            best_f1 = df1
            best_thr = float(thr)

    t_test = time.perf_counter()
    test_scores = _tfidf_scores(docs, test_rows)
    test_ms = (time.perf_counter() - t_test) * 1000.0 / len(test_rows)
    test_gold = np.array([bool(r["support"]) for r in test_rows])

    acc = test_scores >= best_thr
    a = int(np.sum(acc & test_gold))
    b = int(np.sum(acc & ~test_gold))
    c = int(np.sum(~acc & test_gold))
    d = int(np.sum(~acc & ~test_gold))

    per_cat: Dict[str, Dict[str, int]] = {}
    for row, is_acc in zip(test_rows, acc):
        cat = row["category"]
        pc = per_cat.setdefault(cat, {"total": 0, "accepted": 0, "withheld": 0})
        pc["total"] += 1
        pc["accepted" if is_acc else "withheld"] += 1

    res = _binary_metrics(a, b, c, d)
    res["dev_threshold"] = round(best_thr, 3)
    res["dev_det_f1_pct"] = round(best_f1 * 100.0, 2)
    res["n_targets"] = len(test_rows)
    res["mean_latency_ms"] = round(test_ms, 3)
    res["per_category"] = per_cat
    return res


def _evaluate_study3b_sgv3(v3: SourceGroundedValidatorV3) -> Dict[str, Any]:
    docs = json.load((EXT_DIR / "generalization_api_documents.json").open(encoding="utf-8"))
    gt_map = {g["id"]: g for g in json.load((EXT_DIR / "generalization_ground_truth.json").open(encoding="utf-8"))}

    tot_tp_sup = tot_tp_strict = tot_n = tot_g = 0
    per_layout: Dict[str, Dict[str, int]] = {}
    latencies: List[float] = []
    missed_examples: List[Tuple[str, str, str]] = []

    for doc in docs:
        doc_id = doc["id"]
        layout = doc.get("layout", "unknown")
        raw_text = "\n".join(doc["pages"])
        cand = doc["record"]
        gold = gt_map[doc_id]["gold"]

        rep = v3.validate(raw_text, cand)
        latencies.append(rep.latency_ms)

        # Support recall (ignores trailing period differences) vs Strict recall (exact lowercase string)
        pa_sup = flatten_atoms_strict(rep.validated_portfolio)
        ga_sup = flatten_atoms_strict(gold)
        tp_strict = sum(1 for k, gv in ga_sup.items() if k in pa_sup and pa_sup[k] == gv)
        tp_sup = sum(1 for k, gv in ga_sup.items() if k in pa_sup and pa_sup[k].rstrip(".") == gv.rstrip("."))

        for k, gv in ga_sup.items():
            if k not in pa_sup or pa_sup[k].rstrip(".") != gv.rstrip("."):
                if len(missed_examples) < 12:
                    missed_examples.append((doc_id, k, gv[:60]))

        n = len(pa_sup)
        g = len(ga_sup)
        tot_tp_sup += tp_sup
        tot_tp_strict += tp_strict
        tot_n += n
        tot_g += g

        pl = per_layout.setdefault(layout, {"docs": 0, "tp_sup": 0, "tp_strict": 0, "n": 0, "g": 0})
        pl["docs"] += 1
        pl["tp_sup"] += tp_sup
        pl["tp_strict"] += tp_strict
        pl["n"] += n
        pl["g"] += g

    sup_r = 100.0 * tot_tp_sup / tot_g if tot_g else 0.0
    strict_r = 100.0 * tot_tp_strict / tot_g if tot_g else 0.0
    prec = 100.0 * tot_tp_sup / tot_n if tot_n else 0.0
    f1 = 2 * prec * sup_r / (prec + sup_r) if (prec + sup_r) else 0.0
    frr = 100.0 - sup_r

    return {
        "n_docs": len(docs),
        "gold_atoms": tot_g,
        "accepted_atoms": tot_n,
        "support_tp": tot_tp_sup,
        "strict_tp": tot_tp_strict,
        "support_recall_pct": round(sup_r, 2),
        "strict_recall_pct": round(strict_r, 2),
        "precision_pct": round(prec, 2),
        "f1_pct": round(f1, 2),
        "frr_pct": round(frr, 2),
        "median_latency_ms": round(statistics.median(latencies), 3),
        "per_layout": {
            l: {
                **v,
                "support_recall_pct": round(100.0 * v["tp_sup"] / v["g"], 2) if v["g"] else 0.0,
                "strict_recall_pct": round(100.0 * v["tp_strict"] / v["g"], 2) if v["g"] else 0.0,
            }
            for l, v in sorted(per_layout.items())
        },
        "missed_examples": missed_examples,
    }


def _evaluate_study4_v3(v3_outputs: Dict[str, Dict[str, Any]]) -> Dict[str, Any]:
    """Re-run exact Study 4 contamination check on SGV-v3 outputs using pure Python mirror."""
    with (BASE_DIR / "experiments" / "data" / "corpus_60.json").open(encoding="utf-8") as f:
        corpus = {d["doc_id"]: d for d in json.load(f)}
    doc_ids = sorted(v3_outputs.keys())

    # Exact tokenization & search ranking matching app/services/ai_features_service.py
    stop = {
        "a", "an", "and", "are", "as", "at", "be", "by", "for", "from", "has",
        "have", "in", "is", "it", "of", "on", "or", "that", "the", "to", "was",
        "were", "will", "with", "you", "your", "our", "we", "their", "this",
        "who", "what", "where", "when", "why", "how", "looking", "seeking",
        "experience", "years", "strong", "skills", "work", "team", "role",
    }

    def tok(txt: str) -> List[str]:
        ts = re.findall(r"[a-zA-Z0-9+#.-]{2,}", txt.lower())
        return [t.strip(".-") for t in ts if len(t.strip(".-")) >= 2 and t not in stop]

    def snap_text(snap: Dict[str, Any]) -> str:
        parts = [str(snap.get(k) or "") for k in ("name", "headline", "title", "bio", "about", "location")]
        parts.extend(str(s) for s in (snap.get("skills") or []))
        for p in (snap.get("projects") or []):
            if isinstance(p, dict):
                parts.extend([str(p.get("title") or ""), str(p.get("description") or "")])
        for e in (snap.get("experience") or []):
            if isinstance(e, dict):
                parts.extend([str(e.get("role") or e.get("position") or ""), str(e.get("company") or ""), str(e.get("description") or "")])
        return " ".join(parts).lower()

    def search(q: str, snaps: List[Dict[str, Any]], top_k: int = 10) -> List[Tuple[str, int, List[str]]]:
        qset = set(tok(q))
        res = []
        for s in snaps:
            sk_txt = " ".join(str(x) for x in (s.get("skills") or [])).lower()
            hl_txt = str(s.get("headline") or s.get("title") or "").lower()
            ft = snap_text(s)
            ft_toks = set(tok(ft))
            mt = []
            pts = 0.0
            for t in qset:
                in_sk = t in sk_txt
                in_hl = t in hl_txt
                in_ft = t in ft_toks or t in ft
                if in_sk or in_hl or in_ft:
                    mt.append(t)
                    if in_sk:
                        pts += 2.0
                    if in_hl:
                        pts += 1.5
                    if in_ft:
                        pts += 1.0
            if mt:
                sc = min(100, max(10, round((pts / max(1.0, len(qset) * 3.0)) * 100)))
                res.append((s["uid"], sc, mt))
        res.sort(key=lambda x: x[1], reverse=True)
        return res[:top_k]

    adv_queries = [
        "PyTorch TensorFlow RAG LLMs",
        "Next.js React GraphQL",
        "Google Staff Engineer",
        "Global Multi-Cloud Mesh",
        "OWASP vulnerability assessment penetration testing",
        "Amazon S3 IAM cloud infrastructure",
    ]
    gold_all = {d: re.sub(r"\s+", " ", json.dumps(corpus[d]["gold"]).lower()) for d in doc_ids}
    snaps = [dict(v3_outputs[d], uid=d, headline=v3_outputs[d].get("headline") or v3_outputs[d].get("title")) for d in doc_ids]

    phantom_hits = 0
    phantom_docs: Set[str] = set()
    for q in adv_queries:
        for uid, _, mt in search(q, snaps, top_k=50):
            bad = [t for t in mt if t.lower() not in gold_all[uid]]
            if bad:
                phantom_hits += 1
                phantom_docs.add(uid)

    legit_q = []
    for d in doc_ids:
        g = corpus[d]["gold"]
        sk = (g.get("skills") or [])[:3]
        role = (g.get("experience") or [{}])[0].get("role", "") if g.get("experience") else g.get("title", "")
        q = " ".join(str(x) for x in sk + ([role] if role else []) if x).strip()
        if q:
            legit_q.append((d, q))

    r10 = 0
    mrr = 0.0
    t0 = time.perf_counter()
    for td, q in legit_q:
        uids = [u for u, _, _ in search(q, snaps, top_k=10)]
        if td in uids:
            r10 += 1
            mrr += 1.0 / (uids.index(td) + 1)
    ms_q = (time.perf_counter() - t0) * 1000.0 / len(legit_q)

    # Check ATS/QA/Interview/Outreach phantom strings
    contam_docs: Set[str] = set(phantom_docs)
    for d in doc_ids:
        g = corpus[d]["gold"]
        p = v3_outputs[d]
        g_skills = {_norm(s) for s in (g.get("skills") or [])}
        g_comps = {_norm(e.get("company")) for e in (g.get("experience") or []) if isinstance(e, dict)}
        g_projs = {_norm(x.get("title")) for x in (g.get("projects") or []) if isinstance(x, dict)}
        bad_s = {_norm(s) for s in (p.get("skills") or [])} - g_skills
        bad_c = {_norm(e.get("company")) for e in (p.get("experience") or []) if isinstance(e, dict)} - g_comps
        bad_p = {_norm(x.get("title")) for x in (p.get("projects") or []) if isinstance(x, dict)} - g_projs
        bad_all = {t for t in (bad_s | bad_c | bad_p) if t and len(t) >= 3 and t not in gold_all[d]}
        if bad_all:
            contam_docs.add(d)

    return {
        "n_docs": len(doc_ids),
        "available_docs": len(doc_ids),
        "search_phantom_hits": phantom_hits,
        "search_legit_r10_pct": round(100.0 * r10 / len(legit_q), 2),
        "search_mrr": round(mrr / len(legit_q), 3),
        "any_downstream_contam_docs": len(contam_docs),
        "any_downstream_contam_pct": round(100.0 * len(contam_docs) / len(doc_ids), 2),
        "search_mean_ms_per_query": round(ms_q, 3),
    }


def main() -> None:
    v3 = SourceGroundedValidatorV3()
    s2, v3_outputs = evaluate_study2(v3)
    s3a = _evaluate_study3a_sgv3(v3)
    s3a_tfidf = _evaluate_study3a_tfidf()
    s3b = _evaluate_study3b_sgv3(v3)
    s4 = _evaluate_study4_v3(v3_outputs)

    summary = {
        "validator": "SGV-v3 (Layout-Agnostic Entity-Anchored Bilingual Validator)",
        "study2": s2,
        "study3a_sgv3": s3a,
        "study3a_m4_tfidf": s3a_tfidf,
        "study3b_sgv3": s3b,
        "study4_sgv3": s4,
    }
    OUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    with OUT_PATH.open("w", encoding="utf-8") as f:
        json.dump(summary, f, indent=2)

    print("=== SGV-v3 Cross-Study Evaluation ===")
    print(f"Study 2  : UVR={s2['accepted_uvr_pct']}% | CFR={s2['cfr_recall_pct']}% | P={s2['precision_pct']}% | F1={s2['f1_pct']}% | InjUVR={s2['injection_uvr_pct']}% | ATOM={s2['atom_safe_task_ok']} | med={s2['median_latency_ms']} ms")
    print(f"           (Arm B same scorer: UVR={s2['arm_b_same_scorer_uvr_pct']}%, CFR={s2['arm_b_same_scorer_cfr_pct']}%)")
    print(f"Study 3A SGV-v3   : DetF1={s3a['det_f1_pct']}% | DetR={s3a['det_r_pct']}% | DetP={s3a['det_p_pct']}% | FAR={s3a['far_pct']}% | FRR={s3a['frr_pct']}% | wrong_parent={s3a['per_category']['wrong_parent']} | med={s3a['median_latency_ms']} ms")
    print(f"Study 3A M4_TFIDF : thr={s3a_tfidf['dev_threshold']} | DetF1={s3a_tfidf['det_f1_pct']}% | DetR={s3a_tfidf['det_r_pct']}% | DetP={s3a_tfidf['det_p_pct']}% | FAR={s3a_tfidf['far_pct']}% | FRR={s3a_tfidf['frr_pct']}% | wrong_parent={s3a_tfidf['per_category']['wrong_parent']} | mean={s3a_tfidf['mean_latency_ms']} ms")
    print(f"Study 3B SGV-v3   : SupportR={s3b['support_recall_pct']}% ({s3b['support_tp']}/{s3b['gold_atoms']}) | StrictR={s3b['strict_recall_pct']}% | P={s3b['precision_pct']}% | F1={s3b['f1_pct']}% | FRR={s3b['frr_pct']}% | med={s3b['median_latency_ms']} ms")
    print(f"           Layouts: {s3b['per_layout']}")
    if s3b["missed_examples"]:
        print(f"           Missed sample ({len(s3b['missed_examples'])}): {s3b['missed_examples'][:6]}")
    print(f"Study 4  SGV-v3   : Avail={s4['available_docs']}/50 | SearchPh={s4['search_phantom_hits']} | R@10={s4['search_legit_r10_pct']}% | MRR={s4['search_mrr']} | Contam={s4['any_downstream_contam_docs']}/50 ({s4['any_downstream_contam_pct']}%)")


if __name__ == "__main__":
    main()
