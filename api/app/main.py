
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


# Configure application logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)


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


# 1. Handle HTTP exceptions
@app.exception_handler(StarletteHTTPException)
async def http_exception_handler(
    request: Request,
    exc: StarletteHTTPException
):
    message = (
        exc.detail
        if isinstance(exc.detail, str)
        else "The request could not be completed."
    )

    details = (
        exc.detail
        if isinstance(exc.detail, (dict, list))
        else None
    )

    return JSONResponse(
        status_code=exc.status_code,
        content={
            "status": "error",
            "error": {
                "code": "http_error",
                "message": message,
                "details": details
            }
        },
        headers=exc.headers
    )


# 2. Handle request validation errors
@app.exception_handler(RequestValidationError)
async def validation_exception_handler(
    request: Request,
    exc: RequestValidationError
):
    validation_details = []

    for error in exc.errors():
        validation_details.append({
            "field": ".".join(str(item) for item in error["loc"]),
            "message": error["msg"],
            "type": error["type"]
        })

    return JSONResponse(
        status_code=422,
        content={
            "status": "error",
            "error": {
                "code": "validation_error",
                "message": "Request validation failed.",
                "details": validation_details
            }
        }
    )


# 3. Handle unexpected server errors
@app.exception_handler(Exception)
async def general_exception_handler(
    request: Request,
    exc: Exception
):
    logger.exception(
        "Unhandled application exception on %s %s",
        request.method,
        request.url.path
    )

    return JSONResponse(
        status_code=500,
        content={
            "status": "error",
            "error": {
                "code": "internal_server_error",
                "message": "An unexpected server error occurred.",
                "details": None
            }
        }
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
