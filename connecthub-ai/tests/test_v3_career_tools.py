"""Tests for ConnectHub v3 Salary Coach and 12-Week Career Roadmap endpoints."""

from __future__ import annotations

from fastapi.testclient import TestClient

from app.dependencies.services import get_ai_features_service
from app.main import create_app
from app.services.ai_features_service import AiFeaturesService


class _OfflineGemini:
    async def generate_json(self, prompt: str) -> str:
        raise RuntimeError("offline")


def test_salary_negotiate_and_roadmap_endpoints():
    app = create_app()
    app.dependency_overrides[get_ai_features_service] = lambda: AiFeaturesService(
        _OfflineGemini()  # type: ignore[arg-type]
    )
    client = TestClient(app)

    sal_resp = client.post(
        "/ai/salary/negotiate",
        json={
            "role": "Senior Flutter Engineer",
            "location": "Remote",
            "offered_base_usd": 120000,
            "years_experience": 4,
        },
    )
    assert sal_resp.status_code == 200
    sal_data = sal_resp.json()["data"]
    assert sal_data["suggested_counter_base_usd"] > 120000
    assert "Senior Flutter Engineer" in sal_data["negotiation_email_script"]

    road_resp = client.post(
        "/ai/roadmap/generate",
        json={
            "dream_role": "Staff Flutter & AI Architect",
            "portfolio_snapshot": {"skills": ["Flutter", "FastAPI"]},
        },
    )
    assert road_resp.status_code == 200
    milestones = road_resp.json()["data"]["milestones"]
    assert len(milestones) == 4
    assert milestones[0]["week_range"] == "Weeks 1-3"
