.PHONY: build buildx buildx-init restart shell

CACHE_FROM := $(shell if [ -f .buildx-cache/index.json ]; then echo "--cache-from=type=local,src=.buildx-cache"; fi)
ENV_FILE ?= /home/ubuntu/.openclaw/.env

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
	docker compose --env-file $(ENV_FILE) down
	docker compose --env-file $(ENV_FILE) up -d --build

shell:
	docker compose --env-file $(ENV_FILE) exec openclaw-gateway sh
	

shell-cli:
	docker compose --env-file $(ENV_FILE) exec openclaw-cli sh
