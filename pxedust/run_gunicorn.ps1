$ErrorActionPreference = 'Stop'

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$venv = Join-Path $here '.venv'
if (-not (Test-Path $venv)) {
  python -m venv $venv
}

& "$venv\Scripts\pip.exe" install --upgrade pip
& "$venv\Scripts\pip.exe" install -r "$here\requirements.txt"

# Deprecated: use ./pxedust/run_gunicorn.sh (bash) instead
throw "Deprecated. Use bash: ./pxedust/run_gunicorn.sh"
