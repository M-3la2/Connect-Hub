"""
ConnectHub AI Engine — Phase 2 AI Features Service
====================================================

Implements:
  - Ask My Portfolio (zero-hallucination Q&A with deterministic fallback)
  - Job Description ATS Matcher & Skill-Gap Coach
  - AI Semantic Talent Search across public portfolio snapshots
"""

from __future__ import annotations

import json
import re
from typing import Any, Dict, List, Set

from app.core.logging import get_logger
from app.prompts.ai_features_prompt import (
    build_ask_portfolio_prompt,
    build_ats_analyze_prompt,
)
from app.schemas.ai_features_schema import (
    AskPortfolioRequest,
    AskPortfolioResponse,
    AtsAnalyzeRequest,
    AtsAnalyzeResponse,
    CareerRoadmapRequest,
    CareerRoadmapResponse,
    InterviewEvaluateRequest,
    InterviewEvaluateResponse,
    InterviewQuestion,
    InterviewStartRequest,
    InterviewStartResponse,
    OutreachSequenceRequest,
    OutreachSequenceResponse,
    OutreachStep,
    RoadmapMilestone,
    SalaryNegotiateRequest,
    SalaryNegotiateResponse,
    SemanticSearchMatch,
    SemanticSearchRequest,
    SemanticSearchResponse,
)
from app.services.gemini_service import GeminiService

logger = get_logger(__name__)

_STOP_WORDS: Set[str] = {
    "a", "an", "and", "are", "as", "at", "be", "by", "for", "from", "has",
    "have", "in", "is", "it", "of", "on", "or", "that", "the", "to", "was",
    "were", "will", "with", "you", "your", "our", "we", "their", "this",
    "who", "what", "where", "when", "why", "how", "looking", "seeking",
    "experience", "years", "strong", "skills", "work", "team", "role",
}


def _tokenize(text: str) -> List[str]:
    tokens = re.findall(r"[a-zA-Z0-9+#.-]{2,}", text.lower())
    return [t.strip(".-") for t in tokens if len(t.strip(".-")) >= 2 and t not in _STOP_WORDS]


def _extract_portfolio_text(snapshot: Dict[str, Any]) -> str:
    parts: List[str] = []
    for field in ("name", "displayName", "headline", "bio", "about", "location"):
        val = snapshot.get(field)
        if isinstance(val, str) and val.strip():
            parts.append(val.strip())

    skills = snapshot.get("skills") or []
    if isinstance(skills, list):
        parts.extend(str(s) for s in skills if s)

    for proj in snapshot.get("projects") or []:
        if isinstance(proj, dict):
            parts.append(str(proj.get("title", "")))
            parts.append(str(proj.get("description", "")))
            parts.extend(str(t) for t in (proj.get("technologies") or []))

    for exp in snapshot.get("experience") or []:
        if isinstance(exp, dict):
            parts.append(str(exp.get("role", "")))
            parts.append(str(exp.get("company", "")))
            parts.append(str(exp.get("description", "")))

    for edu in snapshot.get("education") or []:
        if isinstance(edu, dict):
            parts.append(str(edu.get("institution", "")))
            parts.append(str(edu.get("degree", "")))
            parts.append(str(edu.get("fieldOfStudy", "")))

    for cert in snapshot.get("certificates") or []:
        if isinstance(cert, dict):
            parts.append(str(cert.get("title", "")))
            parts.append(str(cert.get("issuingOrganization", "")))

    return " ".join(p for p in parts if p)


def _safe_parse_json(raw: str) -> Dict[str, Any]:
    cleaned = raw.strip()
    if cleaned.startswith("```"):
        cleaned = re.sub(r"^```(?:json)?\s*", "", cleaned)
        cleaned = re.sub(r"\s*```$", "", cleaned)
    return json.loads(cleaned)


class AiFeaturesService:
    """Orchestrates Phase 2 AI endpoints with Gemini + deterministic fallbacks."""

    def __init__(self, gemini: GeminiService) -> None:
        self._gemini = gemini

    # ── 1. Ask My Portfolio ───────────────────────────────────────────────────

    async def ask_portfolio(self, req: AskPortfolioRequest) -> AskPortfolioResponse:
        prompt = build_ask_portfolio_prompt(
            question=req.question,
            portfolio_snapshot=req.portfolio_snapshot,
            history=[t.model_dump() for t in req.history],
        )

        try:
            raw = await self._gemini.generate_json(prompt)
            parsed = _safe_parse_json(raw)
            return AskPortfolioResponse(
                answer=str(parsed.get("answer", "")).strip()
                or "That information isn't listed in this portfolio.",
                grounded_facts=[str(f) for f in (parsed.get("grounded_facts") or [])][:6],
                confidence=str(parsed.get("confidence", "high")),
                source="gemini",
            )
        except Exception as exc:
            logger.warning("ai.ask_portfolio.fallback", error=str(exc))
            return self._fallback_ask_portfolio(req.question, req.portfolio_snapshot)

    def _fallback_ask_portfolio(
        self, question: str, snapshot: Dict[str, Any]
    ) -> AskPortfolioResponse:
        q = question.lower()
        name = snapshot.get("name") or snapshot.get("displayName") or "This candidate"
        skills = [str(s) for s in (snapshot.get("skills") or []) if s]
        projects = [p for p in (snapshot.get("projects") or []) if isinstance(p, dict)]
        experiences = [e for e in (snapshot.get("experience") or []) if isinstance(e, dict)]
        educations = [e for e in (snapshot.get("education") or []) if isinstance(e, dict)]

        if any(k in q for k in ("skill", "tech", "stack", "language", "tool")):
            if skills:
                return AskPortfolioResponse(
                    answer=f"{name}'s verified portfolio lists {len(skills)} skills, including {', '.join(skills[:8])}.",
                    grounded_facts=[f"Skills: {', '.join(skills[:8])}"],
                    confidence="high",
                    source="grounded_fallback",
                )
            return AskPortfolioResponse(
                answer="No skills are listed in this portfolio.",
                grounded_facts=[],
                confidence="low",
                source="grounded_fallback",
            )

        if any(k in q for k in ("project", "built", "ship", "portfolio", "app")):
            if projects:
                titles = [str(p.get("title", "Untitled")) for p in projects[:4]]
                facts = [
                    f"{p.get('title', 'Project')}: {', '.join(p.get('technologies') or [])}"
                    for p in projects[:4]
                ]
                return AskPortfolioResponse(
                    answer=f"{name} has showcased {len(projects)} project(s): {', '.join(titles)}.",
                    grounded_facts=facts,
                    confidence="high",
                    source="grounded_fallback",
                )
            return AskPortfolioResponse(
                answer="No projects are listed in this portfolio.",
                grounded_facts=[],
                confidence="low",
                source="grounded_fallback",
            )

        if any(k in q for k in ("experience", "work", "company", "role", "job")):
            if experiences:
                summary = "; ".join(
                    f"{e.get('role', 'Role')} at {e.get('company', 'Company')}"
                    for e in experiences[:4]
                )
                return AskPortfolioResponse(
                    answer=f"{name}'s work experience includes: {summary}.",
                    grounded_facts=[summary],
                    confidence="high",
                    source="grounded_fallback",
                )
            return AskPortfolioResponse(
                answer="No work experience entries are listed in this portfolio.",
                grounded_facts=[],
                confidence="low",
                source="grounded_fallback",
            )

        if any(k in q for k in ("education", "degree", "university", "study", "school")):
            if educations:
                summary = "; ".join(
                    f"{e.get('degree', 'Degree')} at {e.get('institution', 'Institution')}"
                    for e in educations[:3]
                )
                return AskPortfolioResponse(
                    answer=f"{name}'s education includes: {summary}.",
                    grounded_facts=[summary],
                    confidence="high",
                    source="grounded_fallback",
                )

        headline = snapshot.get("headline") or ""
        about = snapshot.get("about") or snapshot.get("bio") or ""
        if headline or about:
            return AskPortfolioResponse(
                answer=f"{name}{f' — {headline}' if headline else ''}. {about}".strip(),
                grounded_facts=[f for f in [headline, f"{len(projects)} projects", f"{len(skills)} skills"] if f],
                confidence="medium",
                source="grounded_fallback",
            )

        return AskPortfolioResponse(
            answer="That information isn't listed in this portfolio.",
            grounded_facts=[],
            confidence="low",
            source="grounded_fallback",
        )

    # ── 2. ATS Matcher & Skill-Gap Coach ──────────────────────────────────────

    async def analyze_ats(self, req: AtsAnalyzeRequest) -> AtsAnalyzeResponse:
        prompt = build_ats_analyze_prompt(
            job_description=req.job_description,
            portfolio_snapshot=req.portfolio_snapshot,
        )

        try:
            raw = await self._gemini.generate_json(prompt)
            parsed = _safe_parse_json(raw)
            score = int(parsed.get("match_score", 0))
            score = max(0, min(100, score))
            return AtsAnalyzeResponse(
                match_score=score,
                matched_skills=[str(s) for s in (parsed.get("matched_skills") or [])],
                missing_skills=[str(s) for s in (parsed.get("missing_skills") or [])],
                strengths=[str(s) for s in (parsed.get("strengths") or [])],
                improvements=[str(s) for s in (parsed.get("improvements") or [])],
                tailored_bullets=[str(s) for s in (parsed.get("tailored_bullets") or [])],
                cover_letter_draft=str(parsed.get("cover_letter_draft", "")).strip(),
                source="gemini",
            )
        except Exception as exc:
            logger.warning("ai.ats_analyze.fallback", error=str(exc))
            return self._fallback_ats_analyze(req.job_description, req.portfolio_snapshot)

    def _fallback_ats_analyze(
        self, job_description: str, snapshot: Dict[str, Any]
    ) -> AtsAnalyzeResponse:
        jd_lower = job_description.lower()
        jd_tokens = set(_tokenize(job_description))
        portfolio_text = _extract_portfolio_text(snapshot).lower()
        portfolio_tokens = set(_tokenize(portfolio_text))

        skills = [str(s).strip() for s in (snapshot.get("skills") or []) if str(s).strip()]
        matched_skills = [s for s in skills if s.lower() in jd_lower]

        common_tech = [
            "python", "flutter", "dart", "react", "typescript", "javascript", "node",
            "firebase", "aws", "gcp", "docker", "kubernetes", "sql", "postgresql",
            "fastapi", "graphql", "rest", "git", "ci/cd", "testing", "agile", "figma",
            "swift", "kotlin", "java", "go", "rust", "machine learning", "ai", "llm",
        ]
        missing_skills = [
            tech.title() if len(tech) > 3 else tech.upper()
            for tech in common_tech
            if tech in jd_lower and tech not in portfolio_text
        ][:8]

        overlap = len(jd_tokens & portfolio_tokens)
        denom = max(1, min(len(jd_tokens), 35))
        score = min(98, max(15, round((overlap / denom) * 100)))

        name = snapshot.get("name") or snapshot.get("displayName") or "Candidate"
        projects = [p for p in (snapshot.get("projects") or []) if isinstance(p, dict)]
        experiences = [e for e in (snapshot.get("experience") or []) if isinstance(e, dict)]

        bullets: List[str] = []
        for proj in projects[:3]:
            techs = ", ".join(proj.get("technologies") or [])
            bullets.append(
                f"Engineered {proj.get('title', 'project')}"
                f"{f' using {techs}' if techs else ''}: {str(proj.get('description', '')).strip()[:140]}"
            )
        for exp in experiences[:2]:
            bullets.append(
                f"Delivered production impact as {exp.get('role', 'Engineer')} at {exp.get('company', 'Company')}."
            )

        headline = snapshot.get("headline")
        headline_part = f" ({headline})" if headline else ""
        matched_part = f", particularly in {', '.join(matched_skills[:5])}" if matched_skills else ""

        cover_letter = (
            f"Dear Hiring Team,\n\n"
            f"I am excited to apply for this opportunity. As {name}{headline_part}, "
            f"my verified background aligns with your requirements{matched_part}.\n\n"
            f"I would welcome the chance to discuss how my project delivery and technical execution "
            f"can contribute to your team.\n\nBest regards,\n{name}"
        )

        return AtsAnalyzeResponse(
            match_score=score,
            matched_skills=matched_skills,
            missing_skills=missing_skills,
            strengths=[
                f"{len(matched_skills)} verified portfolio skills match the job description.",
                f"{len(projects)} documented proof-of-work project(s) available for review.",
            ],
            improvements=[
                f"Consider highlighting or gaining hands-on projects in: {', '.join(missing_skills[:4])}."
                if missing_skills
                else "Quantify project impact with concrete metrics (latency, users, revenue).",
                "Mirror exact role keywords from the job description in your headline and project descriptions.",
            ],
            tailored_bullets=bullets,
            cover_letter_draft=cover_letter,
            source="grounded_fallback",
        )

    # ── 3. AI Semantic Talent Search ──────────────────────────────────────────

    async def semantic_talent_search(
        self, req: SemanticSearchRequest
    ) -> SemanticSearchResponse:
        query_tokens = _tokenize(req.query)
        query_set = set(query_tokens)
        matches: List[SemanticSearchMatch] = []

        for cand in req.candidates:
            uid = str(cand.get("uid") or "")
            name = str(cand.get("name") or cand.get("displayName") or "User")
            headline = cand.get("headline")
            username = cand.get("username") or cand.get("profileSlug")

            skills_text = " ".join(str(s) for s in (cand.get("skills") or [])).lower()
            headline_text = str(headline or "").lower()
            full_text = _extract_portfolio_text(cand).lower()
            full_tokens = set(_tokenize(full_text))

            matched_terms: List[str] = []
            raw_points = 0.0
            max_points = max(1.0, len(query_set) * 3.0)

            for term in query_set:
                in_skills = term in skills_text
                in_headline = term in headline_text
                in_full = term in full_tokens or term in full_text

                if in_skills or in_headline or in_full:
                    matched_terms.append(term)
                    if in_skills:
                        raw_points += 2.0
                    if in_headline:
                        raw_points += 1.5
                    if in_full:
                        raw_points += 1.0

            if not matched_terms:
                continue

            score = min(100, max(10, round((raw_points / max_points) * 100)))
            reason = f"Matches {', '.join(matched_terms[:5])}"
            if headline:
                reason = f"{headline} — {reason}"

            matches.append(
                SemanticSearchMatch(
                    uid=uid,
                    name=name,
                    headline=str(headline) if headline else None,
                    username=str(username) if username else None,
                    score=score,
                    matched_terms=matched_terms,
                    reason=reason,
                )
            )

        matches.sort(key=lambda m: m.score, reverse=True)
        return SemanticSearchResponse(
            query=req.query,
            total_candidates=len(req.candidates),
            results=matches[: req.top_k],
        )

    # ── 4. AI Mock Interview Coach ────────────────────────────────────────────

    async def start_mock_interview(
        self, req: InterviewStartRequest
    ) -> InterviewStartResponse:
        snapshot_json = json.dumps(req.portfolio_snapshot, ensure_ascii=False, default=str)[:8000]
        prompt = f"""You are a senior engineering hiring manager conducting a mock interview for the role: {req.target_role}.
Generate {req.num_questions} tailored interview questions grounded in the candidate's real projects and skills below.
Mix technical deep-dives, architecture trade-offs, and behavioral STAR questions.

CANDIDATE PORTFOLIO JSON:
{snapshot_json}

Return STRICT JSON:
{{
  "questions": [
    {{"id": "q1", "category": "technical" | "architecture" | "behavioral", "question": "...", "focus_area": "..."}}
  ]
}}
"""
        try:
            raw = await self._gemini.generate_json(prompt)
            parsed = _safe_parse_json(raw)
            qs = [
                InterviewQuestion(
                    id=str(item.get("id") or f"q{idx+1}"),
                    category=str(item.get("category") or "technical"),
                    question=str(item.get("question") or "").strip(),
                    focus_area=str(item.get("focus_area") or ""),
                )
                for idx, item in enumerate(parsed.get("questions") or [])
                if str(item.get("question") or "").strip()
            ][: req.num_questions]
            if qs:
                return InterviewStartResponse(
                    target_role=req.target_role,
                    questions=qs,
                    source="gemini",
                )
        except Exception as exc:
            logger.warning("ai.interview_start.fallback", error=str(exc))

        return self._fallback_start_interview(req)

    def _fallback_start_interview(
        self, req: InterviewStartRequest
    ) -> InterviewStartResponse:
        projects = [p for p in (req.portfolio_snapshot.get("projects") or []) if isinstance(p, dict)]
        skills = [str(s) for s in (req.portfolio_snapshot.get("skills") or []) if s]
        top_proj = projects[0].get("title", "your flagship project") if projects else "your flagship project"
        top_skill = skills[0] if skills else req.target_role

        bank = [
            InterviewQuestion(
                id="q1",
                category="architecture",
                question=f"Walk me through the system architecture of {top_proj}. What was the hardest technical trade-off you made?",
                focus_area="System Design & Ownership",
            ),
            InterviewQuestion(
                id="q2",
                category="technical",
                question=f"In {top_skill}, how do you structure state management, error handling, and automated testing for a production app?",
                focus_area=top_skill,
            ),
            InterviewQuestion(
                id="q3",
                category="behavioral",
                question=f"Tell me about a time a production bug or deadline pressure forced you to change course on {top_proj}.",
                focus_area="STAR Problem Solving",
            ),
            InterviewQuestion(
                id="q4",
                category="architecture",
                question=f"If {top_proj} had to scale to 10x traffic tomorrow, what bottlenecks would break first and how would you fix them?",
                focus_area="Scalability",
            ),
            InterviewQuestion(
                id="q5",
                category="behavioral",
                question=f"Why are you excited about a {req.target_role} role, and what impact do you want to make in your first 90 days?",
                focus_area="Role Fit",
            ),
        ]
        return InterviewStartResponse(
            target_role=req.target_role,
            questions=bank[: req.num_questions],
            source="grounded_fallback",
        )

    async def evaluate_interview_answer(
        self, req: InterviewEvaluateRequest
    ) -> InterviewEvaluateResponse:
        prompt = f"""You are a senior hiring manager evaluating a candidate's mock interview answer for: {req.target_role}.

QUESTION:
{req.question}

CANDIDATE ANSWER:
{req.candidate_answer}

Evaluate clarity, technical depth, structure (STAR / concrete trade-offs), and measurable impact.
Return STRICT JSON:
{{
  "score": 0-100 integer,
  "strengths": ["2-3 concrete strengths"],
  "improvements": ["2-3 concrete improvements"],
  "sample_strong_answer": "A crisp 3-5 sentence strong model answer"
}}
"""
        try:
            raw = await self._gemini.generate_json(prompt)
            parsed = _safe_parse_json(raw)
            score = max(0, min(100, int(parsed.get("score", 70))))
            return InterviewEvaluateResponse(
                score=score,
                strengths=[str(s) for s in (parsed.get("strengths") or [])],
                improvements=[str(s) for s in (parsed.get("improvements") or [])],
                sample_strong_answer=str(parsed.get("sample_strong_answer") or "").strip(),
                source="gemini",
            )
        except Exception as exc:
            logger.warning("ai.interview_evaluate.fallback", error=str(exc))
            words = len(req.candidate_answer.split())
            has_metrics = bool(re.search(r"\d+%|\d+x|\d+\s*(ms|s|users|req)", req.candidate_answer.lower()))
            score = min(92, max(40, 45 + min(30, words // 3) + (15 if has_metrics else 0)))
            return InterviewEvaluateResponse(
                score=score,
                strengths=[
                    "Directly addresses the interview prompt.",
                    "Includes concrete metrics/numbers to back up claims."
                    if has_metrics
                    else "Clear, readable explanation of your approach.",
                ],
                improvements=[
                    "Quantify the outcome with numbers (latency, users, uptime, or time saved)."
                    if not has_metrics
                    else "Highlight the specific trade-offs you rejected and why.",
                    "Structure your answer with Situation → Action → Measurable Result.",
                ],
                sample_strong_answer=(
                    f"In my work relevant to {req.target_role}, I started by identifying the core bottleneck, "
                    "compared two architectural options, implemented the cleaner testable solution, and verified "
                    "the improvement with automated tests and production metrics."
                ),
                source="grounded_fallback",
            )

    # ── 5. Salary & Offer Negotiation Coach ───────────────────────────────────

    async def negotiate_salary(
        self, req: SalaryNegotiateRequest
    ) -> SalaryNegotiateResponse:
        prompt = f"""You are a tech compensation coach (like Levels.fyi).
Evaluate this offer and write a polite, confident counter-offer email script.
Role: {req.role}
Location: {req.location}
Years of experience: {req.years_experience}
Offered Base (USD): {req.offered_base_usd}
Offered Equity: {req.offered_equity or 'None specified'}

Return STRICT JSON:
{{
  "assessment": "2-sentence market assessment",
  "suggested_counter_base_usd": integer,
  "talking_points": ["3 concrete negotiation levers"],
  "negotiation_email_script": "Concise, professional counter-offer email"
}}
"""
        try:
            raw = await self._gemini.generate_json(prompt)
            parsed = _safe_parse_json(raw)
            counter = int(parsed.get("suggested_counter_base_usd", round(req.offered_base_usd * 1.12)))
            return SalaryNegotiateResponse(
                assessment=str(parsed.get("assessment") or "").strip(),
                suggested_counter_base_usd=max(req.offered_base_usd, counter),
                talking_points=[str(t) for t in (parsed.get("talking_points") or [])],
                negotiation_email_script=str(parsed.get("negotiation_email_script") or "").strip(),
                source="gemini",
            )
        except Exception as exc:
            logger.warning("ai.salary_negotiate.fallback", error=str(exc))
            counter = int(round(req.offered_base_usd * 1.12 / 1000) * 1000)
            return SalaryNegotiateResponse(
                assessment=(
                    f"For a {req.role} ({req.years_experience}+ yrs) in {req.location}, "
                    f"most first offers leave 10-15% negotiation room on base or sign-on bonus."
                ),
                suggested_counter_base_usd=counter,
                talking_points=[
                    f"Anchor around ${counter:,} based on verified production project impact.",
                    "If base salary is capped, negotiate a sign-on bonus, earlier review cycle, or extra equity.",
                    "Keep the tone collaborative and express strong enthusiasm for the team.",
                ],
                negotiation_email_script=(
                    f"Hi Team,\n\nThank you so much for the offer for the {req.role} position! "
                    f"I'm genuinely excited about the team and roadmap. Based on my experience and market benchmarks "
                    f"for {req.location}, would you be open to moving the base compensation to ${counter:,}?\n\n"
                    "If we can get close to that number, I'm ready to sign right away.\n\nBest regards,"
                ),
                source="grounded_fallback",
            )

    # ── 6. 12-Week Career Roadmap Generator ───────────────────────────────────

    async def generate_career_roadmap(
        self, req: CareerRoadmapRequest
    ) -> CareerRoadmapResponse:
        snapshot_json = json.dumps(req.portfolio_snapshot, ensure_ascii=False, default=str)[:6000]
        prompt = f"""You are a Staff Engineering mentor creating a concrete 12-week roadmap to reach: {req.dream_role}.
Ground it in the candidate's current portfolio snapshot below.

PORTFOLIO JSON:
{snapshot_json}

Return STRICT JSON:
{{
  "milestones": [
    {{"week_range": "Weeks 1-3", "title": "...", "deliverable": "..."}},
    {{"week_range": "Weeks 4-6", "title": "...", "deliverable": "..."}},
    {{"week_range": "Weeks 7-9", "title": "...", "deliverable": "..."}},
    {{"week_range": "Weeks 10-12", "title": "...", "deliverable": "..."}}
  ]
}}
"""
        try:
            raw = await self._gemini.generate_json(prompt)
            parsed = _safe_parse_json(raw)
            milestones = [
                RoadmapMilestone(
                    week_range=str(m.get("week_range") or ""),
                    title=str(m.get("title") or ""),
                    deliverable=str(m.get("deliverable") or ""),
                )
                for m in (parsed.get("milestones") or [])
                if str(m.get("title") or "").strip()
            ]
            if milestones:
                return CareerRoadmapResponse(
                    dream_role=req.dream_role,
                    milestones=milestones,
                    source="gemini",
                )
        except Exception as exc:
            logger.warning("ai.roadmap.fallback", error=str(exc))

        return CareerRoadmapResponse(
            dream_role=req.dream_role,
            milestones=[
                RoadmapMilestone(
                    week_range="Weeks 1-3",
                    title="Core Architecture & Skill-Gap Sprint",
                    deliverable=f"Audit top 10 {req.dream_role} job descriptions and close the top 2 missing technical skills.",
                ),
                RoadmapMilestone(
                    week_range="Weeks 4-6",
                    title="Ship a Flagship Proof-of-Work Project",
                    deliverable="Build, test, and deploy one production-grade project with measurable latency/user metrics.",
                ),
                RoadmapMilestone(
                    week_range="Weeks 7-9",
                    title="Public Writing & Community Proof",
                    deliverable="Publish 2 technical deep-dive articles and launch your project on ConnectHub Launchpad.",
                ),
                RoadmapMilestone(
                    week_range="Weeks 10-12",
                    title="Interview Loops & Offer Negotiation",
                    deliverable="Complete 5 AI mock interviews, apply to 15 targeted roles, and negotiate total comp.",
                ),
            ],
            source="grounded_fallback",
        )

    # ── 7. AI Cold Outreach Sequence Generator ────────────────────────────────

    async def generate_outreach_sequence(
        self, req: OutreachSequenceRequest
    ) -> OutreachSequenceResponse:
        snapshot_json = json.dumps(req.portfolio_snapshot, ensure_ascii=False, default=str)[:4000]
        prompt = f"""Write a concise, high-reply 3-step recruiter/founder outreach sequence for:
Recipient: {req.recipient_name} at {req.company}
Target Role: {req.target_role}
Candidate Portfolio JSON:
{snapshot_json}

Return STRICT JSON:
{{
  "steps": [
    {{"step_label": "Day 1 - Initial Outreach", "subject": "...", "message": "..."}},
    {{"step_label": "Day 4 - Polite Follow-Up", "subject": "...", "message": "..."}},
    {{"step_label": "Day 9 - Value-Add Bump", "subject": "...", "message": "..."}}
  ]
}}
"""
        try:
            raw = await self._gemini.generate_json(prompt)
            parsed = _safe_parse_json(raw)
            steps = [
                OutreachStep(
                    step_label=str(s.get("step_label") or f"Step {i+1}"),
                    subject=str(s.get("subject") or ""),
                    message=str(s.get("message") or ""),
                )
                for i, s in enumerate(parsed.get("steps") or [])
                if str(s.get("message") or "").strip()
            ]
            if steps:
                return OutreachSequenceResponse(steps=steps, source="gemini")
        except Exception as exc:
            logger.warning("ai.outreach.fallback", error=str(exc))

        name = req.portfolio_snapshot.get("name") or "Candidate"
        skills = [str(s) for s in (req.portfolio_snapshot.get("skills") or [])][:4]
        skill_str = ", ".join(skills) if skills else req.target_role
        return OutreachSequenceResponse(
            steps=[
                OutreachStep(
                    step_label="Day 1 - Initial Outreach",
                    subject=f"{req.target_role} @ {req.company} — Quick Intro",
                    message=(
                        f"Hi {req.recipient_name}, I saw {req.company} is building in a space I love. "
                        f"I specialize in {skill_str} and would love to share my verified ConnectHub portfolio "
                        f"for the {req.target_role} role. Open to a quick 10-min chat?\n— {name}"
                    ),
                ),
                OutreachStep(
                    step_label="Day 4 - Polite Follow-Up",
                    subject=f"Re: {req.target_role} @ {req.company}",
                    message=(
                        f"Hi {req.recipient_name}, floating this back to the top of your inbox! "
                        f"Happy to send a 60-second demo of my recent work if {req.company} is still hiring for {req.target_role}.\n— {name}"
                    ),
                ),
                OutreachStep(
                    step_label="Day 9 - Value-Add Bump",
                    subject=f"Quick idea for {req.company}",
                    message=(
                        f"Hi {req.recipient_name}, no worries if timing isn't right — I'll keep following {req.company}'s launches "
                        f"and would love to stay connected for future {req.target_role} openings!\n— {name}"
                    ),
                ),
            ],
            source="grounded_fallback",
        )
