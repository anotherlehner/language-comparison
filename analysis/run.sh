#!/usr/bin/env bash
# Collects per-language metrics across all subfolders and writes every chart
# to ./charts. Creates a local .venv with matplotlib if it is not installed.
rm charts/*

set -euo pipefail
cd "$(dirname "$0")"

python=python3
if ! "$python" -c "import matplotlib" 2>/dev/null; then
    [ -d .venv ] || python3 -m venv .venv
    python=.venv/bin/python
    "$python" -c "import matplotlib" 2>/dev/null \
        || "$python" -m pip install --quiet matplotlib
fi

"$python" info.py
"$python" chart.py
