import re
import httpx
from bs4 import BeautifulSoup


_PLATFORM_PATTERNS = {
    "xhs": r"xiaohongshu\.com|xhslink\.com|xhs\.cn",
    "douyin": r"douyin\.com|iesdouyin\.com",
    "weibo": r"weibo\.com|weibo\.cn",
    "wechat": r"mp\.weixin\.qq\.com",
}

_HEADERS = {
    "User-Agent": (
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
        "AppleWebKit/537.36 (KHTML, like Gecko) "
        "Chrome/124.0.0.0 Safari/537.36"
    ),
    "Accept-Language": "zh-CN,zh;q=0.9",
}


def detect_platform(url: str) -> str:
    for platform, pattern in _PLATFORM_PATTERNS.items():
        if re.search(pattern, url, re.IGNORECASE):
            return platform
    return "manual"


async def fetch_page_content(url: str) -> dict:
    """
    Fetch a URL and return cleaned text + images for Claude to parse.
    Falls back gracefully if the page is JS-rendered (returns minimal content).
    """
    async with httpx.AsyncClient(
        headers=_HEADERS,
        follow_redirects=True,
        timeout=15,
    ) as client:
        resp = await client.get(url)
        resp.raise_for_status()

    soup = BeautifulSoup(resp.text, "html.parser")

    # Remove noise
    for tag in soup(["script", "style", "nav", "footer", "iframe"]):
        tag.decompose()

    title = soup.title.string.strip() if soup.title else ""

    # og/meta tags often have richer data on social platforms
    og = {}
    for meta in soup.find_all("meta"):
        prop = meta.get("property") or meta.get("name") or ""
        content = meta.get("content") or ""
        if prop.startswith("og:") or prop in ("description", "keywords"):
            og[prop] = content

    # Collect image URLs from og:image and <img> tags
    images: list[str] = []
    if og.get("og:image"):
        images.append(og["og:image"])
    for img in soup.find_all("img", src=True):
        src = img["src"]
        if src.startswith("http") and src not in images:
            images.append(src)

    # Main body text (first 3000 chars is plenty for Claude)
    body_text = " ".join(soup.get_text(" ", strip=True).split())[:3000]

    return {
        "url": url,
        "platform": detect_platform(url),
        "title": title,
        "og": og,
        "images": images[:10],
        "body_text": body_text,
    }
