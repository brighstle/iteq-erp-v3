# ITEQ ERP V3 — build all projects
$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
Set-Location -LiteralPath $root

Write-Host "Building ITEQ ERP V3 solution..." -ForegroundColor Cyan
dotnet build ITEQ.ERP.sln -c Release
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "Running tests..." -ForegroundColor Cyan
dotnet test tests/ITEQ.ERP.Tests/ITEQ.ERP.Tests.csproj -c Release --no-build
exit $LASTEXITCODE
