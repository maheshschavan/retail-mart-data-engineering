from datetime import datetime, timedelta, timezone

import jwt
import pytest
from fastapi.testclient import TestClient

from app.main import app
from app.core.config import settings


@pytest.fixture
def auth_test_client():
    with TestClient(app) as client:
        yield client


def assert_safe_unauthorized_response(response):
    assert response.status_code == 401

    body = response.json()
    assert body["status"] == "error"
    assert body["error"]["details"] is None

    response_text = response.text.lower()
    assert "traceback" not in response_text
    assert settings.JWT_SECRET_KEY not in response.text


def test_auth_me_rejects_missing_token(auth_test_client):
    response = auth_test_client.get("/api/v1/auth/me")

    assert_safe_unauthorized_response(response)


def test_auth_me_rejects_invalid_token(auth_test_client):
    response = auth_test_client.get(
        "/api/v1/auth/me",
        headers={"Authorization": "Bearer invalid-token"},
    )

    assert_safe_unauthorized_response(response)


def test_auth_me_rejects_malformed_token(auth_test_client):
    response = auth_test_client.get(
        "/api/v1/auth/me",
        headers={"Authorization": "Bearer not.a.valid.jwt"},
    )

    assert_safe_unauthorized_response(response)


def test_auth_me_rejects_expired_token(auth_test_client):
    now = datetime.now(timezone.utc)

    payload = {
        "sub": settings.API_CLIENT_ID,
        "iss": "retailmart-api",
        "iat": now - timedelta(minutes=10),
        "exp": now - timedelta(minutes=5),
    }

    expired_token = jwt.encode(
        payload,
        settings.JWT_SECRET_KEY,
        algorithm=settings.JWT_ALGORITHM,
    )

    response = auth_test_client.get(
        "/api/v1/auth/me",
        headers={"Authorization": f"Bearer {expired_token}"},
    )

    assert_safe_unauthorized_response(response)

def test_auth_me_accepts_valid_token():
    from app.services.auth import create_access_token

    token, _ = create_access_token(settings.API_CLIENT_ID)

    with TestClient(app) as client:
        response = client.get(
            "/api/v1/auth/me",
            headers={"Authorization": f"Bearer {token}"},
        )

    assert response.status_code == 200
    assert response.json()["client_id"] == settings.API_CLIENT_ID