#!/usr/bin/env bash
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
VENV="$HERE/.venv"

python3 -m venv "$VENV" 2>/dev/null || python -m venv "$VENV"
"$VENV/bin/pip" install --upgrade pip
"$VENV/bin/pip" install -r "$HERE/requirements.txt"

exec "$VENV/bin/gunicorn" --config "$HERE/gunicorn.conf.py" wsgi:application
