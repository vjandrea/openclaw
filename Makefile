.PHONY: build buildx buildx-init restart shell shell-cli

CACHE_FROM := $(shell if [ -f .buildx-cache/index.json ]; then echo "--cache-from=type=local,src=.buildx-cache"; fi)
ENV_FILE ?= /home/ubuntu/.openclaw/.env
COMPOSE_FILES := -f docker-compose.yml

ifneq ($(wildcard docker-compose.extra.yml),)
COMPOSE_FILES += -f docker-compose.extra.yml
endif

ifneq ($(wildcard docker-compose.local.yml),)
COMPOSE_FILES += -f docker-compose.local.yml
endif

COMPOSE := docker compose $(COMPOSE_FILES) --env-file $(ENV_FILE)

build: buildx

buildx-init:
	docker buildx create --use --name openclaw-builder || docker buildx use openclaw-builder

buildx: buildx-init
	docker buildx build \
		--tag openclaw:local-gemini \
		--load \
		$(CACHE_FROM) \
		--cache-to=type=local,dest=.buildx-cache-new,mode=max \
		.
	rm -rf .buildx-cache
	mv .buildx-cache-new .buildx-cache

restart:
	$(COMPOSE) down
	$(COMPOSE) up -d --build

shell:
	$(COMPOSE) exec openclaw-gateway sh

shell-cli:
	$(COMPOSE) exec openclaw-cli sh
