
import secrets
from datetime import datetime, timedelta, timezone

import jwt
from fastapi import HTTPException, status

from app.core.config import settings


JWT_ISSUER = "retailmart-api"


def authenticate_client(client_id: str, client_secret: str) -> bool:
    valid_client_id = secrets.compare_digest(
        client_id,
        settings.API_CLIENT_ID
    )

    valid_client_secret = secrets.compare_digest(
        client_secret,
        settings.API_CLIENT_SECRET
    )

    return valid_client_id and valid_client_secret


def create_access_token(client_id: str) -> tuple[str, int]:
    expires_in = settings.JWT_ACCESS_TOKEN_EXPIRE_MINUTES * 60

    now = datetime.now(timezone.utc)
    expires_at = now + timedelta(seconds=expires_in)

    payload = {
        "sub": client_id,
        "iss": JWT_ISSUER,
        "iat": now,
        "exp": expires_at
    }

    token = jwt.encode(
        payload,
        settings.JWT_SECRET_KEY,
        algorithm=settings.JWT_ALGORITHM
    )

    return token, expires_in


def verify_access_token(token: str) -> str:
    try:
        payload = jwt.decode(
            token,
            settings.JWT_SECRET_KEY,
            algorithms=[settings.JWT_ALGORITHM],
            issuer=JWT_ISSUER,
            options={"require": ["sub", "exp", "iat", "iss"]}
        )

        client_id = payload.get("sub")

        if not isinstance(client_id, str) or not client_id:
            raise ValueError("Invalid token subject")

        if not secrets.compare_digest(
            client_id,
            settings.API_CLIENT_ID
        ):
            raise ValueError("Unknown client")

        return client_id

    except (jwt.InvalidTokenError, ValueError):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired access token.",
            headers={"WWW-Authenticate": "Bearer"}
        )
