
from fastapi import FastAPI
from sqlalchemy import text
from app.routers.retail import router as retail_router
from app.core.config import settings
from app.database.session import engine


app = FastAPI(
    title=settings.APP_NAME,
    version=settings.APP_VERSION,
    description="End-to-end RetailMart Data Engineering Platform API",
    debug=settings.DEBUG
)

app.include_router(retail_router)

@app.get("/", tags=["Root"])
def root():
    return {
        "message": "Welcome to RetailMart Data Engineering API",
        "application": settings.APP_NAME,
        "version": settings.APP_VERSION,
        "status": "running"
    }


@app.get("/health", tags=["Health"])
def health_check():
    return {
        "status": "healthy",
        "application": settings.APP_NAME
    }


@app.get("/health/database", tags=["Health"])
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

    except Exception:
        return {
            "status": "disconnected",
            "database": settings.DB_NAME
        }
