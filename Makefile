.PHONY: help
help:
	@echo -------------------------------
	@echo - Makefile Target Information -
	@echo -------------------------------
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[33m%-42s\033[0m %s\n", $$1, $$2}'

.PHONY: build
build:
	docker-compose build

.PHONY: up
up:
	docker-compose up -d

.PHONY: down
down:
	docker-compose down