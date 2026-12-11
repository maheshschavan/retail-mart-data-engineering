
import logging

from fastapi import FastAPI, HTTPException, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from sqlalchemy import text
from starlette.exceptions import HTTPException as StarletteHTTPException
from app.routers.auth import router as auth_router
from app.routers.retail import router as retail_router
from app.core.config import settings
from app.database.session import engine
from fastapi.middleware.cors import CORSMiddleware

# Configure application logging
log_level = logging.DEBUG if settings.DEBUG else logging.INFO

logging.basicConfig(
    level=log_level,
    format="%(asctime)s | %(levelname)s | %(name)s | %(message)s",
    datefmt="%Y-%m-%d %H:%M:%S",
)

logger = logging.getLogger(__name__)

# Avoid verbose SQL statement logging through the SQLAlchemy logger.
logging.getLogger("sqlalchemy.engine").setLevel(logging.WARNING)


app = FastAPI(
    title=settings.APP_NAME,
    version=settings.APP_VERSION,
    description=(
        "End-to-end RetailMart Data Engineering Platform API. "
        "Provides retail data, customer, product, order and summary endpoints."
    ),
    debug=settings.DEBUG,
    openapi_tags=[
        {
            "name": "Root",
            "description": "API welcome and application information."
        },
        {
            "name": "Health",
            "description": "Application and database health checks."
        },
        {
            "name": "Retail Data",
            "description": "Retail categories, customers, products, orders and analytics."
        }
    ]
)

# Configure CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_allowed_origins,
    allow_credentials=False,
    allow_methods=["GET", "POST", "OPTIONS"],
    allow_headers=["Authorization", "Content-Type"],
    max_age=600
)


# 1. Handle HTTP exceptions safely
@app.exception_handler(StarletteHTTPException)
async def http_exception_handler(
    request: Request,
    exc: StarletteHTTPException,
):
    safe_messages = {
        400: "The request could not be completed.",
        401: "Authentication is required or the credentials are invalid.",
        403: "You are not authorized to access this resource.",
        404: "The requested resource was not found.",
        405: "The requested method is not allowed.",
        422: "Request validation failed.",
        429: "Too many requests.",
        500: "An unexpected server error occurred.",
        503: "The requested service is currently unavailable.",
    }

    message = safe_messages.get(
        exc.status_code,
        "The request could not be completed.",
    )

    if exc.status_code >= 500:
        logger.error(
            "HTTP server error | method=%s | path=%s | status=%s",
            request.method,
            request.url.path,
            exc.status_code,
        )

    return JSONResponse(
        status_code=exc.status_code,
        content={
            "status": "error",
            "error": {
                "code": "http_error",
                "message": message,
                "details": None,
            },
        },
        headers=exc.headers,
    )

# 2. Handle request validation errors safely
@app.exception_handler(RequestValidationError)
async def validation_exception_handler(
    request: Request,
    exc: RequestValidationError,
):
    validation_details = [
        {
            "field": ".".join(str(item) for item in error["loc"]),
            "message": error["msg"],
            "type": error["type"],
        }
        for error in exc.errors()
    ]

    logger.warning(
        "Request validation failed | method=%s | path=%s | error_count=%s",
        request.method,
        request.url.path,
        len(validation_details),
    )

    return JSONResponse(
        status_code=422,
        content={
            "status": "error",
            "error": {
                "code": "validation_error",
                "message": "Request validation failed.",
                "details": validation_details,
            },
        },
    )

# 3. Handle unexpected server errors
@app.exception_handler(Exception)
async def general_exception_handler(
    request: Request,
    exc: Exception,
):
    logger.exception(
        "Unhandled application exception on %s %s",
        request.method,
        request.url.path,
    )

    return JSONResponse(
        status_code=500,
        content={
            "status": "error",
            "error": {
                "code": "internal_server_error",
                "message": "An unexpected server error occurred.",
                "details": None,
            },
        },
    )

# Register retail routes
app.include_router(retail_router)
app.include_router(auth_router)

@app.get(
    "/",
    tags=["Root"],
    summary="API welcome",
    description="Returns basic application information."
)
def root():
    return {
        "message": "Welcome to RetailMart Data Engineering API",
        "application": settings.APP_NAME,
        "version": settings.APP_VERSION,
        "status": "running"
    }


@app.get(
    "/health",
    tags=["Health"],
    summary="Application health check",
    description="Checks whether the API application is running."
)
def health_check():
    return {
        "status": "healthy",
        "application": settings.APP_NAME
    }


@app.get(
    "/health/database",
    tags=["Health"],
    summary="Database health check",
    description="Checks connectivity to the PostgreSQL database."
)
def database_health_check():
    try:
        with engine.connect() as connection:
            result = connection.execute(
                text("SELECT current_database(), CURRENT_TIMESTAMP")
            )
            row = result.fetchone()

        return {
            "status": "connected",
            "database": row[0],
            "database_time": row[1].isoformat()
        }

    except Exception as exc:
        logger.exception("Database health check failed")

        raise HTTPException(
            status_code=503,
            detail="Database is currently unavailable."
        ) from exc
