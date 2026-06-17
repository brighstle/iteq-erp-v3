# Uninstalls ITEQ ERP V3 Workstation.
[CmdletBinding()]
param(
    [ValidateSet("Machine", "CurrentUser")]
    [string]$InstallScope = "Machine",

    [switch]$RemoveConfig
)

$ErrorActionPreference = "Stop"

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

if ($InstallScope -eq "Machine" -and -not (Test-IsAdministrator)) {
    throw "Machine-wide uninstall requires an elevated PowerShell session. Re-run as Administrator or use -InstallScope CurrentUser."
}

if ($InstallScope -eq "Machine") {
    $installRoot = Join-Path $env:ProgramFiles "ITEQ\ERP V3\Workstation"
    $configRoot = Join-Path $env:ProgramData "ITEQ\ERP\V3\config"
    $startMenuRoot = Join-Path $env:ProgramData "Microsoft\Windows\Start Menu\Programs\ITEQ ERP V3"
    $desktopRoot = [Environment]::GetFolderPath("CommonDesktopDirectory")
} else {
    $installRoot = Join-Path $env:LOCALAPPDATA "Programs\ITEQ\ERP V3\Workstation"
    $configRoot = Join-Path $env:APPDATA "ITEQ\ERP\V3\config"
    $startMenuRoot = Join-Path ([Environment]::GetFolderPath("StartMenu")) "Programs\ITEQ ERP V3"
    $desktopRoot = [Environment]::GetFolderPath("Desktop")
}

Write-Host "Uninstalling ITEQ ERP V3 Workstation {{Version}}..." -ForegroundColor Cyan

$shortcuts = @(
    (Join-Path $startMenuRoot "ITEQ ERP V3 Workstation.lnk"),
    (Join-Path $startMenuRoot "Uninstall ITEQ ERP V3 Workstation.lnk"),
    (Join-Path $desktopRoot "ITEQ ERP V3 Workstation.lnk")
)

foreach ($shortcut in $shortcuts) {
    if (Test-Path -LiteralPath $shortcut) {
        Remove-Item -LiteralPath $shortcut -Force
    }
}

if ((Test-Path -LiteralPath $startMenuRoot) -and -not (Get-ChildItem -LiteralPath $startMenuRoot -Force)) {
    Remove-Item -LiteralPath $startMenuRoot -Force
}

if (Test-Path -LiteralPath $installRoot) {
    Remove-Item -LiteralPath $installRoot -Recurse -Force
}

if ($RemoveConfig -and (Test-Path -LiteralPath $configRoot)) {
    Remove-Item -LiteralPath $configRoot -Recurse -Force
}

Write-Host "ITEQ ERP V3 Workstation uninstalled." -ForegroundColor Green
if (-not $RemoveConfig) {
    Write-Host "Configuration was kept at: $configRoot"
}
