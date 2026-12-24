SHELL := /bin/bash
COMPOSE_FILE := compose/compose.yml
CLUSTER_NAME := vela-bank
ARGOCD_SCRIPT := scripts/argocd-bootstrap.sh

.DEFAULT_GOAL := help

.PHONY: help require-compose require-env dev-up dev-down dev-reset kind-up argocd-bootstrap

help: ## Muestra los comandos disponibles
	@grep -E '^[a-zA-Z0-9_-]+:.*?## ' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  %-18s %s\n", $$1, $$2}'

require-compose:
	@test -f $(COMPOSE_FILE) \
		|| { echo "Falta $(COMPOSE_FILE) (llega en el slice A2)." >&2; exit 1; }

require-env:
	@test -f .env || { echo "Falta .env: copiá .env.example a .env y completá valores locales." >&2; exit 1; }

dev-up: require-compose require-env ## Levanta PostgreSQL, Redis y Keycloak
	docker compose --env-file .env -f $(COMPOSE_FILE) up -d --wait

dev-down: require-compose require-env ## Baja las dependencias locales
	docker compose --env-file .env -f $(COMPOSE_FILE) down

dev-reset: require-compose require-env ## Borra volúmenes y recrea las dependencias
	docker compose --env-file .env -f $(COMPOSE_FILE) down -v
	docker compose --env-file .env -f $(COMPOSE_FILE) up -d --wait

kind-up: ## Crea el clúster kind local si no existe
	@command -v kind >/dev/null || { echo "Falta kind en el PATH." >&2; exit 1; }
	@kind get clusters 2>/dev/null | grep -qx $(CLUSTER_NAME) \
		&& echo "El clúster $(CLUSTER_NAME) ya existe." \
		|| kind create cluster --name $(CLUSTER_NAME)

argocd-bootstrap: ## Instala Argo CD en el clúster kind
	@test -f $(ARGOCD_SCRIPT) \
		|| { echo "Falta $(ARGOCD_SCRIPT) (llega en el slice A3)." >&2; exit 1; }
	@bash $(ARGOCD_SCRIPT)
