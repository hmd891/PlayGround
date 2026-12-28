#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR for screenshot evidence}"
RUNTIME_DIR="${RUNTIME_DIR:-/home/runner/work/_temp/omgithub-runtime}"
CAPTURE_RUNNER_DIR="${RUNNER_TEMP:-/home/runner/work/_temp}"
export CAPTURE_URL CAPTURE_DIR

run() { /usr/bin/time -p "$@"; }
run mkdir -p "$CAPTURE_DIR"
run test -r "$RUNTIME_DIR/scripts/default-capture.mjs"
run test -d "$CAPTURE_RUNNER_DIR"
run node --input-type=module -e 'const u=new URL(process.env.CAPTURE_URL); if (!/^https?:$/.test(u.protocol)) process.exit(1)'

# The runtime capture owns and closes its Chromium instance and maps temporary
# browser/navigation infrastructure failures to exit 75.
run node "$RUNTIME_DIR/scripts/default-capture.mjs"
run test -s "$CAPTURE_DIR/final-desktop.png"
run test -s "$CAPTURE_DIR/final-mobile.png"
