from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    app_name: str = "GideriVar API"
    environment: str = "dev"
    database_url: str = "postgresql+psycopg2://giderivar:giderivar@localhost:5432/giderivar"
    redis_url: str = "redis://localhost:6379/0"
    minio_endpoint: str = "localhost:9000"
    minio_access_key: str = "minioadmin"
    minio_secret_key: str = "minioadmin"
    minio_bucket: str = "product-images"
    minio_secure: bool = False
    firebase_credentials_json: str = "./firebase-service-account.json"
    admin_emails: str = ""
    rate_limit_window_seconds: int = 60
    rate_limit_auth_limit: int = 10
    rate_limit_product_limit: int = 20
    product_cache_ttl_seconds: int = 30

    class Config:
        env_file = ".env"
        case_sensitive = False


settings = Settings()
