# STB ReclamApp

Mobile banking complaint management system for **Société Tunisienne de Banque (STB)**.

## Architecture

| Service | Stack | Path |
|---|---|---|
| Mobile app | Flutter 3.x (BLoC) | `mobile-frontend/` |
| Backend API | NestJS + Mongoose | `backend/` |
| AI microservice | Python FastAPI (TF-IDF + LogisticRegression) | `backend/ai-service/` |
| Infra | MongoDB · Redis · MinIO | `docker-compose.yml` |

## Quick start

```bash
# 1. Infra
docker compose up -d

# 2. Backend
cd backend && cp .env.example .env && npm install && npm run start:dev

# 3. AI service
cd backend/ai-service && python -m venv .venv && . .venv/Scripts/activate
pip install -r requirements.txt && uvicorn main:app --reload --port 5000

# 4. Mobile
cd mobile-frontend && flutter pub get && flutter run
```

## API response format

```jsonc
// success
{ "success": true, "data": {}, "message": "..." }
// error
{ "success": false, "error": "CODE", "message": "..." }
// paginated
{ "success": true, "data": [], "meta": { "total": 0, "page": 1, "limit": 20, "totalPages": 0 } }
```

All UI text and error messages are in **French**. Amounts in **DT** (Tunisian Dinar). Dates in **ISO 8601**.

## Status

Scaffold — runnable skeletons across all three services. Module business logic is stubbed (`// TODO`) and ready to fill in following the implementation order in the project spec.
