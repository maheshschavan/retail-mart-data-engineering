from fastapi.testclient import TestClient

from app.main import app


def test_unauthenticated_error_does_not_expose_internal_details():
    with TestClient(app) as client:
        response = client.get("/api/v1/customers")

    assert response.status_code == 401

    body = response.json()
    assert body["status"] == "error"
    assert body["error"]["details"] is None
    assert "credentials" in body["error"]["message"].lower()


def test_unauthenticated_error_does_not_expose_submitted_input():
    with TestClient(app) as client:
        response = client.get(
            "/api/v1/customers",
            params={"limit": 0},
        )

    assert response.status_code == 401

    body = response.json()
    assert body["status"] == "error"
    assert body["error"]["details"] is None

    response_text = response.text.lower()
    assert "input" not in response_text
    assert "invalid-token" not in response_text

def test_validation_error_does_not_expose_submitted_input(client):
    response = client.get(
        "/api/v1/customers",
        params={"limit": 0},
    )

    assert response.status_code == 422

    body = response.json()

    assert body["status"] == "error"
    assert body["error"]["code"] == "validation_error"
    assert body["error"]["message"] == "Request validation failed."

    details = body["error"]["details"]
    assert isinstance(details, list)
    assert len(details) > 0

    for error in details:
        assert set(error.keys()) == {"field", "message", "type"}
        assert "input" not in error
        assert "ctx" not in error

    assert "traceback" not in response.text.lower()