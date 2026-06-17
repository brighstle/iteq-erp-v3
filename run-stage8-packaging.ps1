# Stage 8 — build installers and run packaging tests
$ErrorActionPreference = "Stop"
Set-Location -LiteralPath $PSScriptRoot
& ".\packaging\build-packages.ps1"
exit $LASTEXITCODE
