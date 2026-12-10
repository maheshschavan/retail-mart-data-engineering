
import pytest
from fastapi.testclient import TestClient

from app.main import app
from app.core.config import settings
from app.services.auth import create_access_token


@pytest.fixture(scope="module")
def client():
    token, _ = create_access_token(settings.API_CLIENT_ID)

    with TestClient(app) as test_client:
        test_client.headers.update({
            "Authorization": f"Bearer {token}"
        })
        yield test_client
