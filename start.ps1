$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
if (-not (Test-Path '.envapp\Scripts\python.exe')) { throw 'Run setup.ps1 first.' }
& '.envapp\Scripts\python.exe' manage.py migrate --noinput
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& '.envapp\Scripts\python.exe' manage.py runserver 127.0.0.1:8000 --noreload
 