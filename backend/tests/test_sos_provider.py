import hashlib
import hmac
import json
import time
from types import SimpleNamespace

import httpx
import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import Session
from sqlalchemy.pool import StaticPool

from app.api.v1.endpoints import whatsapp as wa


@pytest.fixture
def setup(monkeypatch):
    app = FastAPI()
    app.include_router(wa.router)
    engine = create_engine("sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool)
    wa.Base.metadata.create_all(engine)
    with Session(engine) as db:
        app.dependency_overrides[wa.get_db] = lambda: db
        app.dependency_overrides[wa.verified_session] = lambda: SimpleNamespace(id="a")
        for key in ["TOKEN", "TEMPLATE", "LANGUAGE", "VERIFY_TOKEN", "APP_SECRET", "PHONE_ID", "VERSION"]:
            monkeypatch.setenv("WA_" + key, "v1.0" if key == "VERSION" else "123")
        body = dict(owner="a", phone="+12025550101", event=f"sos_{time.time_ns()//1000}_1",
                    message="EMERGENCY SOS - RiderMate\n\nA rider has activated an emergency alert and may need immediate assistance.\n\nLocation: Location unavailable\nTime: 2026-12-22T01:00:00.000Z\n\nPlease contact the rider immediately.")
        db.add(wa.Consent(owner="a", phone=body["phone"], verified_at=1, evidence="mock"))
        db.commit()
        calls = []
        def fake(url, **kwargs):
            calls.append(kwargs["json"])
            return httpx.Response(200, request=httpx.Request("POST", url), json={"messages": [{"id": "mock-id"}]})
        monkeypatch.setattr(wa.httpx, "post", fake)
        yield TestClient(app), db, body, calls


def test_authorization_and_config(setup, monkeypatch):
    client, db, body, calls = setup
    assert client.post("/whatsapp", json={**body, "owner": "b"}).status_code == 403
    assert client.post("/whatsapp", json={**body, "phone": "+12025550102"}).status_code == 403
    monkeypatch.delenv("WA_TOKEN")
    assert client.post("/whatsapp", json=body).status_code == 503
    client.app.dependency_overrides.pop(wa.verified_session)
    assert client.post("/whatsapp", json=body).status_code == 401
    assert not calls


def test_submission_replay_limits_and_verified_status(setup):
    client, db, body, calls = setup
    for _ in range(2):
        assert client.post("/whatsapp", json=body).json()["status"] == "Submitted"
    assert len(calls) == 1 and calls[0]["type"] == "template"
    assert client.post("/whatsapp", json={**body, "event": body["event"]+"2"}).status_code == 429
    for status, result in [("sent", "Sent"), ("delivered", "Delivered"), ("sent", "Delivered")]:
        value = {"metadata": {"phone_number_id": "123"}, "statuses": [
            {"id": "mock-id", "status": status, "recipient_id": body["phone"][1:]}]}
        raw = json.dumps({"entry": [{"changes": [{"value": value}]}]}).encode()
        assert client.post("/whatsapp/webhook", content=raw).status_code == 403
        signature = hmac.new(b"123", raw, hashlib.sha256).hexdigest()
        assert client.post("/whatsapp/webhook", content=raw, headers={"X-Hub-Signature-256": "sha256="+signature}).is_success
        assert client.post("/whatsapp", json=body).json()["status"] == result
    assert client.get("/whatsapp/status/" + body["event"]).json() == {"status": "Delivered"}
    assert len(calls) == 1


@pytest.mark.parametrize("timeout", [True, False])
def test_provider_failure(setup, monkeypatch, timeout):
    client, db, body, calls = setup
    def fail(url, **kwargs):
        calls.append(1)
        if timeout:
            raise httpx.ReadTimeout("mock")
        return httpx.Response(400, request=httpx.Request("POST", url))
    monkeypatch.setattr(wa.httpx, "post", fail)
    for _ in range(2):
        assert client.post("/whatsapp", json=body).json()["status"] == ("Outcome unknown" if timeout else "Failed")
    assert calls == [1]


def test_password_scoped_session():
    from app.core.security import create_access_token
    from fastapi import HTTPException
    user = SimpleNamespace(id="a")
    with pytest.raises(HTTPException):
        wa.verified_session(user, create_access_token("a"))
    assert wa.verified_session(user, create_access_token("a", password_verified=True)) == user


def test_revocation_and_expired_event(setup):
    client, db, body, calls = setup
    assert client.post("/whatsapp", json={**body, "event": "sos_1000000000000000_1"}).status_code == 422
    db.query(wa.Consent).update({"revoked_at": 1})
    db.commit()
    assert client.post("/whatsapp", json=body).status_code == 403
    assert not calls


def test_additive_migration_preserves_existing_data(monkeypatch):
    import importlib.util
    from pathlib import Path
    from sqlalchemy import inspect, text
    spec = importlib.util.spec_from_file_location("migration", Path(__file__).parents[1]/"alembic/versions/0003_sos.py")
    migration = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(migration)
    with create_engine("sqlite://").begin() as connection:
        monkeypatch.setattr(migration.op, "get_bind", lambda: connection)
        connection.execute(text("create table existing(id integer)"))
        connection.execute(text("insert into existing values (42)"))
        migration.upgrade()
        migration.upgrade()
        assert set(inspect(connection).get_table_names()) == {"sos_consent", "sos_attempt", "existing"}
        assert connection.execute(text("select id from existing")).scalar() == 42
