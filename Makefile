.PHONY: deps build install clean test check help version release-notes dev

# Variables
BINARY_NAME=workie
BUILD_DIR=build
PREFIX ?= $(HOME)/.local
# A target from `blood build --help`, such as linux-arm64. Empty builds for this machine.
TARGET ?=

# Version information
VERSION ?= $(shell git describe --tags --always --dirty 2>/dev/null || echo "dev")
COMMIT ?= $(shell git rev-parse --short HEAD 2>/dev/null || echo "unknown")
BUILD_DATE ?= $(shell date -u +"%Y-%m-%d %H:%M:%S UTC")

# Default target
help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Targets:'
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-15s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

deps: ## Download the packages in package.lock
	blood pkg fetch

# Blood has no build-time variables, so this compiles a copy of the sources with version.blood filled in.
build: deps ## Build the binary
	@mkdir -p $(BUILD_DIR)
	@stage=$$(mktemp -d) && trap 'rm -rf "$$stage"' EXIT && \
	cp -R package.blood package.lock src "$$stage" && \
	sed -e 's|VERSION: str = ".*"|VERSION: str = "$(VERSION)"|' \
		-e 's|COMMIT: str = ".*"|COMMIT: str = "$(COMMIT)"|' \
		-e 's|BUILD_DATE: str = ".*"|BUILD_DATE: str = "$(BUILD_DATE)"|' \
		src/version.blood > "$$stage/src/version.blood" && \
	out="$$(pwd)/$(BUILD_DIR)/$(BINARY_NAME)" && \
	(cd "$$stage" && blood build workie.main $(if $(TARGET),--target $(TARGET)) -o "$$out")
	@echo "Binary built: $(BUILD_DIR)/$(BINARY_NAME) (version: $(VERSION))"

install: build ## Install the binary to PREFIX/bin (default ~/.local/bin)
	@mkdir -p "$(PREFIX)/bin"
	install -m 755 $(BUILD_DIR)/$(BINARY_NAME) "$(PREFIX)/bin/$(BINARY_NAME)"

check: deps ## Check types, ownership and lints
	blood check
	blood lint

test: deps ## Run tests
	blood test

clean: ## Clean build artifacts
	rm -rf $(BUILD_DIR)

version: ## Show version information that would be built
	@echo "Version: $(VERSION)"
	@echo "Commit: $(COMMIT)"
	@echo "Build Date: $(BUILD_DATE)"

release-notes: ## Print the CHANGELOG.md section for VERSION, such as VERSION=v0.2.0
	@awk -v version="$(VERSION:v%=%)" ' \
		/^## / { found = ($$2 == version); next } \
		found { print; if (NF) printed = 1 } \
		END { if (!printed) { print "CHANGELOG.md has no notes for " version > "/dev/stderr"; exit 1 } }' CHANGELOG.md

dev: build ## Build and show the help
	./$(BUILD_DIR)/$(BINARY_NAME) --help
