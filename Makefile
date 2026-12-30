# Copyright 2026 Sam Reiswig
# SPDX-License-Identifier: Apache-2.0

# Local proof check. Requires a built Rattle compiler.
#   git clone https://github.com/anthropics/rattle.git ../rattle
#   cd ../rattle/rattle && ./bootstrap.sh
#
# Override the compiler tree with:
#   make check RATTLE_DIR=/path/to/rattle/rattle

RATTLE_DIR ?= $(abspath ../rattle/rattle)
BAZEL ?= bazel
TARGET ?= //examples/path_confinement:path_confinement

.PHONY: check check-ready

check-ready:
	@test -x "$(RATTLE_DIR)/build/rattle" || { \
	  echo "Rattle compiler not found at $(RATTLE_DIR)/build/rattle"; \
	  echo "Build it first (x86-64 Linux):"; \
	  echo "  git clone https://github.com/anthropics/rattle.git"; \
	  echo "  cd rattle/antt && rustup target add x86_64-unknown-linux-musl"; \
	  echo "  cd ../rattle && ./bootstrap.sh"; \
	  echo "Then re-run: make check RATTLE_DIR=/path/to/rattle/rattle"; \
	  exit 1; \
	}
	@command -v $(BAZEL) >/dev/null || { echo "bazel (Bazelisk) is required"; exit 1; }

check: check-ready
	ln -sfn "$(RATTLE_DIR)" .rattle
	$(BAZEL) build $(TARGET)
	@echo "Proof check succeeded for $(TARGET)."
