
from fastapi.testclient import TestClient

from app.main import app


def test_root_endpoint(client):
    response = client.get("/")
    assert response.status_code == 200
    assert response.json()["status"] == "running"


def test_health_endpoint(client):
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "healthy"


def test_database_health_endpoint(client):
    response = client.get("/health/database")
    assert response.status_code == 200
    assert response.json()["status"] == "connected"
    assert response.json()["database"] == "retailmart_db"


def test_categories_endpoint(client):
    response = client.get("/api/v1/categories")
    assert response.status_code == 200
    assert isinstance(response.json(), list)


def test_customers_pagination(client):
    response = client.get(
        "/api/v1/customers",
        params={"limit": 5, "offset": 0}
    )

    assert response.status_code == 200

    result = response.json()
    assert result["total_records"] == 50000
    assert result["limit"] == 5
    assert result["offset"] == 0
    assert len(result["data"]) == 5


def test_products_pagination(client):
    response = client.get(
        "/api/v1/products",
        params={"limit": 5, "offset": 0}
    )

    assert response.status_code == 200

    result = response.json()
    assert result["total_records"] == 5000
    assert result["limit"] == 5
    assert result["offset"] == 0
    assert len(result["data"]) == 5


def test_orders_pagination(client):
    response = client.get(
        "/api/v1/orders",
        params={"limit": 5, "offset": 0}
    )

    assert response.status_code == 200

    result = response.json()
    assert result["total_records"] == 250000
    assert result["limit"] == 5
    assert result["offset"] == 0
    assert len(result["data"]) == 5


def test_summary_endpoint(client):
    response = client.get("/api/v1/summary")
    assert response.status_code == 200

    result = response.json()
    assert result["total_customers"] == 50000
    assert result["total_products"] == 5000
    assert result["total_orders"] == 250000
    assert result["total_categories"] == 20
    assert result["total_stores"] == 50
    assert result["total_suppliers"] == 500
    assert result["total_order_lines"] == 1000000
    assert float(result["total_revenue"]) > 0


def test_customers_invalid_limit(client):
    response = client.get(
        "/api/v1/customers",
        params={"limit": 0}
    )
    assert response.status_code == 422


def test_customers_limit_exceeds_maximum(client):
    response = client.get(
        "/api/v1/customers",
        params={"limit": 101}
    )
    assert response.status_code == 422


def test_retail_endpoint_rejects_unauthenticated_request():
    with TestClient(app) as unauthenticated_client:
        response = unauthenticated_client.get("/api/v1/customers")

    assert response.status_code == 401
