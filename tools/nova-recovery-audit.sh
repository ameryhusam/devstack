#!/usr/bin/env bash
# Backward-compatible entry point. The canonical whole-project collector is
# diagnostic/run.sh; this wrapper avoids maintaining two separate collectors.
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
exec bash "$SCRIPT_DIR/../diagnostic/run.sh" "$@"
