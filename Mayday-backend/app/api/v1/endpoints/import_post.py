from fastapi import APIRouter, HTTPException, UploadFile, File
from pydantic import BaseModel, HttpUrl

from app.models.post import ExtractedPost
from app.services.scraper import fetch_page_content
from app.services.claude_service import extract_post_from_page, extract_post_from_image

router = APIRouter(prefix="/import", tags=["import"])

_ALLOWED_MEDIA_TYPES = {"image/jpeg", "image/png", "image/webp", "image/gif"}


class ImportUrlRequest(BaseModel):
    url: str


@router.post("/url", response_model=ExtractedPost)
async def import_from_url(body: ImportUrlRequest):
    try:
        page_data = await fetch_page_content(body.url)
    except Exception as e:
        raise HTTPException(status_code=422, detail=f"无法获取页面内容: {e}")

    try:
        return await extract_post_from_page(page_data)
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"AI 解析失败: {e}")


@router.post("/image", response_model=ExtractedPost)
async def import_from_image(image: UploadFile = File(...)):
    media_type = image.content_type or "image/jpeg"
    if media_type not in _ALLOWED_MEDIA_TYPES:
        raise HTTPException(status_code=415, detail="不支持的图片格式")

    image_bytes = await image.read()
    if len(image_bytes) > 10 * 1024 * 1024:
        raise HTTPException(status_code=413, detail="图片不能超过 10MB")

    try:
        return await extract_post_from_image(image_bytes, media_type)
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"AI 解析失败: {e}")
