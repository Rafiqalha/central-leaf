DC ?= docker compose

.PHONY: up down run-backend

up:
	$(DC) up -d

down:
	$(DC) down

run-backend:
	cd apps/backend_api && uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
