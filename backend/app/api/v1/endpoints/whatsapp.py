"""One approved SOS template per consented primary contact and event."""
import hashlib
import hmac
import os
import re
import time
import uuid

import httpx
from fastapi import APIRouter, Depends, HTTPException, Request
from fastapi.responses import PlainTextResponse
from pydantic import BaseModel, Field
from sqlalchemy import Column, Integer, String, UniqueConstraint
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.core.deps import get_current_user, oauth2_scheme
from app.core.security import decode_token
from app.db.session import get_db
from app.models.models import Base

router = APIRouter()


def verified_session(user=Depends(get_current_user), token=Depends(oauth2_scheme)):
    claims = decode_token(token)
    if claims.get("type") != "access" or claims.get("password_verified") is not True:
        raise HTTPException(403, "Password sign-in required")
    return user


class Consent(Base):
    __tablename__ = "sos_consent"
    owner = Column(String(128), primary_key=True)
    phone = Column(String(16), primary_key=True)
    verified_at = Column(Integer, nullable=False)
    evidence = Column(String(256), nullable=False)
    revoked_at = Column(Integer)


class Attempt(Base):
    __tablename__ = "sos_attempt"
    owner = Column(String(128), primary_key=True)
    event = Column(String(96), primary_key=True)
    phone = Column(String(16), nullable=False)
    slot = Column(Integer, nullable=False)
    receipt = Column(String(36), unique=True, nullable=False)
    provider = Column(String(256), unique=True)
    status = Column(String(32), nullable=False)
    __table_args__ = (UniqueConstraint("owner", "slot"), UniqueConstraint("phone", "slot"))


class Alert(BaseModel):
    owner: str = Field(max_length=128)
    event: str = Field(pattern=r"^sos_[0-9]{12,18}_[0-9]{1,12}$")
    phone: str = Field(pattern=r"^\+[1-9][0-9]{7,14}$")
    message: str = Field(max_length=600)


def config():
    keys = ("TOKEN", "PHONE_ID", "VERSION", "TEMPLATE", "LANGUAGE", "APP_SECRET", "VERIFY_TOKEN")
    env = {key: os.getenv("WA_" + key) for key in keys}
    if not all(env.values()) or not env["PHONE_ID"].isdigit() or not re.fullmatch(r"v\d+\.\d+", env["VERSION"]):
        raise HTTPException(503, "Configuration required")
    return env


def submit(env, alert, receipt):
    # Only approved positional parameters. Never relay arbitrary client text.
    match = re.fullmatch(
        r"EMERGENCY SOS - RiderMate\n\n([\w .'-]{1,64}) has activated an emergency alert and may need immediate assistance\.\n\n"
        r"Location: (Location unavailable|Sharing off|https://maps\.google\.com/\?q=-?\d{1,2}\.\d{6},-?\d{1,3}\.\d{6})"
        r"(?:\nLocation updated: ([0-9T: .Z-]{20,32}))?\nTime: ([0-9T: .Z-]{20,32})"
        r"(?:\nVehicle: ([\w .'-]{1,80}))?\n\nPlease contact the rider immediately\.", alert.message)
    if not match:
        raise ValueError("Invalid alert")
    values = [v or "Unavailable" for v in match.groups()]
    template = {"name": env["TEMPLATE"], "language": {"code": env["LANGUAGE"]},
                "components": [{"type": "body", "parameters": [{"type": "text", "text": v} for v in values]}]}
    response = httpx.post(f"https://graph.facebook.com/{env['VERSION']}/{env['PHONE_ID']}/messages",
                          headers={"Authorization": "Bearer " + env["TOKEN"]},
                          json={"messaging_product": "whatsapp", "to": alert.phone[1:], "type": "template",
                                "template": template, "biz_opaque_callback_data": receipt},
                          timeout=1.2)
    response.raise_for_status()
    return response.json()["messages"][0]["id"]


@router.post("/whatsapp")
def send(alert: Alert, user=Depends(verified_session), db: Session = Depends(get_db)):
    if alert.owner != user.id:
        raise HTTPException(403)
    consent = db.get(Consent, (user.id, alert.phone))
    if not consent or consent.revoked_at or not consent.evidence or not consent.verified_at:
        raise HTTPException(403, "Recipient consent required")
    existing = db.get(Attempt, (user.id, alert.event))
    if existing:
        if existing.phone != alert.phone:
            raise HTTPException(409)
        return {"status": existing.status}
    env = config()
    now = int(time.time())
    if abs(now - int(alert.event.split("_")[1]) // 1000000) > 60:
        raise HTTPException(422, "Expired event")
    item = Attempt(owner=user.id, phone=alert.phone, slot=now // 60, event=alert.event,
                   receipt=str(uuid.uuid4()), status="Outcome unknown")
    db.add(item)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(429, "Duplicate or rate limited")
    try:
        provider = submit(env, alert, item.receipt)
        status = "Submitted" if provider else "Outcome unknown"
    except httpx.HTTPStatusError as error:
        provider = None
        status = "Failed" if error.response.status_code < 500 else "Outcome unknown"
    except (httpx.RequestError, ValueError, KeyError, IndexError, TypeError):
        provider, status = None, "Outcome unknown"
    db.query(Attempt).filter_by(receipt=item.receipt, status="Outcome unknown").update(
        {"provider": provider, "status": status})
    db.commit()
    db.refresh(item)
    return {"status": item.status}


@router.get("/whatsapp/status/{event}")
def receipt_status(event: str, user=Depends(verified_session), db: Session = Depends(get_db)):
    item = db.get(Attempt, (user.id, event))
    if not item:
        raise HTTPException(404)
    return {"status": item.status}


@router.get("/whatsapp/webhook", response_class=PlainTextResponse)
def verify(request: Request):
    params = request.query_params
    if params.get("hub.mode") != "subscribe" or not hmac.compare_digest(
            params.get("hub.verify_token", ""), config()["VERIFY_TOKEN"]):
        raise HTTPException(403)
    return params.get("hub.challenge", "")


@router.post("/whatsapp/webhook")
async def receive(request: Request, db: Session = Depends(get_db)):
    env = config()
    expected = "sha256=" + hmac.new(env["APP_SECRET"].encode(), await request.body(), hashlib.sha256).hexdigest()
    if not hmac.compare_digest(expected, request.headers.get("x-hub-signature-256", "")):
        raise HTTPException(403)
    for entry in (await request.json()).get("entry", []):
        for change in entry.get("changes", []):
            value = change["value"]
            if value.get("metadata", {}).get("phone_number_id") != env["PHONE_ID"]:
                continue
            for update in value.get("statuses", []):
                status = {"sent": "Sent", "delivered": "Delivered", "read": "Delivered", "failed": "Failed"}.get(update.get("status"))
                if not status or not update.get("id"):
                    continue
                row = db.query(Attempt).filter_by(provider=update["id"]).first()
                if not row and update.get("biz_opaque_callback_data"):
                    row = db.query(Attempt).filter_by(receipt=update["biz_opaque_callback_data"], provider=None).first()
                if row and row.phone[1:] == update.get("recipient_id"):
                    allowed = ["Submitted", "Outcome unknown"]
                    if status != "Sent":
                        allowed.append("Sent")
                    db.query(Attempt).filter(Attempt.receipt == row.receipt, Attempt.status.in_(allowed)).update(
                        {"status": status, "provider": update["id"]}, synchronize_session=False)
    db.commit()
    return {"ok": True}
