"""Tests for ConnectHub v7 AI Cold Outreach Sequence endpoint."""

from __future__ import annotations

from fastapi.testclient import TestClient

from app.dependencies.services import get_ai_features_service
from app.main import create_app
from app.services.ai_features_service import AiFeaturesService


class _OfflineGemini:
    async def generate_json(self, prompt: str) -> str:
        raise RuntimeError("offline")


def test_outreach_sequence_endpoint():
    app = create_app()
    app.dependency_overrides[get_ai_features_service] = lambda: AiFeaturesService(
        _OfflineGemini()  # type: ignore[arg-type]
    )
    client = TestClient(app)

    resp = client.post(
        "/ai/outreach/sequence",
        json={
            "recipient_name": "Alex",
            "company": "Stripe",
            "target_role": "Senior Flutter Engineer",
            "portfolio_snapshot": {
                "name": "Mohamed Alaa",
                "skills": ["Flutter", "Firebase", "FastAPI"],
            },
        },
    )
    assert resp.status_code == 200
    steps = resp.json()["data"]["steps"]
    assert len(steps) == 3
    assert "Stripe" in steps[0]["subject"]
    assert "Alex" in steps[0]["message"]
