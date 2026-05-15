from pydantic import BaseModel, Field
from datetime import date


class PostSummary(BaseModel):
    uuid: str
    title: str
    location_name: str
    latitude: float
    longitude: float
    category: str
    tags: list[str] = Field(default_factory=list)
    ai_summary: str = ""


class GenerateRouteRequest(BaseModel):
    posts: list[PostSummary]
    planned_date: date | None = None
    duration_hours: int = 8
    preferences: str = ""


class RouteStop(BaseModel):
    post_uuid: str
    location_name: str
    latitude: float
    longitude: float
    order: int
    note: str = ""
    estimated_duration: str = ""


class GeneratedRoute(BaseModel):
    title: str
    description: str
    ai_suggestion: str
    stops: list[RouteStop]
