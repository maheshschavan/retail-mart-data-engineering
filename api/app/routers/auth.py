
from fastapi import APIRouter, Depends, HTTPException, status

from app.dependencies.auth import get_current_client
from app.schemas.auth import (
    TokenRequest,
    TokenResponse,
    AuthenticatedClient
)
from app.services.auth import (
    authenticate_client,
    create_access_token
)


router = APIRouter(
    prefix="/api/v1/auth",
    tags=["Authentication"]
)


@router.post(
    "/token",
    response_model=TokenResponse,
    summary="Generate API access token"
)
def generate_token(request: TokenRequest):
    if not authenticate_client(
        request.client_id,
        request.client_secret
    ):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid client credentials.",
            headers={"WWW-Authenticate": "Bearer"}
        )

    token, expires_in = create_access_token(request.client_id)

    return {
        "access_token": token,
        "token_type": "bearer",
        "expires_in": expires_in
    }


@router.get(
    "/me",
    response_model=AuthenticatedClient,
    summary="Verify authenticated API client"
)
def get_authenticated_client(
    client_id: str = Depends(get_current_client)
):
    return {
        "client_id": client_id,
        "token_type": "bearer"
    }
