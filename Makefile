# =============================================================================
# base-django-container
# =============================================================================

SHELL := /bin/bash
.DEFAULT_GOAL := help

SERVICE     ?= django-backend
PORT        ?= 8000
DOCS_PORT   ?= 8080
COMPOSE     ?= $(shell if docker compose version >/dev/null 2>&1; then echo "docker compose"; elif command -v docker-compose >/dev/null 2>&1; then echo "docker-compose"; else echo "docker compose"; fi)
EXEC        := $(COMPOSE) exec -T $(SERVICE)
RUN         := $(COMPOSE) run --rm --no-deps $(SERVICE)

# Colors (disabled when stdout is not a TTY or NO_COLOR is set)
ifneq ($(NO_COLOR),)
  BOLD :=
  DIM :=
  CYAN :=
  GREEN :=
  YELLOW :=
  BLUE :=
  MAGENTA :=
  RESET :=
else ifeq ($(shell test -t 1 && echo yes),yes)
  BOLD := \033[1m
  DIM := \033[2m
  CYAN := \033[36m
  GREEN := \033[32m
  YELLOW := \033[33m
  BLUE := \033[34m
  MAGENTA := \033[35m
  RESET := \033[0m
else
  BOLD :=
  DIM :=
  CYAN :=
  GREEN :=
  YELLOW :=
  BLUE :=
  MAGENTA :=
  RESET :=
endif

##@ Help

.PHONY: help
help: ## Show this help
	@printf "\n"
	@printf "  $(BOLD)$(CYAN)╭──────────────────────────────────────────────────────────╮$(RESET)\n"
	@printf "  $(BOLD)$(CYAN)│$(RESET)  $(BOLD)base-django-container$(RESET)                                   $(BOLD)$(CYAN)│$(RESET)\n"
	@printf "  $(BOLD)$(CYAN)│$(RESET)  $(DIM)Django  ·  REST Framework  ·  Docker$(RESET)                    $(BOLD)$(CYAN)│$(RESET)\n"
	@printf "  $(BOLD)$(CYAN)╰──────────────────────────────────────────────────────────╯$(RESET)\n"
	@printf "\n"
	@printf "  $(BOLD)Usage$(RESET)\n"
	@printf "    $(CYAN)make$(RESET) $(YELLOW)<target>$(RESET) $(DIM)[PORT=8000] [ARGS=\"...\"]$(RESET)\n"
	@awk 'BEGIN {FS = ":.*## "; section=""} \
	  /^##@/ { \
	    section=substr($$0, 5); \
	    printf "\n  $(BOLD)%s$(RESET)\n", section; \
	    next \
	  } \
	  /^[a-zA-Z0-9_.-]+:.*?## / { \
	    printf "    $(CYAN)%-18s$(RESET) %s\n", $$1, $$2 \
	  }' $(MAKEFILE_LIST)
	@printf "\n"
	@printf "  $(DIM)App:$(RESET)  http://localhost:$(PORT)     $(DIM)Docs:$(RESET)  http://localhost:$(DOCS_PORT)\n"
	@printf "  $(DIM)Tip:$(RESET)  $(CYAN)make manage ARGS=\"showmigrations\"$(RESET)\n"
	@printf "\n"

##@ Docker

.PHONY: build
build: ## Build the Docker image
	$(COMPOSE) build

.PHONY: rebuild
rebuild: ## Rebuild the image without cache
	$(COMPOSE) build --no-cache

.PHONY: up
up: ## Start the Django server in the background
	$(COMPOSE) up -d
	@printf "\n  $(GREEN)✓$(RESET) Django is starting at $(CYAN)http://localhost:$(PORT)$(RESET)\n\n"

.PHONY: down
down: ## Stop and remove containers
	$(COMPOSE) down

.PHONY: restart
restart: ## Restart the Django service
	$(COMPOSE) restart $(SERVICE)

.PHONY: logs
logs: ## Follow container logs
	$(COMPOSE) logs -f $(SERVICE)

.PHONY: ps
ps: ## Show container status
	$(COMPOSE) ps

.PHONY: sh
sh: ## Open a shell inside the running container
	$(COMPOSE) exec $(SERVICE) bash

.PHONY: prod
prod: ## Start with Gunicorn (production-style)
	$(COMPOSE) -f docker-compose.yml -f docker-compose.prod.yml up -d --build
	@printf "\n  $(GREEN)✓$(RESET) Gunicorn is starting at $(CYAN)http://localhost:$(PORT)$(RESET)\n\n"

##@ Django

.PHONY: migrate
migrate: ## Apply database migrations
	$(EXEC) python manage.py migrate

.PHONY: makemigrations
makemigrations: ## Create new migrations (ARGS=app label optional)
	$(EXEC) python manage.py makemigrations $(ARGS)

.PHONY: createsuperuser
createsuperuser: ## Create a Django admin user
	$(COMPOSE) exec $(SERVICE) python manage.py createsuperuser

.PHONY: shell
shell: ## Open the Django shell
	$(COMPOSE) exec $(SERVICE) python manage.py shell

.PHONY: manage
manage: ## Run a management command (ARGS="...")
	$(EXEC) python manage.py $(ARGS)

.PHONY: collectstatic
collectstatic: ## Collect static files
	$(EXEC) python manage.py collectstatic --noinput

.PHONY: check
check: ## Run Django system checks
	$(EXEC) python manage.py check

.PHONY: test
test: ## Run the Django test suite
	$(EXEC) python manage.py test

##@ Docs & quality

.PHONY: docs
docs: ## Serve the GitHub Pages site locally
	@printf "\n  $(GREEN)✓$(RESET) Docs at $(CYAN)http://localhost:$(DOCS_PORT)$(RESET)  $(DIM)(Ctrl+C to stop)$(RESET)\n\n"
	@python3 -m http.server $(DOCS_PORT) --directory docs

.PHONY: health
health: ## Hit the local health endpoint
	@curl -fsS http://127.0.0.1:$(PORT)/health/ && printf "\n"

.PHONY: env
env: ## Create .env from .env.example if missing
	@if [ -f .env ]; then \
	  printf "  $(YELLOW)!$(RESET) .env already exists\n"; \
	else \
	  cp .env.example .env; \
	  printf "  $(GREEN)✓$(RESET) Created .env from .env.example\n"; \
	fi

##@ Cleanup

.PHONY: clean
clean: ## Stop containers and remove local volumes
	$(COMPOSE) down --volumes --remove-orphans

.PHONY: prune
prune: ## Remove dangling Docker images and build cache
	docker image prune -f
	docker builder prune -f
