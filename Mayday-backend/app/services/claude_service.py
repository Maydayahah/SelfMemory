import base64
import json
import re

import anthropic

from app.core.config import settings
from app.models.post import ExtractedPost, PostLocation
from app.models.route import GenerateRouteRequest, GeneratedRoute, RouteStop

_client = anthropic.Anthropic(api_key=settings.anthropic_api_key)

_POST_EXTRACT_SYSTEM = """你是一个帖子内容解析助手。
用户会给你提供从种草平台（小红书、抖音、微博等）获取的网页内容。
请从中提取结构化信息，严格按照 JSON 格式返回，不要有任何其他文字。

返回格式：
{
  "title": "帖子标题（简洁，15字以内）",
  "description": "帖子正文摘要（100字以内）",
  "source_platform": "xhs|douyin|weibo|wechat|manual",
  "image_urls": ["图片url列表，最多5张"],
  "location": {
    "name": "地点名称",
    "address": "详细地址（如有）",
    "latitude": null,
    "longitude": null
  },
  "category": "food|travel|lifestyle",
  "tags": ["标签1", "标签2"],
  "ai_summary": "一句话总结，用于路线推荐时的参考"
}

如果某项信息缺失，用 null 或空值填充，不要编造。
location 如果完全找不到地点信息则为 null。"""

_ROUTE_SYSTEM = """你是一个专业的城市打卡路线规划师。
用户会给你提供他们收藏的地点列表。请根据这些地点规划一条合理的打卡路线。

规划原则：
1. 按地理位置聚类，减少不必要的来回
2. 餐厅/美食安排在饭点（早10点前、午11-14点、晚17-20点）
3. 景点/打卡点在白天
4. 整体游览时间控制在用户指定的时长内

严格按 JSON 格式返回，不要有其他文字：
{
  "title": "路线标题（10字以内）",
  "description": "路线简介（50字以内）",
  "ai_suggestion": "路线规划说明和贴士（200字以内）",
  "stops": [
    {
      "post_uuid": "对应帖子的uuid",
      "location_name": "地点名称",
      "latitude": 纬度,
      "longitude": 经度,
      "order": 顺序编号从1开始,
      "note": "打卡建议（30字以内）",
      "estimated_duration": "建议停留时间，如 1小时"
    }
  ]
}"""


def _parse_json_response(text: str) -> dict:
    """Extract JSON from Claude's response, handling markdown code blocks."""
    match = re.search(r"```(?:json)?\s*([\s\S]+?)\s*```", text)
    json_str = match.group(1) if match else text.strip()
    return json.loads(json_str)


async def extract_post_from_page(page_data: dict) -> ExtractedPost:
    prompt = f"""请解析以下网页内容：

平台：{page_data['platform']}
URL：{page_data['url']}
标题：{page_data['title']}
Meta信息：{json.dumps(page_data['og'], ensure_ascii=False)}
图片：{json.dumps(page_data['images'][:5])}
正文：{page_data['body_text']}"""

    message = _client.messages.create(
        model=settings.claude_model,
        max_tokens=1024,
        system=_POST_EXTRACT_SYSTEM,
        messages=[{"role": "user", "content": prompt}],
    )

    data = _parse_json_response(message.content[0].text)
    return _dict_to_extracted_post(data, page_data["url"], page_data["platform"])


async def extract_post_from_image(image_bytes: bytes, media_type: str) -> ExtractedPost:
    b64 = base64.standard_b64encode(image_bytes).decode()

    message = _client.messages.create(
        model=settings.claude_model,
        max_tokens=1024,
        system=_POST_EXTRACT_SYSTEM,
        messages=[
            {
                "role": "user",
                "content": [
                    {
                        "type": "image",
                        "source": {
                            "type": "base64",
                            "media_type": media_type,
                            "data": b64,
                        },
                    },
                    {
                        "type": "text",
                        "text": "请解析这张截图中的帖子内容，提取结构化信息。",
                    },
                ],
            }
        ],
    )

    data = _parse_json_response(message.content[0].text)
    return _dict_to_extracted_post(data, "", "manual")


async def generate_route(req: GenerateRouteRequest) -> GeneratedRoute:
    posts_text = json.dumps(
        [p.model_dump() for p in req.posts],
        ensure_ascii=False,
        indent=2,
    )
    prompt = f"""请为以下收藏地点规划打卡路线：

计划日期：{req.planned_date or '不限'}
可用时长：{req.duration_hours} 小时
偏好备注：{req.preferences or '无'}

地点列表：
{posts_text}"""

    message = _client.messages.create(
        model=settings.claude_model,
        max_tokens=2048,
        system=_ROUTE_SYSTEM,
        messages=[{"role": "user", "content": prompt}],
    )

    data = _parse_json_response(message.content[0].text)

    stops = [RouteStop(**s) for s in data.get("stops", [])]
    return GeneratedRoute(
        title=data.get("title", "我的打卡路线"),
        description=data.get("description", ""),
        ai_suggestion=data.get("ai_suggestion", ""),
        stops=stops,
    )


def _dict_to_extracted_post(data: dict, url: str, platform: str) -> ExtractedPost:
    loc_data = data.get("location")
    location = PostLocation(**loc_data) if loc_data else None
    return ExtractedPost(
        title=data.get("title", ""),
        description=data.get("description", ""),
        source_url=data.get("source_url", url),
        source_platform=data.get("source_platform", platform),
        image_urls=data.get("image_urls") or [],
        location=location,
        category=data.get("category", "lifestyle"),
        tags=data.get("tags") or [],
        ai_summary=data.get("ai_summary", ""),
    )
