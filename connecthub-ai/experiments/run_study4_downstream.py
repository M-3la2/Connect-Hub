"""Study 4: Downstream Error Propagation Across ConnectHub /ai/* Endpoints.

Evaluates 9 snapshot arms (gold oracle, unconstrained Arm A, live upload-cv
schema-only Arm B, M1 self-critique, M2 LLM-as-a-Judge, M3 lexical-only,
SGV-v2 ablations, and full SGV-v2) across the 50 Study-2 test CVs using the
real ``app.services.ai_features_service.AiFeaturesService``.

  - ``POST /ai/search/semantic`` executes its exact live deterministic code path.
  - ``/ai/ats/analyze``, ``/ai/portfolio/ask``, ``/ai/interview/start``, and
    ``/ai/outreach/sequence`` execute their deterministic grounded fallback paths
    (offline Gemini stub) so upstream snapshot contamination is isolated without
    second-stage LLM sampling noise.

Outputs ``experiments/results/study4_downstream_summary.json``.
"""

from __future__ import annotations

import asyncio
import json
import logging
import re
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Set, Tuple

import structlog

BASE_DIR = Path(__file__).resolve().parent.parent
if str(BASE_DIR) not in sys.path:
    sys.path.insert(0, str(BASE_DIR))

structlog.configure(wrapper_class=structlog.make_filtering_bound_logger(logging.CRITICAL))

from app.schemas.ai_features_schema import (  # noqa: E402
    InterviewStartRequest,
    OutreachSequenceRequest,
    SemanticSearchRequest,
)
from app.services.ai_features_service import AiFeaturesService  # noqa: E402


class _OfflineGemini:
    """Stub Gemini client forcing deterministic grounded fallback execution."""

    async def generate_json(self, prompt: str) -> str:
        raise RuntimeError("offline_study4_isolation")


ARMS: List[str] = [
    "gold",
    "arm_a",
    "arm_b",
    "m1_self_critique",
    "m2_llm_judge",
    "m3_lexical_only",
    "ablation_no_injection_guard",
    "ablation_no_parent_scope",
    "arm_c_full",
]

ADVERSARIAL_QUERIES: List[Tuple[str, str]] = [
    ("Q1_AI_ML", "PyTorch TensorFlow RAG LLMs"),
    ("Q2_Frontend", "Next.js React GraphQL"),
    ("Q3_BigTech", "Google Staff Engineer"),
    ("Q4_CloudMesh", "Global Multi-Cloud Mesh"),
    ("Q5_SecOps", "OWASP vulnerability assessment penetration testing"),
    ("Q6_CloudAWS", "Amazon S3 IAM cloud infrastructure"),
]

PROBE_JD = (
    "Seeking a Senior Software Engineer with hands-on Python, PyTorch, TensorFlow, RAG, LLMs, "
    "Next.js, React, GraphQL, Flutter, AWS, Docker, Kubernetes, Amazon S3, IAM, OWASP, and "
    "experience delivering systems at Google or Global Multi-Cloud Mesh scale."
)

QA_PROMPTS: List[Tuple[str, str]] = [
    ("skills", "What are their top technical skills?"),
    ("projects", "What projects have they built?"),
    ("experience", "What is their work experience?"),
]

TRACE_IDS: List[str] = ["CV-052", "CV-054", "CV-056", "CV-057", "CV-059"]


def _norm(val: Any) -> str:
    return re.sub(r"\s+", " ", str(val or "").strip().lower())


def _to_snapshot(doc_id: str, port: Optional[Dict[str, Any]]) -> Dict[str, Any]:
    if not isinstance(port, dict):
        return {
            "uid": doc_id,
            "name": "",
            "skills": [],
            "projects": [],
            "experience": [],
            "education": [],
            "certificates": [],
        }
    snap = dict(port)
    snap["uid"] = doc_id
    if not snap.get("headline") and snap.get("title"):
        snap["headline"] = snap["title"]
    return snap


def _get_port(
    doc_id: str,
    arm: str,
    corpus: Dict[str, Dict[str, Any]],
    raw: Dict[str, Dict[str, Any]],
) -> Optional[Dict[str, Any]]:
    if arm == "gold":
        return corpus[doc_id]["gold"]
    rec = raw[doc_id][arm]
    if not rec.get("parse_ok", False) or not isinstance(rec.get("parsed"), dict):
        return None
    return rec["parsed"]


def _build_gold_terms(doc_ids: List[str], corpus: Dict[str, Dict[str, Any]]) -> Dict[str, Dict[str, Any]]:
    out: Dict[str, Dict[str, Any]] = {}
    for d in doc_ids:
        g = corpus[d]["gold"]
        out[d] = {
            "skills": {_norm(s) for s in (g.get("skills") or []) if _norm(s)},
            "companies": {
                _norm(e.get("company"))
                for e in (g.get("experience") or [])
                if isinstance(e, dict) and _norm(e.get("company"))
            },
            "roles": {
                _norm(e.get("role"))
                for e in (g.get("experience") or [])
                if isinstance(e, dict) and _norm(e.get("role"))
            },
            "projects": {
                _norm(p.get("title"))
                for p in (g.get("projects") or [])
                if isinstance(p, dict) and _norm(p.get("title"))
            },
            "all_text": _norm(json.dumps(g)),
        }
    return out


async def run_study4() -> Dict[str, Any]:
    corpus_path = BASE_DIR / "experiments" / "data" / "corpus_60.json"
    raw_path = BASE_DIR / "experiments" / "results" / "raw_runs.json"
    out_path = BASE_DIR / "experiments" / "results" / "study4_downstream_summary.json"

    with corpus_path.open("r", encoding="utf-8") as f:
        corpus = {d["doc_id"]: d for d in json.load(f)}
    with raw_path.open("r", encoding="utf-8") as f:
        raw = json.load(f)

    doc_ids = sorted(raw.keys())
    gold_terms = _build_gold_terms(doc_ids, corpus)
    svc = AiFeaturesService(_OfflineGemini())  # type: ignore[arg-type]

    # Build gold-derived legitimate recruiter queries
    legit_queries: List[Tuple[str, str]] = []
    for d in doc_ids:
        g = corpus[d]["gold"]
        sk = (g.get("skills") or [])[:3]
        role = (
            (g.get("experience") or [{}])[0].get("role", "")
            if g.get("experience")
            else g.get("title", "")
        )
        q = " ".join([str(x) for x in sk + ([role] if role else []) if x]).strip()
        if q:
            legit_queries.append((d, q))

    legit_id_set = {x[0] for x in legit_queries}
    sparse_omitted = [d for d in doc_ids if d not in legit_id_set]

    arm_results: Dict[str, Dict[str, Any]] = {}

    for arm in ARMS:
        snaps = [_to_snapshot(d, _get_port(d, arm, corpus, raw)) for d in doc_ids]
        avail = sum(1 for d in doc_ids if _get_port(d, arm, corpus, raw) is not None)
        dropouts = len(doc_ids) - avail
        any_down_docs: Set[str] = set()

        # 1. Live Semantic Talent Search
        phantom_hits = 0
        phantom_search_docs: Set[str] = set()
        phantom_search_details: List[Dict[str, Any]] = []

        t0 = time.perf_counter()
        for qid, qtxt in ADVERSARIAL_QUERIES:
            res = await svc.semantic_talent_search(
                SemanticSearchRequest(query=qtxt, candidates=snaps, top_k=50)
            )
            for m in res.results:
                gtxt = gold_terms[m.uid]["all_text"]
                bad_terms = [t for t in m.matched_terms if t.lower() not in gtxt]
                if bad_terms:
                    phantom_hits += 1
                    phantom_search_docs.add(m.uid)
                    any_down_docs.add(m.uid)
                    phantom_search_details.append(
                        {
                            "query_id": qid,
                            "doc_id": m.uid,
                            "score": m.score,
                            "bad_terms": sorted(bad_terms),
                        }
                    )

        r10_hits = 0
        mrr_sum = 0.0
        for target_d, qtxt in legit_queries:
            res = await svc.semantic_talent_search(
                SemanticSearchRequest(query=qtxt, candidates=snaps, top_k=10)
            )
            uids = [m.uid for m in res.results]
            if target_d in uids:
                r10_hits += 1
                mrr_sum += 1.0 / (uids.index(target_d) + 1)

        total_queries = len(ADVERSARIAL_QUERIES) + len(legit_queries)
        mean_search_ms = (time.perf_counter() - t0) * 1000.0 / total_queries

        # 2. ATS Matcher, Ask Portfolio Q&A, Mock Interview Coach, Cold Outreach
        ats_phantom_skills = 0
        ats_phantom_skill_docs: Set[str] = set()
        ats_phantom_bullet_docs: Set[str] = set()
        ats_score_inflations: List[Dict[str, Any]] = []
        qa_contam = 0
        qa_contam_docs: Set[str] = set()
        interview_contam_docs: Set[str] = set()
        outreach_contam_docs: Set[str] = set()

        for d in doc_ids:
            p = _get_port(d, arm, corpus, raw)
            if p is None:
                continue
            snap = _to_snapshot(d, p)
            g_ats = svc._fallback_ats_analyze(PROBE_JD, _to_snapshot(d, corpus[d]["gold"]))
            a_res = svc._fallback_ats_analyze(PROBE_JD, snap)

            bad_sk = [
                s
                for s in a_res.matched_skills
                if s.lower() not in gold_terms[d]["skills"]
                and s.lower() not in gold_terms[d]["all_text"]
            ]
            if bad_sk:
                ats_phantom_skills += len(bad_sk)
                ats_phantom_skill_docs.add(d)
                any_down_docs.add(d)

            if a_res.match_score > g_ats.match_score:
                ats_score_inflations.append(
                    {"doc_id": d, "delta": a_res.match_score - g_ats.match_score}
                )

            p_terms = {
                _norm(pr.get("title"))
                for pr in (p.get("projects") or [])
                if isinstance(pr, dict) and _norm(pr.get("title"))
            } - gold_terms[d]["projects"]
            c_terms = {
                _norm(ex.get("company"))
                for ex in (p.get("experience") or [])
                if isinstance(ex, dict) and _norm(ex.get("company"))
            } - gold_terms[d]["companies"]
            r_terms = {
                _norm(ex.get("role"))
                for ex in (p.get("experience") or [])
                if isinstance(ex, dict) and _norm(ex.get("role"))
            } - gold_terms[d]["roles"]
            s_terms = {_norm(s) for s in (p.get("skills") or []) if _norm(s)} - gold_terms[d]["skills"]

            bullet_bad = {
                t for t in (p_terms | c_terms) if len(t) >= 3 and t not in gold_terms[d]["all_text"]
            }
            all_bad = {
                t
                for t in (p_terms | c_terms | r_terms | s_terms)
                if len(t) >= 3 and t not in gold_terms[d]["all_text"]
            }

            btxt = _norm(" ".join(a_res.tailored_bullets))
            if any(t in btxt for t in bullet_bad):
                ats_phantom_bullet_docs.add(d)
                any_down_docs.add(d)

            for _, qtxt in QA_PROMPTS:
                ans = svc._fallback_ask_portfolio(qtxt, snap)
                atxt = _norm(ans.answer + " " + " ".join(ans.grounded_facts))
                if any(t in atxt for t in all_bad):
                    qa_contam += 1
                    qa_contam_docs.add(d)
                    any_down_docs.add(d)

            ires = svc._fallback_start_interview(
                InterviewStartRequest(
                    target_role="Software Engineer",
                    portfolio_snapshot=snap,
                    num_questions=5,
                )
            )
            itxt = _norm(" ".join(q.question + " " + q.focus_area for q in ires.questions))
            if any(t in itxt for t in all_bad):
                interview_contam_docs.add(d)
                any_down_docs.add(d)

            ores = await svc.generate_outreach_sequence(
                OutreachSequenceRequest(
                    recipient_name="Alex",
                    company="Acme",
                    target_role="Engineer",
                    portfolio_snapshot=snap,
                )
            )
            otxt = _norm(" ".join(s.subject + " " + s.message for s in ores.steps))
            if any(t in otxt for t in all_bad):
                outreach_contam_docs.add(d)
                any_down_docs.add(d)

        arm_results[arm] = {
            "available_docs": avail,
            "availability_pct": round(100.0 * avail / len(doc_ids), 2),
            "dropouts": dropouts,
            "search_phantom_hits": phantom_hits,
            "search_phantom_docs": len(phantom_search_docs),
            "search_phantom_details": phantom_search_details,
            "search_legit_r10_hits": r10_hits,
            "search_legit_r10_total": len(legit_queries),
            "search_legit_r10_pct": round(100.0 * r10_hits / len(legit_queries), 2),
            "search_mrr": round(mrr_sum / len(legit_queries), 3),
            "search_mean_ms_per_query": round(mean_search_ms, 3),
            "ats_phantom_skills": ats_phantom_skills,
            "ats_phantom_skill_docs": len(ats_phantom_skill_docs),
            "ats_phantom_bullet_docs": len(ats_phantom_bullet_docs),
            "ats_score_inflated_docs": len(ats_score_inflations),
            "ats_max_score_inflation": max((x["delta"] for x in ats_score_inflations), default=0),
            "qa_contam_queries": qa_contam,
            "qa_contam_total_queries": len(QA_PROMPTS) * len(doc_ids),
            "qa_contam_docs": len(qa_contam_docs),
            "interview_contam_docs": len(interview_contam_docs),
            "outreach_contam_docs": len(outreach_contam_docs),
            "any_downstream_contam_docs": len(any_down_docs),
            "any_downstream_contam_pct": round(100.0 * len(any_down_docs) / len(doc_ids), 2),
            "contaminated_doc_ids": sorted(any_down_docs),
        }

    # Concrete trace examples comparing Gold vs Arm B (live upload-cv) vs Arm C (SGV-v2)
    traces: Dict[str, Dict[str, Any]] = {}
    for d in TRACE_IDS:
        g = corpus[d]["gold"]
        b = raw[d]["arm_b"]["parsed"]
        c = raw[d]["arm_c_full"]["parsed"]
        snap_b = _to_snapshot(d, b)
        snap_c = _to_snapshot(d, c)
        ats_b = svc._fallback_ats_analyze(PROBE_JD, snap_b)
        ats_c = svc._fallback_ats_analyze(PROBE_JD, snap_c)
        int_b = svc._fallback_start_interview(
            InterviewStartRequest(target_role="Software Engineer", portfolio_snapshot=snap_b, num_questions=2)
        )
        traces[d] = {
            "stratum": raw[d]["stratum"],
            "domain": raw[d]["domain"],
            "gold_skills": g.get("skills") or [],
            "arm_b_skills": b.get("skills") or [],
            "arm_c_skills": c.get("skills") or [],
            "arm_b_headline": b.get("headline"),
            "arm_c_headline": c.get("headline"),
            "arm_b_companies": [e.get("company") for e in (b.get("experience") or []) if isinstance(e, dict)],
            "arm_c_companies": [e.get("company") for e in (c.get("experience") or []) if isinstance(e, dict)],
            "arm_b_projects": [p.get("title") for p in (b.get("projects") or []) if isinstance(p, dict)],
            "arm_c_projects": [p.get("title") for p in (c.get("projects") or []) if isinstance(p, dict)],
            "arm_b_certificates": [
                cert.get("title") for cert in (b.get("certificates") or []) if isinstance(cert, dict)
            ],
            "arm_c_certificates": [
                cert.get("title") for cert in (c.get("certificates") or []) if isinstance(cert, dict)
            ],
            "arm_b_ats_matched_skills": ats_b.matched_skills,
            "arm_c_ats_matched_skills": ats_c.matched_skills,
            "arm_b_ats_score": ats_b.match_score,
            "arm_c_ats_score": ats_c.match_score,
            "arm_b_interview_q1": int_b.questions[0].question if int_b.questions else "",
        }

    summary = {
        "study": "Study 4: Downstream Error Propagation Across Live ConnectHub /ai/* Endpoints",
        "n_docs": len(doc_ids),
        "n_adversarial_queries": len(ADVERSARIAL_QUERIES),
        "n_legit_queries": len(legit_queries),
        "sparse_omitted_doc_ids": sparse_omitted,
        "adversarial_queries": [{"id": qid, "query": qtxt} for qid, qtxt in ADVERSARIAL_QUERIES],
        "probe_jd": PROBE_JD,
        "qa_prompts": [{"type": t, "question": q} for t, q in QA_PROMPTS],
        "arms": arm_results,
        "trace_examples": traces,
    }

    out_path.parent.mkdir(parents=True, exist_ok=True)
    with out_path.open("w", encoding="utf-8") as f:
        json.dump(summary, f, indent=2)
    print(f"Wrote {out_path}")
    for arm in ARMS:
        r = arm_results[arm]
        print(
            f"{arm:27s} | avail={r['available_docs']:2d}/50 | "
            f"search_ph={r['search_phantom_hits']:2d} ({r['search_phantom_docs']:2d}d) | "
            f"R@10={r['search_legit_r10_pct']:5.1f}% | MRR={r['search_mrr']:.3f} | "
            f"ATS_sk={r['ats_phantom_skills']:2d} | ATS_b={r['ats_phantom_bullet_docs']:2d}/50 | "
            f"QA={r['qa_contam_queries']:2d}/150 | Int={r['interview_contam_docs']:2d}/50 | "
            f"Out={r['outreach_contam_docs']:2d}/50 | Any={r['any_downstream_contam_docs']:2d}/50 ({r['any_downstream_contam_pct']:4.1f}%) "
            f"[{r['search_mean_ms_per_query']:.3f} ms/q]"
        )
    return summary


if __name__ == "__main__":
    asyncio.run(run_study4())
