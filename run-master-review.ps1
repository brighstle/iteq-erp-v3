# Master system review — build, test, package validation, doc check
$ErrorActionPreference = "Stop"
Set-Location -LiteralPath $PSScriptRoot

Write-Host "=== ITEQ ERP V3 Master System Review ===" -ForegroundColor Cyan

Write-Host "[1/5] Build..." -ForegroundColor Cyan
dotnet build ITEQ.ERP.sln -c Release
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "[2/5] Tests (all)..." -ForegroundColor Cyan
dotnet test tests\ITEQ.ERP.Tests\ITEQ.ERP.Tests.csproj -c Release --no-build
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "[3/5] Master doc artifacts..." -ForegroundColor Cyan
$required = @(
    "docs\MASTER\ARCHITECTURE-OVERVIEW.md",
    "docs\MASTER\PRODUCTION-READINESS.md",
    "docs\MASTER\PLACEHOLDERS-REGISTRY.md",
    "docs\MASTER\ISSUE-LOG.md",
    "packaging\README.md",
    "deployment\README.md",
    "go-live\GO-LIVE-CHECKLIST.md",
    "post-deployment\LIVE-SUPPORT-PLAN.md"
)
foreach ($f in $required) {
    if (-not (Test-Path -LiteralPath $f)) {
        Write-Error "Missing required: $f"
    }
}

Write-Host "[4/5] Installers (if missing, build)..." -ForegroundColor Cyan
if (-not (Test-Path "dist\ITEQ-ERP-V3-Server-3.0.0-win-x64.zip")) {
    & ".\packaging\build-packages.ps1"
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} else {
    Write-Host "  Server/workstation ZIPs present." -ForegroundColor Gray
}

Write-Host "[5/5] Master review tests..." -ForegroundColor Cyan
dotnet test tests\ITEQ.ERP.Tests\ITEQ.ERP.Tests.csproj -c Release --no-build --filter "FullyQualifiedName~MasterReview"
if ($LASTEXITCODE -ne 0) {
    dotnet test tests\ITEQ.ERP.Tests\ITEQ.ERP.Tests.csproj -c Release --filter "FullyQualifiedName~MasterReview"
}
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host ""
Write-Host "Master review PASSED. See docs\MASTER\PRODUCTION-READINESS.md" -ForegroundColor Green
