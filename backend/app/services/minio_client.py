from dataclasses import dataclass

import boto3

from app.core.config import settings


@dataclass
class PresignedUpload:
    upload_url: str
    file_url: str
    object_name: str


class MinioClient:
    def __init__(self) -> None:
        session = boto3.session.Session()
        self._client = session.client(
            "s3",
            endpoint_url=f"{'https' if settings.minio_secure else 'http'}://{settings.minio_endpoint}",
            aws_access_key_id=settings.minio_access_key,
            aws_secret_access_key=settings.minio_secret_key,
            region_name="us-east-1",
        )

    def ensure_bucket(self) -> None:
        buckets = self._client.list_buckets()
        names = {bucket["Name"] for bucket in buckets.get("Buckets", [])}
        if settings.minio_bucket not in names:
            self._client.create_bucket(Bucket=settings.minio_bucket)

    def create_presigned_put(self, object_name: str) -> PresignedUpload:
        upload_url = self._client.generate_presigned_url(
            ClientMethod="put_object",
            Params={"Bucket": settings.minio_bucket, "Key": object_name},
            ExpiresIn=3600,
        )
        file_url = f"{'https' if settings.minio_secure else 'http'}://{settings.minio_endpoint}/{settings.minio_bucket}/{object_name}"
        return PresignedUpload(upload_url=upload_url, file_url=file_url, object_name=object_name)


minio_client = MinioClient()
