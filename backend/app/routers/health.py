import time
from fastapi import APIRouter, status
from pydantic import BaseModel
from typing import Optional

from app.config import settings
from app.database import db_manager

router = APIRouter(tags=["Health"])
APP_START_TIME = time.monotonic()


class DatabaseHealth(BaseModel):
    status: str
    database_name: str
    error: Optional[str] = None


class HealthResponse(BaseModel):
    status: str
    uptime: float
    service: str
    environment: str
    database: DatabaseHealth


@router.api_route(
    "/health",
    methods=["GET", "HEAD"],
    response_model=HealthResponse,
    status_code=status.HTTP_200_OK,
    summary="Health Check Endpoint",
    description="Check service health, process uptime, and MongoDB Atlas connection status.",
)
def get_health() -> HealthResponse:
    db_health = db_manager.check_health()
    uptime_seconds = round(time.monotonic() - APP_START_TIME, 2)
    return HealthResponse(
        status="ok",
        uptime=uptime_seconds,
        service="Government Scheme Recommendation System API",
        environment=settings.ENVIRONMENT,
        database=DatabaseHealth(**db_health),
    )
