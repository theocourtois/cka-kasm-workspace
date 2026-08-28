COMPOSE ?= docker compose
REPO ?= theocourtois/cka-kasm-workspace

.DEFAULT_GOAL := help

help: ## Show this help
	@grep -hE '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	 | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}'

build: ## Trigger the GitHub Actions image build (never builds locally)
	gh workflow run build-images.yml --repo $(REPO)

pull: ## Pull the published multi-architecture images from GHCR
	$(COMPOSE) pull

up: ## Start the desktop only
	$(COMPOSE) pull desktop
	$(COMPOSE) up -d desktop
	@echo "Desktop: https://localhost:$${KASM_PORT:-6901}  (user kasm_user)"

up-cluster: ## Start the desktop and the 3 node practice cluster
	$(COMPOSE) --profile cluster pull
	$(COMPOSE) --profile cluster up -d
	@echo "Desktop: https://localhost:$${KASM_PORT:-6901}  (user kasm_user)"
	@echo "Then run 'cka-kubeconfig' inside the desktop terminal."

logs: ## Follow the desktop logs
	$(COMPOSE) logs -f desktop

shell: ## Open a shell in the desktop container
	docker exec -it cka-desktop bash

nodes: ## Show the practice cluster nodes
	docker exec cka-controlplane k3s kubectl get nodes -o wide

down: ## Stop everything, keep the volumes
	$(COMPOSE) --profile cluster down

clean: ## Stop everything and delete the volumes (home directory included)
	$(COMPOSE) --profile cluster down -v

.PHONY: help build pull up up-cluster logs shell nodes down clean
