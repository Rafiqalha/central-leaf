# Backend API (FastAPI) - Scaffolding

## Prerequisites
- Python 3.11+
- PostgreSQL via Docker Compose (`db` service)

## Configure environment
Create `.env` in the repository root (or export `DATABASE_URL`).

Example (Docker-friendly) is in `/.env.example`.

## Install
```bash
cd apps/backend_api
python -m pip install -r requirements.txt
```

## Run (dev)
From repository root:
```bash
make run-backend
```

Health check:
- `GET http://localhost:8000/health`

