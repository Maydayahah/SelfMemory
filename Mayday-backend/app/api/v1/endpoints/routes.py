from fastapi import APIRouter, HTTPException

from app.models.route import GenerateRouteRequest, GeneratedRoute
from app.services.claude_service import generate_route

router = APIRouter(prefix="/routes", tags=["routes"])


@router.post("/generate", response_model=GeneratedRoute)
async def generate_route_plan(body: GenerateRouteRequest):
    posts_with_location = [p for p in body.posts if p.latitude and p.longitude]
    if not posts_with_location:
        raise HTTPException(
            status_code=422,
            detail="没有带位置信息的收藏帖子，请先导入含地点的帖子",
        )

    req = body.model_copy(update={"posts": posts_with_location})
    try:
        return await generate_route(req)
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"路线规划失败: {e}")
