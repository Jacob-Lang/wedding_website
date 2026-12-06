# --- Variables ---
IMAGE_NAME = wedding-app
CONTAINER_NAME = wedding-prod

# --- Targets ---

.PHONY: setup local-run restart logs deploy build

setup:
	uv sync
	mkdir -p data
	@echo "Action Required: Copy .env.example to .env and .env.docker.example to .env.docker, generate secret key and choose passwords"

# Run the Flask dev server directly (no Docker)
local-run:
	uv run flask --app app run --debug

# Rebuild and restart the container in the background
restart:
	docker compose up -d --build

logs:
	docker compose logs -f

# Pull recent code changes and add
deploy:
	git pull origin main
	docker compose up -d --build
	docker image prune -f

build:
	docker compose up --build
