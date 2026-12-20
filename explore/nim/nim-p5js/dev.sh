#!/usr/bin/env bash
set -euo pipefail

SRC_DIR="src"
ENTRY_NIM="src/main.nim"
OUT_JS="build/main.js"
SERVE_DIR="."

cleanup() {
  # Stop background processes when exiting the script
  kill 0 2>/dev/null || true
}
trap cleanup EXIT INT TERM

browser-sync start \
  --server "$SERVE_DIR" \
  --files "$SERVE_DIR/**/*.js, $SERVE_DIR/**/*.html, $SERVE_DIR/**/*.css" \
  --no-notify \
  --no-open &

while true; do
  find src -type f -name '*.nim' | entr -n make
  sleep 0.2
done
