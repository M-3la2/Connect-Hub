"""
ConnectHub AI Engine — Phase 2 Prompts
========================================

Strict zero-hallucination JSON prompts for:
  - Ask My Portfolio Q&A
  - ATS Job Description Matcher & Skill-Gap Coach
"""

from __future__ import annotations

import json
from typing import Any, Dict, List


def build_ask_portfolio_prompt(
    question: str,
    portfolio_snapshot: Dict[str, Any],
    history: List[Dict[str, str]],
) -> str:
    snapshot_json = json.dumps(portfolio_snapshot, ensure_ascii=False, default=str)[:12000]
    history_json = json.dumps(history[-6:], ensure_ascii=False)

    return f"""You are a strictly grounded AI portfolio assistant for a candidate on ConnectHub.

ZERO-HALLUCINATION RULES (MANDATORY):
1. Answer ONLY using facts explicitly present in the VERIFIED PORTFOLIO JSON below.
2. NEVER invent companies, years of experience, projects, metrics, degrees, or skills not in the JSON.
3. If the question asks about something not present in the portfolio, explicitly say:
   "That information isn't listed in this portfolio."
4. Keep answers concise, professional, and helpful for recruiters (2-5 sentences).

VERIFIED PORTFOLIO JSON:
{snapshot_json}

RECENT CONVERSATION:
{history_json}

VISITOR QUESTION:
{question}

Return STRICT JSON matching this exact schema:
{{
  "answer": "Concise grounded answer",
  "grounded_facts": ["Short fact 1 cited from the portfolio", "Short fact 2"],
  "confidence": "high" | "medium" | "low"
}}
"""


def build_ats_analyze_prompt(
    job_description: str,
    portfolio_snapshot: Dict[str, Any],
) -> str:
    snapshot_json = json.dumps(portfolio_snapshot, ensure_ascii=False, default=str)[:12000]
    jd_clean = job_description.strip()[:8000]

    return f"""You are an expert ATS (Applicant Tracking System) analyzer and career coach.

ZERO-HALLUCINATION RULES:
1. Evaluate ONLY the candidate's verified portfolio JSON against the job description.
2. NEVER fabricate experience or skills the candidate does not have.
3. Every tailored resume bullet MUST be grounded in an actual project or role in the portfolio JSON.

CANDIDATE VERIFIED PORTFOLIO JSON:
{snapshot_json}

TARGET JOB DESCRIPTION:
{jd_clean}

Return STRICT JSON matching this exact schema:
{{
  "match_score": 0-100 integer,
  "matched_skills": ["skill present in both portfolio and JD"],
  "missing_skills": ["important skill in JD missing from portfolio"],
  "strengths": ["2-4 concise strengths grounded in candidate portfolio"],
  "improvements": ["2-4 concrete, actionable skill-gap or wording improvements"],
  "tailored_bullets": ["3-5 ATS-optimized resume bullet points grounded in candidate's real projects/experience"],
  "cover_letter_draft": "A concise, 2-3 paragraph tailored cover letter grounded strictly in the portfolio"
}}
"""
