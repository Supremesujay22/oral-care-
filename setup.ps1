$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
if (-not (Test-Path '.envapp\Scripts\python.exe')) {
    py -3.12 -m venv .envapp
    if ($LASTEXITCODE -ne 0) { throw 'Install Python 3.12 and rerun setup.ps1.' }
}
& '.envapp\Scripts\python.exe' -m ensurepip --upgrade
& '.envapp\Scripts\python.exe' -m pip install -r requirements.txt
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& '.envapp\Scripts\python.exe' -m playwright install chromium
& '.envapp\Scripts\python.exe' manage.py migrate --noinput
& '.envapp\Scripts\python.exe' manage.py seed_content
if (Test-Path 'artifacts\comparison.json') { & '.envapp\Scripts\python.exe' manage.py import_models }
& '.envapp\Scripts\python.exe' manage.py bootstrap_local
& '.envapp\Scripts\python.exe' manage.py collectstatic --noinput
Write-Host 'Setup complete. Run .\start.ps1. Local credentials: private\local-access.txt'
