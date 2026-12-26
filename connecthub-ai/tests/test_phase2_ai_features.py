"""Tests for Phase 2 AI endpoints: Ask Portfolio, ATS Matcher, Semantic Search."""

from __future__ import annotations

import json
import pytest
from fastapi.testclient import TestClient

from app.dependencies.services import get_ai_features_service
from app.main import create_app
from app.services.ai_features_service import AiFeaturesService


class _FakeGeminiService:
    """Deterministic fake Gemini client for unit testing."""

    def __init__(self, response_json: dict | None = None, fail: bool = False):
        self._response_json = response_json or {}
        self._fail = fail

    async def generate_json(self, prompt: str) -> str:
        if self._fail:
            raise RuntimeError("Gemini offline")
        return json.dumps(self._response_json)


SAMPLE_SNAPSHOT = {
    "uid": "u1",
    "name": "Mohamed Alaa",
    "headline": "Flutter & AI Systems Engineer",
    "about": "Builds cross-platform Flutter apps and FastAPI Gemini backends.",
    "skills": ["Flutter", "Dart", "Firebase", "FastAPI", "Python"],
    "projects": [
        {
            "title": "ConnectHub",
            "description": "AI social network and CV-to-portfolio platform.",
            "technologies": ["Flutter", "Firebase", "FastAPI"],
        }
    ],
    "experience": [
        {
            "role": "Senior Flutter Engineer",
            "company": "Tech Labs",
            "description": "Built real-time messaging and portfolio systems.",
        }
    ],
}


def test_ask_portfolio_endpoint_uses_gemini_json():
    app = create_app()
    fake = _FakeGeminiService(
        {
            "answer": "Mohamed Alaa is skilled in Flutter, Dart, Firebase, FastAPI, and Python.",
            "grounded_facts": ["Skills: Flutter, Dart, Firebase, FastAPI, Python"],
            "confidence": "high",
        }
    )
    app.dependency_overrides[get_ai_features_service] = lambda: AiFeaturesService(fake)  # type: ignore[arg-type]

    client = TestClient(app)
    resp = client.post(
        "/ai/portfolio/ask",
        json={"question": "What are their top skills?", "portfolio_snapshot": SAMPLE_SNAPSHOT},
    )
    assert resp.status_code == 200
    body = resp.json()
    assert body["success"] is True
    assert "Flutter" in body["data"]["answer"]
    assert body["data"]["source"] == "gemini"


def test_ask_portfolio_endpoint_graceful_grounded_fallback():
    app = create_app()
    app.dependency_overrides[get_ai_features_service] = lambda: AiFeaturesService(
        _FakeGeminiService(fail=True)  # type: ignore[arg-type]
    )

    client = TestClient(app)
    resp = client.post(
        "/ai/portfolio/ask",
        json={"question": "What projects have they built?", "portfolio_snapshot": SAMPLE_SNAPSHOT},
    )
    assert resp.status_code == 200
    data = resp.json()["data"]
    assert "ConnectHub" in data["answer"]
    assert data["source"] == "grounded_fallback"


def test_ats_analyze_endpoint_fallback_scores_and_finds_gaps():
    app = create_app()
    app.dependency_overrides[get_ai_features_service] = lambda: AiFeaturesService(
        _FakeGeminiService(fail=True)  # type: ignore[arg-type]
    )

    client = TestClient(app)
    resp = client.post(
        "/ai/ats/analyze",
        json={
            "job_description": "Looking for a Senior Flutter and Firebase engineer with Docker and Kubernetes experience.",
            "portfolio_snapshot": SAMPLE_SNAPSHOT,
        },
    )
    assert resp.status_code == 200
    data = resp.json()["data"]
    assert 0 <= data["match_score"] <= 100
    assert "Flutter" in data["matched_skills"]
    assert "Docker" in data["missing_skills"]
    assert len(data["tailored_bullets"]) >= 1
    assert "Mohamed Alaa" in data["cover_letter_draft"]


def test_semantic_search_ranks_best_candidate_first():
    app = create_app()
    app.dependency_overrides[get_ai_features_service] = lambda: AiFeaturesService(
        _FakeGeminiService(fail=True)  # type: ignore[arg-type]
    )

    client = TestClient(app)
    resp = client.post(
        "/ai/search/semantic",
        json={
            "query": "Flutter engineer with Firebase and FastAPI",
            "candidates": [
                {
                    "uid": "u2",
                    "name": "Designer Only",
                    "headline": "Brand Illustrator",
                    "skills": ["Figma", "Photoshop"],
                },
                SAMPLE_SNAPSHOT,
            ],
            "top_k": 5,
        },
    )
    assert resp.status_code == 200
    results = resp.json()["data"]["results"]
    assert len(results) == 1
    assert results[0]["uid"] == "u1"
    assert results[0]["score"] >= 50
