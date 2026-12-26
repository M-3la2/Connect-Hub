"""
ConnectHub AI Engine — Phase 2 AI Feature Schemas
===================================================

Pydantic v2 request and response schemas for:
  - Ask My Portfolio (zero-hallucination public Q&A)
  - Job Description ATS Matcher & Skill-Gap Coach
  - AI Semantic Talent Search
"""

from __future__ import annotations

from typing import Any, Dict, List, Optional

from pydantic import BaseModel, Field


# ── 1. Ask My Portfolio ───────────────────────────────────────────────────────


class ChatTurn(BaseModel):
    role: str = Field(..., pattern="^(user|assistant)$")
    content: str = Field(..., min_length=1, max_length=1500)


class AskPortfolioRequest(BaseModel):
    question: str = Field(..., min_length=2, max_length=600)
    portfolio_snapshot: Dict[str, Any] = Field(
        ..., description="Verified public portfolio JSON snapshot"
    )
    history: List[ChatTurn] = Field(default_factory=list, max_length=10)


class AskPortfolioResponse(BaseModel):
    answer: str
    grounded_facts: List[str] = Field(default_factory=list)
    confidence: str = Field(default="high")
    source: str = Field(default="gemini")


# ── 2. ATS Matcher & Skill-Gap Coach ──────────────────────────────────────────


class AtsAnalyzeRequest(BaseModel):
    job_description: str = Field(..., min_length=20, max_length=12000)
    portfolio_snapshot: Dict[str, Any] = Field(
        ..., description="Verified user portfolio snapshot"
    )


class AtsAnalyzeResponse(BaseModel):
    match_score: int = Field(..., ge=0, le=100)
    matched_skills: List[str] = Field(default_factory=list)
    missing_skills: List[str] = Field(default_factory=list)
    strengths: List[str] = Field(default_factory=list)
    improvements: List[str] = Field(default_factory=list)
    tailored_bullets: List[str] = Field(default_factory=list)
    cover_letter_draft: str = Field(default="")
    source: str = Field(default="gemini")


# ── 3. AI Semantic Talent Search ──────────────────────────────────────────────


class SemanticSearchRequest(BaseModel):
    query: str = Field(..., min_length=2, max_length=400)
    candidates: List[Dict[str, Any]] = Field(default_factory=list, max_length=100)
    top_k: int = Field(default=10, ge=1, le=50)


class SemanticSearchMatch(BaseModel):
    uid: str
    name: str
    headline: Optional[str] = None
    username: Optional[str] = None
    score: int = Field(..., ge=0, le=100)
    matched_terms: List[str] = Field(default_factory=list)
    reason: str


class SemanticSearchResponse(BaseModel):
    query: str
    total_candidates: int
    results: List[SemanticSearchMatch] = Field(default_factory=list)


# ── 4. AI Mock Interview Coach ────────────────────────────────────────────────


class InterviewStartRequest(BaseModel):
    target_role: str = Field(..., min_length=2, max_length=200)
    portfolio_snapshot: Dict[str, Any] = Field(
        ..., description="Verified candidate portfolio snapshot"
    )
    num_questions: int = Field(default=5, ge=1, le=8)


class InterviewQuestion(BaseModel):
    id: str
    category: str = Field(default="technical")
    question: str
    focus_area: str = Field(default="")


class InterviewStartResponse(BaseModel):
    target_role: str
    questions: List[InterviewQuestion] = Field(default_factory=list)
    source: str = Field(default="gemini")


class InterviewEvaluateRequest(BaseModel):
    target_role: str = Field(..., min_length=2, max_length=200)
    question: str = Field(..., min_length=5, max_length=1000)
    candidate_answer: str = Field(..., min_length=5, max_length=4000)
    portfolio_snapshot: Dict[str, Any] = Field(default_factory=dict)


class InterviewEvaluateResponse(BaseModel):
    score: int = Field(..., ge=0, le=100)
    strengths: List[str] = Field(default_factory=list)
    improvements: List[str] = Field(default_factory=list)
    sample_strong_answer: str = Field(default="")
    source: str = Field(default="gemini")


# ── 5. Salary & Offer Negotiation Coach ───────────────────────────────────────


class SalaryNegotiateRequest(BaseModel):
    role: str = Field(..., min_length=2, max_length=150)
    location: str = Field(default="Remote", max_length=120)
    offered_base_usd: int = Field(..., ge=1000, le=2000000)
    offered_equity: Optional[str] = Field(default=None, max_length=120)
    years_experience: int = Field(default=2, ge=0, le=40)


class SalaryNegotiateResponse(BaseModel):
    assessment: str
    suggested_counter_base_usd: int
    talking_points: List[str] = Field(default_factory=list)
    negotiation_email_script: str
    source: str = Field(default="gemini")


# ── 6. 12-Week Career Roadmap Generator ───────────────────────────────────────


class CareerRoadmapRequest(BaseModel):
    dream_role: str = Field(..., min_length=2, max_length=200)
    portfolio_snapshot: Dict[str, Any] = Field(default_factory=dict)


class RoadmapMilestone(BaseModel):
    week_range: str
    title: str
    deliverable: str


class CareerRoadmapResponse(BaseModel):
    dream_role: str
    milestones: List[RoadmapMilestone] = Field(default_factory=list)
    source: str = Field(default="gemini")


# ── 7. AI Cold Outreach Sequence Generator ────────────────────────────────────


class OutreachSequenceRequest(BaseModel):
    recipient_name: str = Field(..., min_length=1, max_length=120)
    company: str = Field(..., min_length=1, max_length=120)
    target_role: str = Field(..., min_length=2, max_length=150)
    portfolio_snapshot: Dict[str, Any] = Field(default_factory=dict)


class OutreachStep(BaseModel):
    step_label: str
    subject: str
    message: str


class OutreachSequenceResponse(BaseModel):
    steps: List[OutreachStep] = Field(default_factory=list)
    source: str = Field(default="gemini")
