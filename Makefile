# Convenience commands for the EduInfoFinder DevOps learning project.
# A Makefile is the classic "single entry point" for project automation —
# `make <target>` is easier to remember than long docker/npm commands.
# Run `make help` to list everything.

.PHONY: help up down build rebuild logs ps health seed lint audit backup restore clean

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}'

up: ## Start the full stack (detached)
	docker compose up -d

down: ## Stop the stack (keeps the mongo_data volume)
	docker compose down

build: ## Build all images
	docker compose build

rebuild: ## Rebuild images from scratch and restart
	docker compose build --no-cache
	docker compose up -d

logs: ## Tail logs from all services
	docker compose logs -f

ps: ## Show service status + health
	docker compose ps

health: ## Hit the API health endpoint through nginx
	curl -fsS http://localhost:8080/health && echo

seed: ## Load the open-data map features into MongoDB (one-time)
	curl -fsS "http://localhost:8080/api/test/v1" || true
	@echo "Seeding triggered — watch progress with: make logs"

lint: ## Lint the React client
	cd Client && npm run lint

audit: ## Audit npm dependencies for known vulnerabilities (SCA)
	cd Server && npm audit --omit=dev || true
	cd Client && npm audit || true

backup: ## Dump MongoDB to ./backups/<timestamp> (see scripts/backup-mongo.sh)
	./scripts/backup-mongo.sh

restore: ## Restore MongoDB from a backup dir: make restore DIR=backups/<timestamp>
	./scripts/restore-mongo.sh $(DIR)

clean: ## Stop everything and DELETE the database volume (destructive!)
	docker compose down -v
