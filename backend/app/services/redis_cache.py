import json

import redis

from app.core.config import settings


class RedisCache:
    def __init__(self) -> None:
        self._client = redis.from_url(settings.redis_url, decode_responses=True)

    def get(self, key: str):
        raw = self._client.get(key)
        if not raw:
            return None
        return json.loads(raw)

    def set(self, key: str, value: dict | list, ttl_seconds: int):
        self._client.setex(key, ttl_seconds, json.dumps(value, default=str))

    def delete(self, key: str):
        self._client.delete(key)


redis_cache = RedisCache()
