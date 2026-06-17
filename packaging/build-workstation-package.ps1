# Builds a Windows workstation installer ZIP for ITEQ ERP V3.
[CmdletBinding()]
param(
    [string]$Configuration = "Release",
    [string]$Runtime = "win-x64",
    [string]$Version,
    [string]$DesktopProject = "src\ITEQ.ERP.Desktop\ITEQ.ERP.Desktop.csproj",
    [string]$OutputRoot = "dist",
    [switch]$SelfContained,
    [switch]$NoPublish
)

$ErrorActionPreference = "Stop"

$repoRoot = Resolve-Path -LiteralPath (Join-Path $PSScriptRoot "..")
Set-Location -LiteralPath $repoRoot

function Resolve-RepoPath {
    param([Parameter(Mandatory = $true)][string]$Path)

    if ([System.IO.Path]::IsPathRooted($Path)) {
        return $Path
    }

    return Join-Path $repoRoot $Path
}

function Get-ProjectVersion {
    $propsPath = Join-Path $repoRoot "Directory.Build.props"
    if (-not (Test-Path -LiteralPath $propsPath)) {
        return "0.0.0"
    }

    [xml]$props = Get-Content -LiteralPath $propsPath
    $versionNode = $props.Project.PropertyGroup.Version | Select-Object -First 1
    if ([string]::IsNullOrWhiteSpace($versionNode)) {
        return "0.0.0"
    }

    return [string]$versionNode
}

function Copy-TemplateFile {
    param(
        [Parameter(Mandatory = $true)][string]$Source,
        [Parameter(Mandatory = $true)][string]$Destination,
        [Parameter(Mandatory = $true)][hashtable]$Tokens
    )

    $content = Get-Content -LiteralPath $Source -Raw
    foreach ($key in $Tokens.Keys) {
        $content = $content.Replace("{{$key}}", [string]$Tokens[$key])
    }

    Set-Content -LiteralPath $Destination -Value $content -Encoding UTF8
}

if ([string]::IsNullOrWhiteSpace($Version)) {
    $Version = Get-ProjectVersion
}

$outputRootPath = Resolve-RepoPath $OutputRoot
$artifactsRoot = Join-Path $repoRoot "artifacts\packaging"
$packageName = "ITEQ-ERP-V3-Workstation-$Version-$Runtime"
$stagingRoot = Join-Path $artifactsRoot $packageName
$appRoot = Join-Path $stagingRoot "app"
$scriptsRoot = Join-Path $stagingRoot "scripts"
$configRoot = Join-Path $stagingRoot "config"
$templatesRoot = Join-Path $PSScriptRoot "templates\Workstation"
$zipPath = Join-Path $outputRootPath "$packageName.zip"

Write-Host "ITEQ ERP V3 workstation package" -ForegroundColor Cyan
Write-Host "  Version: $Version"
Write-Host "  Runtime: $Runtime"
Write-Host "  Output : $zipPath"

if (Test-Path -LiteralPath $stagingRoot) {
    Remove-Item -LiteralPath $stagingRoot -Recurse -Force
}

New-Item -ItemType Directory -Force -Path $appRoot, $scriptsRoot, $configRoot, $outputRootPath | Out-Null

if ($NoPublish) {
    Set-Content `
        -LiteralPath (Join-Path $appRoot ".payload-placeholder.txt") `
        -Value "Created by packaging\build-workstation-package.ps1 -NoPublish for package layout validation." `
        -Encoding UTF8
} else {
    $desktopProjectPath = Resolve-RepoPath $DesktopProject
    if (-not (Test-Path -LiteralPath $desktopProjectPath)) {
        throw "Desktop project not found: $desktopProjectPath. Restore the full repository before building the workstation package."
    }

    if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
        throw ".NET SDK was not found on PATH. Install the .NET 8 SDK before building the workstation package."
    }

    $publishArgs = @(
        "publish",
        $desktopProjectPath,
        "-c", $Configuration,
        "-r", $Runtime,
        "-o", $appRoot,
        "--self-contained"
    )

    if ($SelfContained) {
        $publishArgs += "true"
    } else {
        $publishArgs += "false"
        $publishArgs += "-p:UseAppHost=true"
    }

    $publishArgs += "-p:PublishSingleFile=false"

    Write-Host "Publishing desktop app..." -ForegroundColor Cyan
    & dotnet @publishArgs
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
}

$tokens = @{
    "PackageName" = $packageName
    "Version" = $Version
    "Runtime" = $Runtime
}

Copy-TemplateFile `
    -Source (Join-Path $templatesRoot "install-workstation.ps1") `
    -Destination (Join-Path $scriptsRoot "install-workstation.ps1") `
    -Tokens $tokens

Copy-TemplateFile `
    -Source (Join-Path $templatesRoot "uninstall-workstation.ps1") `
    -Destination (Join-Path $scriptsRoot "uninstall-workstation.ps1") `
    -Tokens $tokens

Copy-TemplateFile `
    -Source (Join-Path $templatesRoot "README.md") `
    -Destination (Join-Path $stagingRoot "README.md") `
    -Tokens $tokens

$sharedConfigExample = Join-Path $repoRoot "config\appsettings.shared.example.json"
if (Test-Path -LiteralPath $sharedConfigExample) {
    Copy-Item -LiteralPath $sharedConfigExample -Destination (Join-Path $configRoot "appsettings.shared.example.json") -Force
}

if (Test-Path -LiteralPath $zipPath) {
    Remove-Item -LiteralPath $zipPath -Force
}

Compress-Archive -Path (Join-Path $stagingRoot "*") -DestinationPath $zipPath -Force

Write-Host ""
Write-Host "Created workstation package: $zipPath" -ForegroundColor Green
Write-Output $zipPath
