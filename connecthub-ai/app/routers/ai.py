"""
ConnectHub AI Engine — AI Router
==================================

Phase 2 AI endpoints:
  - POST /ai/portfolio/ask    — Zero-hallucination "Ask My Portfolio" Q&A
  - POST /ai/ats/analyze      — Job Description ATS Matcher & Skill-Gap Coach
  - POST /ai/search/semantic  — Natural-language Semantic Talent Search
"""

from __future__ import annotations

from fastapi import APIRouter, Depends

from app.dependencies.services import get_ai_features_service
from app.schemas.ai_features_schema import (
    AskPortfolioRequest,
    AskPortfolioResponse,
    AtsAnalyzeRequest,
    AtsAnalyzeResponse,
    CareerRoadmapRequest,
    CareerRoadmapResponse,
    InterviewEvaluateRequest,
    InterviewEvaluateResponse,
    InterviewStartRequest,
    InterviewStartResponse,
    OutreachSequenceRequest,
    OutreachSequenceResponse,
    SalaryNegotiateRequest,
    SalaryNegotiateResponse,
    SemanticSearchRequest,
    SemanticSearchResponse,
)
from app.schemas.api_response import ApiResponse
from app.services.ai_features_service import AiFeaturesService

router = APIRouter(prefix="/ai", tags=["AI"])


@router.post("/portfolio/ask", response_model=ApiResponse[AskPortfolioResponse])
async def ask_portfolio(
    payload: AskPortfolioRequest,
    service: AiFeaturesService = Depends(get_ai_features_service),
) -> ApiResponse[AskPortfolioResponse]:
    """Answer a visitor/recruiter question grounded strictly in the portfolio snapshot."""
    result = await service.ask_portfolio(payload)
    return ApiResponse(
        message="Portfolio question answered",
        data=result,
    )


@router.post("/ats/analyze", response_model=ApiResponse[AtsAnalyzeResponse])
async def analyze_ats(
    payload: AtsAnalyzeRequest,
    service: AiFeaturesService = Depends(get_ai_features_service),
) -> ApiResponse[AtsAnalyzeResponse]:
    """Score a verified portfolio against a target job description and coach on skill gaps."""
    result = await service.analyze_ats(payload)
    return ApiResponse(
        message="ATS compatibility analysis complete",
        data=result,
    )


@router.post("/search/semantic", response_model=ApiResponse[SemanticSearchResponse])
async def semantic_search(
    payload: SemanticSearchRequest,
    service: AiFeaturesService = Depends(get_ai_features_service),
) -> ApiResponse[SemanticSearchResponse]:
    """Rank candidate portfolios for a natural-language recruiter query."""
    result = await service.semantic_talent_search(payload)
    return ApiResponse(
        message="Semantic talent search complete",
        data=result,
    )


@router.post("/interview/start", response_model=ApiResponse[InterviewStartResponse])
async def start_mock_interview(
    payload: InterviewStartRequest,
    service: AiFeaturesService = Depends(get_ai_features_service),
) -> ApiResponse[InterviewStartResponse]:
    """Generate role-specific mock interview questions grounded in the user's portfolio."""
    result = await service.start_mock_interview(payload)
    return ApiResponse(
        message="Mock interview questions generated",
        data=result,
    )


@router.post("/interview/evaluate", response_model=ApiResponse[InterviewEvaluateResponse])
async def evaluate_interview_answer(
    payload: InterviewEvaluateRequest,
    service: AiFeaturesService = Depends(get_ai_features_service),
) -> ApiResponse[InterviewEvaluateResponse]:
    """Evaluate a candidate's mock interview answer with score and feedback."""
    result = await service.evaluate_interview_answer(payload)
    return ApiResponse(
        message="Interview answer evaluated",
        data=result,
    )


@router.post("/salary/negotiate", response_model=ApiResponse[SalaryNegotiateResponse])
async def negotiate_salary(
    payload: SalaryNegotiateRequest,
    service: AiFeaturesService = Depends(get_ai_features_service),
) -> ApiResponse[SalaryNegotiateResponse]:
    """Benchmark an offer and generate a personalized salary negotiation script."""
    result = await service.negotiate_salary(payload)
    return ApiResponse(
        message="Salary negotiation plan generated",
        data=result,
    )


@router.post("/roadmap/generate", response_model=ApiResponse[CareerRoadmapResponse])
async def generate_roadmap(
    payload: CareerRoadmapRequest,
    service: AiFeaturesService = Depends(get_ai_features_service),
) -> ApiResponse[CareerRoadmapResponse]:
    """Generate a 12-week milestone career roadmap grounded in the user's portfolio."""
    result = await service.generate_career_roadmap(payload)
    return ApiResponse(
        message="12-week career roadmap generated",
        data=result,
    )


@router.post("/outreach/sequence", response_model=ApiResponse[OutreachSequenceResponse])
async def generate_outreach(
    payload: OutreachSequenceRequest,
    service: AiFeaturesService = Depends(get_ai_features_service),
) -> ApiResponse[OutreachSequenceResponse]:
    """Generate a personalized 3-step recruiter/founder outreach sequence."""
    result = await service.generate_outreach_sequence(payload)
    return ApiResponse(
        message="Outreach sequence generated",
        data=result,
    )
