from fastapi import APIRouter

from app.api.v1.endpoints import import_post, routes

api_router = APIRouter(prefix="/v1")
api_router.include_router(import_post.router)
api_router.include_router(routes.router)
