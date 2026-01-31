from __future__ import annotations

from starlette.requests import Request
from starlette.responses import Response
from starlette.status import HTTP_429_TOO_MANY_REQUESTS
import redis

from app.core.config import settings


class RateLimitMiddleware:
    def __init__(self, app):
        self.app = app
        self.redis = redis.from_url(settings.redis_url, decode_responses=True)

    async def __call__(self, scope, receive, send):
        if scope["type"] != "http":
            await self.app(scope, receive, send)
            return

        request = Request(scope, receive=receive)
        path = scope.get("path", "")
        method = scope.get("method", "GET")
        limiter = self._resolve_limit(path, method)
        if limiter is None:
            await self.app(scope, receive, send)
            return

        key = f"rate:{request.client.host}:{path}:{method}"
        count = self.redis.incr(key)
        if count == 1:
            self.redis.expire(key, settings.rate_limit_window_seconds)
        if count > limiter:
            response = Response("Rate limit exceeded", status_code=HTTP_429_TOO_MANY_REQUESTS)
            await response(scope, receive, send)
            return

        await self.app(scope, receive, send)

    def _resolve_limit(self, path: str, method: str):
        if path.startswith("/auth/login"):
            return settings.rate_limit_auth_limit
        if path.startswith("/products") and method == "POST":
            return settings.rate_limit_product_limit
        return None
