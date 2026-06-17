# Stage 11 — post-deployment support structure validation
$ErrorActionPreference = "Stop"
Set-Location -LiteralPath $PSScriptRoot

Write-Host "ITEQ ERP V3 — Stage 11 Post-Deployment" -ForegroundColor Cyan
dotnet build ITEQ.ERP.sln -c Release
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

dotnet test tests\ITEQ.ERP.Tests\ITEQ.ERP.Tests.csproj -c Release --filter "FullyQualifiedName~PostDeployment" --no-build
if ($LASTEXITCODE -ne 0) {
    dotnet test tests\ITEQ.ERP.Tests\ITEQ.ERP.Tests.csproj -c Release --filter "FullyQualifiedName~PostDeployment"
}
exit $LASTEXITCODE
