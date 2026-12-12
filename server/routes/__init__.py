from fastapi import APIRouter

from .health import health_router
from .overview import overview_router

api_router = APIRouter(prefix="/api")

api_router.include_router(health_router, tags=["Health"])
api_router.include_router(overview_router, tags=["Overview"])