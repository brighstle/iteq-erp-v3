# Stage 7 — full test & hardening run
$ErrorActionPreference = "Stop"
Set-Location -LiteralPath $PSScriptRoot

Write-Host "ITEQ ERP V3 — Stage 7 Testing" -ForegroundColor Cyan
dotnet build ITEQ.ERP.sln -c Release
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "Unit & workflow tests (default)..." -ForegroundColor Cyan
dotnet test tests\ITEQ.ERP.Tests\ITEQ.ERP.Tests.csproj -c Release --no-build
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

if ($env:ITEQ_RUN_DB_TESTS -eq "1") {
    Write-Host "Optional database tests enabled (ITEQ_RUN_DB_TESTS=1)..." -ForegroundColor Yellow
    dotnet test tests\ITEQ.ERP.Tests\ITEQ.ERP.Tests.csproj -c Release --no-build --filter "FullyQualifiedName~OptionalDatabase"
}

Write-Host "Stage 7 test run complete." -ForegroundColor Green
