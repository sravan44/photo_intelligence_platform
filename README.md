# Photo Intelligence Platform

Production-oriented Rails 8 service for importing photos from cloud providers (Google Drive, OneDrive), deduplicating content, generating ML embeddings (FastAPI + pgvector), similarity search, and cross-provider sync — with **Sidekiq**, **Redis** (workflow state, locks, caches), and **structured logging**.

## Requirements

- Ruby 3.2+, PostgreSQL **with [pgvector](https://github.com/pgvector/pgvector)** (use `pgvector/pgvector:pg16` via Docker if your local Postgres lacks the extension)
- Redis
- Optional: Docker / Kubernetes (examples included)

## Quick start (Docker Compose)

```bash
cd photo_intelligence_platform
docker compose up --build
```

- API: `http://localhost:3000`
- ML stub: `http://localhost:8000/embed`
- Sidekiq Web: `http://localhost:3000/sidekiq` (default user `admin` / password `changeme`, override with `SIDEKIQ_WEB_USER` / `SIDEKIQ_WEB_PASSWORD`)
- Home page: `http://localhost:3000/`
- Google Import UI (React): `http://localhost:3000/ui/imports/google`
- Photos UI (React): `http://localhost:3000/ui/photos`

Then:

```bash
docker compose exec web bin/rails db:prepare
docker compose exec web bin/rails db:seed
```

## Docker commands (day-to-day)

```bash
# start all services in background
docker compose up --build -d

# or run only app + js + infra in foreground
docker compose up web js db redis ml

# tail web logs
docker compose logs -f web

# tail JS build/watch logs
docker compose logs -f js

# open Rails console
docker compose exec web bin/rails console

# run DB prepare / seed
docker compose exec web bin/rails db:prepare
docker compose exec web bin/rails db:seed

# run a one-off JS build in container
docker compose exec web yarn build

# run test suite (if added)
docker compose exec web bin/rails test

# stop and remove containers
docker compose down
```

## Single command options (Rake)

You can start the project with one command in two ways:

```bash
# 1) Direct local run (uses bin/dev)
bundle exec rake app:start

# 2) Docker run (build + start all compose services)
bundle exec rake app:start_docker
```

## Environment variables

| Variable | Purpose |
|----------|---------|
| `DATABASE_URL` | Postgres connection (with pgvector) |
| `REDIS_URL` | Redis for Sidekiq, Rack::Attack (prod), locks, workflow hashes, embedding/search cache |
| `ML_SERVICE_URL` | FastAPI base URL (default `http://localhost:8000`) |
| `API_BEARER_TOKEN` | Bearer token for API routes (default `development-token`) |
| `GOOGLE_CLIENT_ID` / `GOOGLE_CLIENT_SECRET` / `GOOGLE_REDIRECT_URI` | Google OAuth |
| `MICROSOFT_CLIENT_ID` / `MICROSOFT_CLIENT_SECRET` / `MICROSOFT_REDIRECT_URI` | Microsoft OAuth |
| `ACTIVE_RECORD_ENCRYPTION_*` | Rails encryption keys for OAuth tokens (32-char strings) |
| `SIMILARITY_MAX_DISTANCE` | Cosine neighbor distance threshold for dedup level 3 (default `0.25`) |
| `CORS_ORIGINS` | Comma-separated allowed origins (default `*`) |

## API (thin controllers)

All JSON APIs expect header `Authorization: Bearer <API_BEARER_TOKEN>` unless you change the controller hooks.

| Method | Path | Description |
|--------|------|-------------|
| `POST` | `/imports/google` | Body: `{ "user_id": 1, "external_ids": ["driveFileId1", "..."] }` — enqueues `ImportWorker` |
| `POST` | `/sync/to_onedrive` | Body: `{ "photo_id", "source_account_id", "target_account_id" }` |
| `GET` | `/photos` | Paginated list (`page`, `per`) |
| `GET` | `/photos/similar?photo_id=&limit=` | Cosine similarity + metadata boost |
| `GET` | `/auth/google?user_id=` | Starts Google OAuth (redirect) |
| `GET` | `/auth/google/callback` | Google OAuth callback |
| `GET` | `/auth/onedrive?user_id=` | Microsoft OAuth |
| `GET` | `/auth/onedrive/callback` | Microsoft OAuth callback |
| `GET` | `/ui/imports/google` | React page to submit Google Drive import jobs |
| `GET` | `/ui/photos` | React page to list imported photos |

Optional: `X-User-Id` or `X-User-Email` to resolve the user for `/imports/google` instead of `user_id` in JSON.

## Architecture (high level)

- **Providers**: `Providers::BaseProvider` + `GoogleProvider` / `OnedriveProvider` via `ProviderFactory` (no provider `case` in controllers).
- **Import**: `Importers::GenericImporter` → hash + `Deduplication::PhotoMatcher` (external id → SHA256 → optional embedding similarity) → `Photo` / `PhotoStorage` → `MetadataWorker` (embedding).
- **Sync**: `Sync::GenericSync` + `SyncWorker` (locks + workflow + structured logs on failure).
- **Redis keys**: `photo:{id}:workflow`, `lock:photo:{id}`, `lock:import:...`, `embedding:sha256:*`, `search:similar:*`.
- **ML**: `Ml::EmbeddingService` posts multipart `/embed` to FastAPI; vectors stored in `embeddings.vector` (pgvector, 1536 dims).

## Processes

- **Web**: `bin/rails server`
- **Jobs**: `bundle exec sidekiq -C config/sidekiq.yml` (or `bin/jobs`)

## Local development without Docker

Install pgvector on Postgres, then:

```bash
bundle install
bin/rails db:prepare
bundle exec sidekiq -C config/sidekiq.yml
bin/rails server
```

Run the ML service: `cd ml_service && pip install -r requirements.txt && uvicorn main:app --reload --port 8000`

## Kubernetes

See `k8s/deployment.yaml` for a starting point (image name and secrets are placeholders).

## Notes

- OAuth tokens are stored in `provider_accounts` using **Active Record encryption** (`encrypts`).
- Rate limiting uses **Rack::Attack** (Redis in production, memory store in dev/test).
- Sidekiq retries use **exponential backoff** via `sidekiq_retry_in` on `ImportWorker`.
- The included `ml_service` returns deterministic pseudo-embeddings from file bytes — swap for a real vision encoder in production.
