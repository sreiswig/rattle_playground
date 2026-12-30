# Copyright 2026 Sam Reiswig
# SPDX-License-Identifier: Apache-2.0

# Local proof check. Requires a built Rattle compiler at the pinned commit.
#   git clone https://github.com/anthropics/rattle.git ../rattle
#   git -C ../rattle checkout 3237c1496bb7566637d2bacf51c67d8c984d4e56
#   cd ../rattle/antt && rustup target add x86_64-unknown-linux-musl
#   cd ../rattle && ./bootstrap.sh
#
# Override the compiler tree with:
#   make check RATTLE_DIR=/path/to/rattle/rattle
#
# Bare `make` runs `check`.

RATTLE_DIR ?= $(abspath ../rattle/rattle)
RATTLE_COMMIT ?= 3237c1496bb7566637d2bacf51c67d8c984d4e56
BAZEL ?= bazel
BAZEL_VERSION ?= 9.3.1
# SHA-256 of the Bazel 9.3.1 linux-x86_64 binary used for the recorded checks.
BAZEL_SHA256 ?= 7f775b54bbec487efaf0f49ccda1d2ed02cd34f582edfdd6aeeec76e39ef585c
TARGET ?= //examples/path_confinement:path_confinement
SKIP_RATTLE_PIN ?= 0
SKIP_BAZEL_PIN ?= 0

.DEFAULT_GOAL := check
.PHONY: check check-ready model-cases test-check-exit

check-ready:
	@test -x "$(RATTLE_DIR)/build/rattle" || { \
	  echo "Rattle compiler not found at $(RATTLE_DIR)/build/rattle"; \
	  echo "Build the pinned commit (x86-64 Linux):"; \
	  echo "  git clone https://github.com/anthropics/rattle.git"; \
	  echo "  git -C rattle checkout $(RATTLE_COMMIT)"; \
	  echo "  cd rattle/antt && rustup target add x86_64-unknown-linux-musl"; \
	  echo "  cd ../rattle && ./bootstrap.sh"; \
	  echo "Then re-run: make check RATTLE_DIR=/path/to/rattle/rattle"; \
	  exit 1; \
	}
	@command -v $(BAZEL) >/dev/null || { echo "bazel (Bazelisk) is required"; exit 1; }
	@if [ "$(SKIP_RATTLE_PIN)" != "1" ]; then \
	  got="$$(git -C "$(RATTLE_DIR)/.." rev-parse HEAD 2>/dev/null || true)"; \
	  if [ "$$got" != "$(RATTLE_COMMIT)" ]; then \
	    echo "Rattle checkout is $$got, expected $(RATTLE_COMMIT)"; \
	    exit 1; \
	  fi; \
	fi
	@if [ "$(SKIP_BAZEL_PIN)" != "1" ]; then \
	  label="$$($(BAZEL) version 2>/dev/null | awk '/Build label:/ {print $$3}')"; \
	  if [ "$$label" != "$(BAZEL_VERSION)" ]; then \
	    echo "Bazel is $$label, expected $(BAZEL_VERSION) from .bazelversion"; \
	    exit 1; \
	  fi; \
	fi

model-cases:
	python3 scripts/model_cases.py

test-check-exit:
	bash scripts/test_check_exit.sh

check: check-ready
	RATTLE_DIR="$(RATTLE_DIR)" BAZEL="$(BAZEL)" TARGET="$(TARGET)" \
	  SKIP_RATTLE_PIN="$(SKIP_RATTLE_PIN)" SKIP_BAZEL_PIN="$(SKIP_BAZEL_PIN)" \
	  bash scripts/check.sh
