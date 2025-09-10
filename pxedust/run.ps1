$ErrorActionPreference = 'Stop'

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$venv = Join-Path $here '.venv'
if (-not (Test-Path $venv)) {
  python -m venv $venv
}

& "$venv\Scripts\pip.exe" install --upgrade pip
& "$venv\Scripts\pip.exe" install -r "$here\requirements.txt"

$env:FLASK_APP = "$here\app.py"
& "$venv\Scripts\python.exe" "$here\app.py"

# Deprecated: use ./pxedust/run.sh (bash) instead
throw "Deprecated. Use bash: ./pxedust/run.sh"
