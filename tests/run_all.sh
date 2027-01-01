#!/usr/bin/env bash
# Полный гейт KOBzone: pytest (with -X dev) по tests/python.
# Использование: bash tests/run_all.sh
set -u
KORNE="$(cd "$(dirname "$0")/.." && pwd)"
cd "$KORNE"
"$KORNE/venv/bin/python" -X dev -m pytest -q || exit 1
