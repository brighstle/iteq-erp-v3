# Stage 10 — Go-live verification
$ErrorActionPreference = "Stop"
Set-Location -LiteralPath $PSScriptRoot

Write-Host "ITEQ ERP V3 — Stage 10 Go-Live Verification" -ForegroundColor Cyan

dotnet build ITEQ.ERP.sln -c Release
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

dotnet test tests\ITEQ.ERP.Tests\ITEQ.ERP.Tests.csproj -c Release --filter "FullyQualifiedName~GoLive"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$includeDb = $false
if ($env:ITEQ_RUN_DB_TESTS -eq "1") {
    $cfg = "C:\ProgramData\ITEQ\ERP\V3\config\appsettings.shared.json"
    if ($env:DB_PASSWORD -or (Test-Path -LiteralPath $cfg)) {
        $includeDb = $true
        Write-Host "Including database master-data checks..." -ForegroundColor Yellow
    }
}

& ".\go-live\scripts\verify-go-live.ps1" -IncludeDatabase:$includeDb
exit $LASTEXITCODE
