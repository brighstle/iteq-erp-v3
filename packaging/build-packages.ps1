# Builds distributable installer packages for ITEQ ERP V3.
[CmdletBinding()]
param(
    [string]$Configuration = "Release",
    [string]$Runtime = "win-x64",
    [string]$Version,
    [string]$OutputRoot = "dist",
    [switch]$SelfContained,
    [switch]$NoPublish,
    [switch]$WorkstationOnly
)

$ErrorActionPreference = "Stop"
Set-Location -LiteralPath (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot ".."))

Write-Host "ITEQ ERP V3 package build" -ForegroundColor Cyan

$workstationArgs = @{
    Configuration = $Configuration
    Runtime = $Runtime
    OutputRoot = $OutputRoot
}

if (-not [string]::IsNullOrWhiteSpace($Version)) {
    $workstationArgs.Version = $Version
}

if ($SelfContained) {
    $workstationArgs.SelfContained = $true
}

if ($NoPublish) {
    $workstationArgs.NoPublish = $true
}

& "$PSScriptRoot\build-workstation-package.ps1" @workstationArgs
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

if (-not $WorkstationOnly) {
    $serverProject = "src\ITEQ.ERP.Api\ITEQ.ERP.Api.csproj"
    if (Test-Path -LiteralPath $serverProject) {
        Write-Host "Server packaging is not yet implemented in this repository; workstation package completed." -ForegroundColor Yellow
    } else {
        Write-Host "Server project not found; skipped server package." -ForegroundColor Yellow
    }
}

Write-Host "Package build complete." -ForegroundColor Green
