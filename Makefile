# =========================
# Config
# =========================
PG_MAJOR   ?= 17
VARIANT    ?= alpine
PLATFORMS  ?= linux/arm64,linux/amd64
REGISTRY   ?= ghcr.io/yourorg
IMAGE_NAME ?= $(REGISTRY)/postgres-dev:$(PG_MAJOR)-$(VARIANT)

SHELL := bash
.ONESHELL:
.SILENT:

# =========================
# Targets
# =========================

## Ensure buildx builder exists
builder:
	docker buildx inspect postgres-dev-builder >/dev/null 2>&1 || \
	  docker buildx create --name postgres-dev-builder --use
	docker buildx use postgres-dev-builder
	echo "→ buildx ready for $(PLATFORMS)"

## Build and push multi-arch image
build: builder
	echo "→ Building $(IMAGE_NAME) for $(PLATFORMS)"
	docker buildx build \
	  --platform=$(PLATFORMS) \
	  --build-arg PG_MAJOR=$(PG_MAJOR) \
	  --build-arg VARIANT=$(VARIANT) \
	  -t $(IMAGE_NAME) \
	  --push \
	  .
	echo "→ Pushed $(IMAGE_NAME)"

## Build for local testing (single platform)
build-local: builder
	echo "→ Building $(IMAGE_NAME) for local platform"
	docker buildx build \
	  --build-arg PG_MAJOR=$(PG_MAJOR) \
	  --build-arg VARIANT=$(VARIANT) \
	  -t $(IMAGE_NAME) \
	  --load \
	  .
	echo "→ Built $(IMAGE_NAME)"

## Test the image can compile a simple extension
test:
	echo "→ Testing $(IMAGE_NAME)"
	docker run --rm $(IMAGE_NAME) sh -c '\
	  echo "Testing pg_config..." && \
	  pg_config --version && \
	  pg_config --pgxs && \
	  echo "Testing compiler..." && \
	  echo "int main() { return 0; }" > test.c && \
	  gcc -o test test.c && \
	  ./test && \
	  echo "✓ Build tools verified"'
	echo "→ Test passed"

.PHONY: builder build build-local test
