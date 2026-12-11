
from fastapi.testclient import TestClient

from app.main import app


def test_cors_allows_localhost_origin():
    with TestClient(app) as client:
        response = client.get(
            "/health",
            headers={
                "Origin": "http://localhost:3000"
            }
        )

    assert response.status_code == 200
    assert response.headers["access-control-allow-origin"] == (
        "http://localhost:3000"
    )


def test_cors_allows_authorized_preflight_request():
    with TestClient(app) as client:
        response = client.options(
            "/api/v1/customers",
            headers={
                "Origin": "http://localhost:3000",
                "Access-Control-Request-Method": "GET",
                "Access-Control-Request-Headers": "authorization"
            }
        )

    assert response.status_code == 200
    assert response.headers["access-control-allow-origin"] == (
        "http://localhost:3000"
    )
    assert "GET" in response.headers["access-control-allow-methods"]
    assert "authorization" in (
        response.headers["access-control-allow-headers"].lower()
    )


def test_cors_rejects_unauthorized_preflight_origin():
    with TestClient(app) as client:
        response = client.options(
            "/api/v1/customers",
            headers={
                "Origin": "https://unauthorized.example",
                "Access-Control-Request-Method": "GET"
            }
        )

    assert response.status_code == 400
    assert "access-control-allow-origin" not in response.headers


def test_cors_does_not_allow_unauthorized_origin():
    with TestClient(app) as client:
        response = client.get(
            "/health",
            headers={
                "Origin": "https://unauthorized.example"
            }
        )

    assert response.status_code == 200
    assert "access-control-allow-origin" not in response.headers
