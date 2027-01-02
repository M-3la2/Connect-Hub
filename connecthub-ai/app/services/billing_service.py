"""
ConnectHub Billing Service — Real Stripe (Global USD) + Paymob / Fawry (Egypt EGP)
===================================================================================

Supports:
  1. Stripe Checkout Sessions (USD): $7/mo subscription or $19 one-time Launch Pass
  2. Paymob Egypt Intention API (EGP): 199 EGP/mo or 499 EGP one-time (Card, Meeza,
     Vodafone Cash / Mobile Wallets, and Fawry Pay)
  3. Cryptographic webhook signature verification (Stripe HMAC-SHA256, Paymob HMAC-SHA512)
"""

from __future__ import annotations

import hashlib
import hmac
from typing import Any, Dict, Literal, Optional

import httpx
from fastapi import HTTPException, status

from app.config.settings import settings

PlanKey = Literal["monthly", "one_time"]

STRIPE_PLANS_USD: Dict[str, Dict[str, Any]] = {
    "monthly": {
        "name": "ConnectHub Job-Hunt Pro (Monthly)",
        "unit_amount": 700,  # $7.00
        "currency": "usd",
        "mode": "subscription",
        "interval": "month",
    },
    "one_time": {
        "name": "ConnectHub Job-Hunt Pro (Launch Pass)",
        "unit_amount": 1900,  # $19.00
        "currency": "usd",
        "mode": "payment",
    },
}

PAYMOB_PLANS_EGP: Dict[str, Dict[str, Any]] = {
    "monthly": {
        "name": "ConnectHub Job-Hunt Pro (Monthly - Egypt)",
        "amount_cents": 19900,  # 199 EGP
        "currency": "EGP",
    },
    "one_time": {
        "name": "ConnectHub Job-Hunt Pro (Launch Pass - Egypt)",
        "amount_cents": 49900,  # 499 EGP
        "currency": "EGP",
    },
}


class BillingService:
    """Real payment gateway adapter for Stripe (Global) and Paymob/Fawry (Egypt)."""

    @staticmethod
    def status_summary() -> Dict[str, Any]:
        stripe_ready = bool(settings.stripe_secret_key.strip())
        paymob_ready = bool(
            settings.paymob_secret_key.strip()
            and settings.paymob_public_key.strip()
            and settings.paymob_integration_ids.strip()
        )
        return {
            "stripe_live": stripe_ready,
            "paymob_live": paymob_ready,
            "custom_domain": settings.public_app_url,
            "plans": {
                "usd": {"monthly": 7, "one_time": 19},
                "egp": {"monthly": 199, "one_time": 499},
            },
        }

    @staticmethod
    async def create_stripe_checkout(
        *,
        uid: str,
        email: str,
        plan: PlanKey,
        success_url: Optional[str] = None,
        cancel_url: Optional[str] = None,
    ) -> Dict[str, Any]:
        secret = settings.stripe_secret_key.strip()
        if not secret:
            raise HTTPException(
                status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                detail="Stripe is not configured yet. Set STRIPE_SECRET_KEY on connecthub-ai.",
            )

        spec = STRIPE_PLANS_USD[plan]
        base = settings.public_app_url.rstrip("/")
        form_data: Dict[str, str] = {
            "mode": spec["mode"],
            "success_url": success_url or f"{base}/#/app?billing=success&provider=stripe",
            "cancel_url": cancel_url or f"{base}/#/app?billing=cancelled&provider=stripe",
            "customer_email": email,
            "client_reference_id": uid,
            "metadata[uid]": uid,
            "metadata[plan]": plan,
            "line_items[0][quantity]": "1",
            "line_items[0][price_data][currency]": spec["currency"],
            "line_items[0][price_data][unit_amount]": str(spec["unit_amount"]),
            "line_items[0][price_data][product_data][name]": spec["name"],
        }
        if spec["mode"] == "subscription":
            form_data["line_items[0][price_data][recurring][interval]"] = spec["interval"]

        async with httpx.AsyncClient(timeout=20.0) as client:
            resp = await client.post(
                "https://api.stripe.com/v1/checkout/sessions",
                data=form_data,
                auth=(secret, ""),
            )

        if resp.status_code >= 400:
            raise HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail=f"Stripe checkout creation failed ({resp.status_code}).",
            )

        payload = resp.json()
        return {
            "provider": "stripe",
            "session_id": payload.get("id", ""),
            "checkout_url": payload.get("url", ""),
            "currency": "USD",
            "plan": plan,
        }

    @staticmethod
    async def create_paymob_checkout(
        *,
        uid: str,
        email: str,
        full_name: str,
        phone: str,
        plan: PlanKey,
    ) -> Dict[str, Any]:
        secret = settings.paymob_secret_key.strip()
        public_key = settings.paymob_public_key.strip()
        raw_ids = [
            int(x.strip())
            for x in settings.paymob_integration_ids.split(",")
            if x.strip().isdigit()
        ]
        if not secret or not public_key or not raw_ids:
            raise HTTPException(
                status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                detail=(
                    "Paymob Egypt is not configured yet. Set PAYMOB_SECRET_KEY, "
                    "PAYMOB_PUBLIC_KEY, and PAYMOB_INTEGRATION_IDS (Card/Meeza/Wallet/Fawry)."
                ),
            )

        spec = PAYMOB_PLANS_EGP[plan]
        parts = (full_name.strip() or "ConnectHub User").split(" ", 1)
        first_name = parts[0]
        last_name = parts[1] if len(parts) > 1 else "Builder"
        base = settings.public_app_url.rstrip("/")

        body = {
            "amount": spec["amount_cents"],
            "currency": spec["currency"],
            "payment_methods": raw_ids,
            "items": [
                {
                    "name": spec["name"],
                    "amount": spec["amount_cents"],
                    "description": f"ConnectHub Pro ({plan})",
                    "quantity": 1,
                }
            ],
            "billing_data": {
                "first_name": first_name,
                "last_name": last_name,
                "email": email,
                "phone_number": phone.strip() or "+201000000000",
                "country": "EG",
                "city": "Cairo",
                "street": "NA",
                "building": "NA",
                "floor": "NA",
                "apartment": "NA",
            },
            "special_reference": f"ch_{uid}_{plan}",
            "redirection_url": f"{base}/#/app?billing=success&provider=paymob",
            "extras": {"uid": uid, "plan": plan},
        }

        async with httpx.AsyncClient(timeout=20.0) as client:
            resp = await client.post(
                "https://accept.paymob.com/v1/intention/",
                json=body,
                headers={"Authorization": f"Token {secret}"},
            )

        if resp.status_code >= 400:
            raise HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail=f"Paymob intention creation failed ({resp.status_code}).",
            )

        data = resp.json()
        client_secret = data.get("client_secret", "")
        checkout_url = (
            f"https://accept.paymob.com/unifiedcheckout/"
            f"?publicKey={public_key}&clientSecret={client_secret}"
        )
        return {
            "provider": "paymob",
            "intention_id": data.get("id", ""),
            "checkout_url": checkout_url,
            "currency": "EGP",
            "plan": plan,
            "methods_supported": ["Card", "Meeza", "Mobile Wallets", "Fawry"],
        }

    @staticmethod
    def verify_stripe_signature(raw_body: bytes, sig_header: str, webhook_secret: str) -> bool:
        """Verifies Stripe-Signature HMAC-SHA256 header."""
        if not sig_header or not webhook_secret:
            return False
        parts = dict(
            item.split("=", 1) for item in sig_header.split(",") if "=" in item
        )
        timestamp = parts.get("t")
        signature = parts.get("v1")
        if not timestamp or not signature:
            return False
        signed_payload = f"{timestamp}.".encode("utf-8") + raw_body
        expected = hmac.new(
            webhook_secret.encode("utf-8"), signed_payload, hashlib.sha256
        ).hexdigest()
        return hmac.compare_digest(expected, signature)

    @staticmethod
    def verify_paymob_hmac(concatenated_fields: str, received_hmac: str, hmac_secret: str) -> bool:
        """Verifies Paymob HMAC-SHA512 webhook signature."""
        if not received_hmac or not hmac_secret:
            return False
        expected = hmac.new(
            hmac_secret.encode("utf-8"),
            concatenated_fields.encode("utf-8"),
            hashlib.sha512,
        ).hexdigest()
        return hmac.compare_digest(expected, received_hmac.lower())
