# GideriVar

Flutter + FastAPI + PostgreSQL + Redis + MinIO tabanlı, Firebase Auth ve AdMob entegre bir demo uygulama.

## Özellikler

- Firebase Auth (Google + Email/Password)
- Ürün listesi, detay, arama/filtreleme
- Ürün ekleme + görsel yükleme (MinIO presigned URL)
- Favoriler, profil yönetimi
- Admin rapor listesi
- Analytics event gönderimi
- Redis rate-limit + cache

## Kurulum (Backend Stack)

1) Örnek env dosyalarını oluştur:

```bash
cp .env.example .env
cp backend/.env.example backend/.env
```

2) Firebase Admin servis hesabı JSON dosyasını ekle:

- `backend/firebase-service-account.json` içine gerçek değerleri koy.

3) Docker Compose ile ayağa kaldır:

```bash
docker compose up --build
```

Servisler:
- API: `http://localhost:8000`
- MinIO: `http://localhost:9000`
- MinIO Console: `http://localhost:9001`

## Kurulum (Flutter)

1) Firebase client config dosyalarını ekle:

- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`

2) `lib/firebase_options.dart` içindeki placeholder değerleri Firebase projenize göre doldur.

3) Bağımlılıkları kur:

```bash
flutter pub get
```

4) API base URL’i (opsiyonel):

```bash
flutter run --dart-define=API_BASE_URL=http://localhost:8000
```

## Notlar

- AdMob test ID’leri `EnvironmentConfig` içinde tanımlı.
- MinIO bucket adı `product-images` olarak oluşturulur ve public read açıktır.
- Admin erişimi için `backend/.env` içindeki `ADMIN_EMAILS` alanına e-posta ekleyin.

## API Uçları (Özet)

- `POST /auth/login`
- `GET /users/me`
- `PATCH /users/me`
- `GET /products`
- `GET /products/{id}`
- `POST /products`
- `PATCH /products/{id}`
- `DELETE /products/{id}`
- `POST /products/{id}/images`
- `GET /favorites`
- `POST /favorites/{product_id}`
- `DELETE /favorites/{product_id}`
- `POST /reports`
- `POST /analytics/event`

## Yapı

Flutter tarafı `lib/` altında:

- `screens/`
- `services/`
- `models/`
- `widgets/`

Backend `backend/` altında FastAPI olarak konumlandırılmıştır.
