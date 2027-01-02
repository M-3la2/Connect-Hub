"""
ConnectHub Billing Router — Stripe (Global USD) + Paymob / Fawry (Egypt EGP)
"""

from __future__ import annotations

import json
from typing import Literal, Optional

from fastapi import APIRouter, Header, HTTPException, Request, status
from pydantic import BaseModel, Field

from app.config.settings import settings
from app.schemas.api_response import ApiResponse
from app.services.billing_service import BillingService

router = APIRouter(prefix="/billing", tags=["Billing"])


class StripeCheckoutRequest(BaseModel):
    uid: str = Field(..., min_length=1)
    email: str = Field(..., min_length=3)
    plan: Literal["monthly", "one_time"] = "one_time"
    success_url: Optional[str] = None
    cancel_url: Optional[str] = None


class PaymobCheckoutRequest(BaseModel):
    uid: str = Field(..., min_length=1)
    email: str = Field(..., min_length=3)
    full_name: str = Field(default="ConnectHub Builder")
    phone: str = Field(default="+201000000000")
    plan: Literal["monthly", "one_time"] = "one_time"


@router.get("/status", response_model=ApiResponse[dict])
async def billing_status() -> ApiResponse[dict]:
    """Reports whether Stripe and Paymob/Fawry are live or awaiting credentials."""
    return ApiResponse(
        message="Billing gateway status",
        data=BillingService.status_summary(),
    )


@router.post("/checkout/stripe", response_model=ApiResponse[dict])
async def create_stripe_checkout(payload: StripeCheckoutRequest) -> ApiResponse[dict]:
    """Creates a hosted Stripe Checkout session in USD."""
    result = await BillingService.create_stripe_checkout(
        uid=payload.uid,
        email=payload.email,
        plan=payload.plan,
        success_url=payload.success_url,
        cancel_url=payload.cancel_url,
    )
    return ApiResponse(message="Stripe checkout session created", data=result)


@router.post("/checkout/paymob", response_model=ApiResponse[dict])
async def create_paymob_checkout(payload: PaymobCheckoutRequest) -> ApiResponse[dict]:
    """Creates a Paymob Egypt Unified Checkout session (Card, Meeza, Wallets, Fawry) in EGP."""
    result = await BillingService.create_paymob_checkout(
        uid=payload.uid,
        email=payload.email,
        full_name=payload.full_name,
        phone=payload.phone,
        plan=payload.plan,
    )
    return ApiResponse(message="Paymob Egypt checkout session created", data=result)


@router.post("/webhook/stripe")
async def stripe_webhook(
    request: Request,
    stripe_signature: str = Header(default="", alias="Stripe-Signature"),
) -> dict:
    """Idempotent Stripe webhook verifying HMAC-SHA256 signature."""
    raw = await request.body()
    if not BillingService.verify_stripe_signature(
        raw, stripe_signature, settings.stripe_webhook_secret
    ):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid Stripe webhook signature.",
        )
    event = json.loads(raw.decode("utf-8"))
    return {"received": True, "event_type": event.get("type", "")}


@router.post("/webhook/paymob")
async def paymob_webhook(request: Request, hmac_param: str = "") -> dict:
    """Idempotent Paymob/Fawry webhook verifying HMAC-SHA512 signature."""
    payload = await request.json()
    received = hmac_param or request.query_params.get("hmac", "")
    obj = payload.get("obj", {})
    concat = f"{obj.get('amount_cents', '')}{obj.get('id', '')}{obj.get('success', '')}"
    if not BillingService.verify_paymob_hmac(concat, received, settings.paymob_hmac_secret):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid Paymob HMAC signature.",
        )
    return {"received": True, "success": bool(obj.get("success", False))}
