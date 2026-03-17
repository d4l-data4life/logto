# Common Variables
APP_VERSION ?= $(shell git describe --tags --match "v[0-9]*.[0-9]*.[0-9]*" --abbrev=0) # unavailable in Docker unless we copy `.git`
BINARY=logto

# Docker Variables
DOCKER_REGISTRY ?= crsensorhub.azurecr.io
DOCKER_IMAGE=$(DOCKER_REGISTRY)/$(BINARY)

## ----------------------------------------------------------------------
## Help: Makefile for app: logto
## ----------------------------------------------------------------------

.PHONY: help
help: ## Show this help (default)
	@grep -E '^([[[:alpha:]][[:graph:]]*[[:space:]]*)+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-22s\033[0m %s\n", $$1, $$2}'

.PHONY: version
version: ## Display current version
	@echo $(APP_VERSION)

## ----------------------------------------------------------------------
## Github Actions (github workflow relies on those)
## ----------------------------------------------------------------------

.PHONY: docker-build db
docker-build db: ## Build Docker image
	docker buildx build \
		--cache-to type=gha,mode=max \
		--cache-from type=gha \
		--build-arg GITHUB_USER_TOKEN \
		-t $(DOCKER_IMAGE):$(APP_VERSION) \
		-f Dockerfile \
		--target app \
		--load \
		.

.PHONY: docker-push
docker-push: ## Push Docker image to registry
	docker push $(DOCKER_IMAGE):$(APP_VERSION)
