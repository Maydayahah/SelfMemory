from pydantic import BaseModel, Field
from typing import Literal


class PostLocation(BaseModel):
    name: str
    address: str = ""
    latitude: float | None = None
    longitude: float | None = None


class ExtractedPost(BaseModel):
    title: str
    description: str = ""
    source_url: str = ""
    source_platform: str = "manual"
    image_urls: list[str] = Field(default_factory=list)
    location: PostLocation | None = None
    category: Literal["food", "travel", "lifestyle"] = "lifestyle"
    tags: list[str] = Field(default_factory=list)
    ai_summary: str = ""
