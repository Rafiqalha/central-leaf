from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    # Override with `DATABASE_URL` env var.
    # Default uses the Docker-mapped port (`5432`) when running backend on host.
    database_url: str = "postgresql+asyncpg://admin:admin@localhost:5432/central_melon"

    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8")


settings = Settings()

