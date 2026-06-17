# Stage 9 — deployment validation (docs + automated checks)
$ErrorActionPreference = "Stop"
Set-Location -LiteralPath $PSScriptRoot

Write-Host "ITEQ ERP V3 — Stage 9 Deployment Setup" -ForegroundColor Cyan

Write-Host "Building solution..." -ForegroundColor Cyan
dotnet build ITEQ.ERP.sln -c Release
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "Running deployment + packaging tests..." -ForegroundColor Cyan
dotnet test tests\ITEQ.ERP.Tests\ITEQ.ERP.Tests.csproj -c Release --filter "FullyQualifiedName~Deployment|FullyQualifiedName~Packaging|FullyQualifiedName~Foundation"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

if (-not (Test-Path -LiteralPath "dist\ITEQ-ERP-V3-Server-3.0.0-win-x64.zip")) {
    Write-Host "Building installer packages (Stage 8)..." -ForegroundColor Yellow
    & ".\packaging\build-packages.ps1"
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

Write-Host "Running deployment validation script..." -ForegroundColor Cyan
& ".\deployment\scripts\validate-deployment.ps1" -Mode Repository
$validateExit = $LASTEXITCODE

Write-Host ""
Write-Host "Stage 9 complete. Guides: deployment\README.md" -ForegroundColor Green
exit $validateExit
