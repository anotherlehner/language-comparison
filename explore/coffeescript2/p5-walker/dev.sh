#!/usr/bin/env bash
set -euo pipefail

browser-sync start \
  --server "." \
  --files "./**/*.coffee, ./**/*.html, ./**/*.css" \
  --no-notify \
  --no-open &
