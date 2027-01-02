"""Tests for Stripe (Global USD) and Paymob/Fawry (Egypt EGP) billing endpoints."""

from __future__ import annotations

import hashlib
import hmac

from fastapi.testclient import TestClient

from app.main import app
from app.services.billing_service import BillingService

client = TestClient(app)


def test_billing_status_reports_plans_and_gateway_flags():
    resp = client.get("/billing/status")
    assert resp.status_code == 200
    body = resp.json()["data"]
    assert body["plans"]["usd"]["monthly"] == 7
    assert body["plans"]["usd"]["one_time"] == 19
    assert body["plans"]["egp"]["monthly"] == 199
    assert body["plans"]["egp"]["one_time"] == 499
    assert isinstance(body["stripe_live"], bool)
    assert isinstance(body["paymob_live"], bool)


def test_stripe_and_paymob_checkout_return_503_when_keys_not_set():
    r1 = client.post(
        "/billing/checkout/stripe",
        json={"uid": "u1", "email": "dev@example.com", "plan": "one_time"},
    )
    assert r1.status_code == 503

    r2 = client.post(
        "/billing/checkout/paymob",
        json={"uid": "u1", "email": "dev@example.com", "plan": "one_time"},
    )
    assert r2.status_code == 503


def test_stripe_hmac_sha256_verification():
    secret = "whsec_test_123"
    raw = b'{"type":"checkout.session.completed"}'
    ts = "1700000000"
    sig = hmac.new(secret.encode(), f"{ts}.".encode() + raw, hashlib.sha256).hexdigest()
    header = f"t={ts},v1={sig}"

    assert BillingService.verify_stripe_signature(raw, header, secret) is True
    assert BillingService.verify_stripe_signature(raw, "t=1,v1=bad", secret) is False


def test_paymob_hmac_sha512_verification():
    secret = "paymob_hmac_secret"
    concat = "4990012345True"
    expected = hmac.new(secret.encode(), concat.encode(), hashlib.sha512).hexdigest()

    assert BillingService.verify_paymob_hmac(concat, expected, secret) is True
    assert BillingService.verify_paymob_hmac(concat, "invalid", secret) is False
