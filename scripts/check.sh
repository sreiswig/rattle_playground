#!/usr/bin/env bash
# Copyright 2026 Sam Reiswig
# SPDX-License-Identifier: Apache-2.0
set -euo pipefail
cd "$(dirname "$0")/.."
exec make check "$@"
