"""Tests for ConnectHub v2 AI Mock Interview Coach endpoints."""

from __future__ import annotations

from fastapi.testclient import TestClient

from app.dependencies.services import get_ai_features_service
from app.main import create_app
from app.services.ai_features_service import AiFeaturesService


class _OfflineGemini:
    async def generate_json(self, prompt: str) -> str:
        raise RuntimeError("offline")


def test_interview_start_and_evaluate_endpoints():
    app = create_app()
    app.dependency_overrides[get_ai_features_service] = lambda: AiFeaturesService(
        _OfflineGemini()  # type: ignore[arg-type]
    )
    client = TestClient(app)

    start_resp = client.post(
        "/ai/interview/start",
        json={
            "target_role": "Senior Flutter Engineer",
            "portfolio_snapshot": {
                "skills": ["Flutter", "Firebase", "FastAPI"],
                "projects": [{"title": "ConnectHub", "description": "AI social platform"}],
            },
            "num_questions": 4,
        },
    )
    assert start_resp.status_code == 200
    questions = start_resp.json()["data"]["questions"]
    assert len(questions) == 4
    assert "ConnectHub" in questions[0]["question"]

    eval_resp = client.post(
        "/ai/interview/evaluate",
        json={
            "target_role": "Senior Flutter Engineer",
            "question": questions[0]["question"],
            "candidate_answer": "I designed denormalized Firestore snapshots which reduced web portfolio reads by 65% and cut load time to 300ms for 5000 users.",
        },
    )
    assert eval_resp.status_code == 200
    eval_data = eval_resp.json()["data"]
    assert 50 <= eval_data["score"] <= 100
    assert len(eval_data["strengths"]) >= 1
    assert len(eval_data["sample_strong_answer"]) > 10
