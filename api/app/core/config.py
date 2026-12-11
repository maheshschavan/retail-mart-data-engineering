
from pathlib import Path
from typing import Literal

from pydantic import Field, model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict
from sqlalchemy import URL


# Resolve api/.env independently of the terminal working directory
API_DIR = Path(__file__).resolve().parents[2]
ENV_FILE = API_DIR / ".env"


class Settings(BaseSettings):
    # Application configuration
    APP_NAME: str = "RetailMart Data Engineering API"
    APP_VERSION: str = "1.0.0"

    APP_ENV: Literal["development", "testing", "production"] = "development"
    DEBUG: bool = False

    # PostgreSQL configuration
    DB_HOST: str = "127.0.0.1"
    DB_PORT: int = Field(default=5432, ge=1, le=65535)
    DB_NAME: str = "retailmart_db"
    DB_USER: str
    DB_PASSWORD: str = Field(min_length=1)

    # Database connection pool
    DB_POOL_SIZE: int = Field(default=5, ge=1)
    DB_MAX_OVERFLOW: int = Field(default=10, ge=0)
    DB_POOL_TIMEOUT: int = Field(default=30, ge=1)

    # Database SSL configuration
    DB_SSLMODE: Literal[
        "disable",
        "allow",
        "prefer",
        "require",
        "verify-ca",
        "verify-full"
    ] = "prefer"

    # API authentication configuration
    API_CLIENT_ID: str
    API_CLIENT_SECRET: str = Field(min_length=32)

    # JWT configuration
    JWT_SECRET_KEY: str = Field(min_length=32)
    JWT_ALGORITHM: Literal["HS256"] = "HS256"

    JWT_ACCESS_TOKEN_EXPIRE_MINUTES: int = Field(
        default=30,
        ge=5,
        le=1440
    )

    # CORS configuration
    CORS_ALLOWED_ORIGINS: str = (
        "http://localhost:3000,http://127.0.0.1:3000"
    )

    # Environment file configuration
    model_config = SettingsConfigDict(
        env_file=ENV_FILE,
        env_file_encoding="utf-8",
        case_sensitive=True,
        extra="ignore"
    )

    # Validate production settings
    @model_validator(mode="after")
    def validate_environment(self):

        if self.APP_ENV == "production" and self.DEBUG:
            raise ValueError(
                "DEBUG must be False in production."
            )

        if self.APP_ENV == "production" and self.DB_SSLMODE == "disable":
            raise ValueError(
                "Database SSL cannot be disabled in production."
            )

        return self

    # Parse and validate CORS allowed origins
    @property
    def cors_allowed_origins(self) -> list[str]:
        origins = [
            origin.strip()
            for origin in self.CORS_ALLOWED_ORIGINS.split(",")
            if origin.strip()
        ]

        if "*" in origins:
            raise ValueError(
                "Wildcard CORS origins are not permitted."
            )

        return origins

    # Construct PostgreSQL connection URL safely
    @property
    def DATABASE_URL(self):
        return URL.create(
            drivername="postgresql+psycopg",
            username=self.DB_USER,
            password=self.DB_PASSWORD,
            host=self.DB_HOST,
            port=self.DB_PORT,
            database=self.DB_NAME,
            query={
                "sslmode": self.DB_SSLMODE
            }
        )


# Initialize application settings
settings = Settings()
