from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    anthropic_api_key: str
    amap_api_key: str = ""
    allowed_origins: list[str] = ["http://localhost:3000"]

    claude_model: str = "claude-sonnet-4-6"


settings = Settings()
