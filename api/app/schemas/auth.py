
from pydantic import BaseModel, Field


class TokenRequest(BaseModel):
    client_id: str = Field(min_length=1, max_length=150)
    client_secret: str = Field(min_length=1, max_length=500)


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    expires_in: int


class AuthenticatedClient(BaseModel):
    client_id: str
    token_type: str = "bearer"
