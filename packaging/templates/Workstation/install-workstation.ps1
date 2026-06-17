# Installs ITEQ ERP V3 Workstation from this package.
[CmdletBinding()]
param(
    [ValidateSet("Machine", "CurrentUser")]
    [string]$InstallScope = "Machine",

    [string]$ApiBaseUrl = "http://localhost:5050",

    [switch]$NoDesktopShortcut,
    [switch]$SkipRuntimeCheck,
    [switch]$LaunchAfterInstall
)

$ErrorActionPreference = "Stop"

function Test-IsWindows {
    if ($PSVersionTable.PSVersion.Major -ge 6) {
        return $IsWindows
    }

    return $env:OS -eq "Windows_NT"
}

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Test-DotNetDesktopRuntime {
    if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
        return $false
    }

    $runtimes = & dotnet --list-runtimes 2>$null
    foreach ($runtime in $runtimes) {
        if ($runtime -match "^Microsoft\.WindowsDesktop\.App\s+8\.") {
            return $true
        }
    }

    return $false
}

function New-Shortcut {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$TargetPath,
        [string]$Arguments,
        [string]$WorkingDirectory,
        [string]$IconLocation
    )

    $shortcutDirectory = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $shortcutDirectory)) {
        New-Item -ItemType Directory -Force -Path $shortcutDirectory | Out-Null
    }

    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut($Path)
    $shortcut.TargetPath = $TargetPath
    if (-not [string]::IsNullOrWhiteSpace($Arguments)) {
        $shortcut.Arguments = $Arguments
    }
    if (-not [string]::IsNullOrWhiteSpace($WorkingDirectory)) {
        $shortcut.WorkingDirectory = $WorkingDirectory
    }
    if (-not [string]::IsNullOrWhiteSpace($IconLocation)) {
        $shortcut.IconLocation = $IconLocation
    }
    $shortcut.Save()
}

if (-not (Test-IsWindows)) {
    throw "ITEQ ERP V3 Workstation can only be installed on Windows."
}

if ($InstallScope -eq "Machine" -and -not (Test-IsAdministrator)) {
    throw "Machine-wide installation requires an elevated PowerShell session. Re-run as Administrator or use -InstallScope CurrentUser."
}

if (-not $SkipRuntimeCheck -and -not (Test-DotNetDesktopRuntime)) {
    throw ".NET 8 Desktop Runtime is required. Install it from https://dotnet.microsoft.com/download/dotnet/8.0, then re-run this installer. Use -SkipRuntimeCheck only for self-contained packages."
}

$packageRoot = Resolve-Path -LiteralPath (Join-Path $PSScriptRoot "..")
$payloadRoot = Join-Path $packageRoot "app"
$packageScriptsRoot = Join-Path $packageRoot "scripts"
$packageConfigRoot = Join-Path $packageRoot "config"

if (-not (Test-Path -LiteralPath $payloadRoot)) {
    throw "Package payload folder not found: $payloadRoot"
}

$payloadExe = Get-ChildItem -LiteralPath $payloadRoot -Filter "ITEQ.ERP.Desktop*.exe" -File -ErrorAction SilentlyContinue | Select-Object -First 1
if ($null -eq $payloadExe) {
    throw "ITEQ ERP Desktop executable was not found in package app folder. Rebuild the package without -NoPublish."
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

$installerRoot = Join-Path $installRoot "installer"

Write-Host "Installing ITEQ ERP V3 Workstation {{Version}} ({{Runtime}})..." -ForegroundColor Cyan
Write-Host "  Scope : $InstallScope"
Write-Host "  Target: $installRoot"

if (Test-Path -LiteralPath $installRoot) {
    Remove-Item -LiteralPath $installRoot -Recurse -Force
}

New-Item -ItemType Directory -Force -Path $installRoot, $installerRoot, $configRoot, $startMenuRoot | Out-Null
Copy-Item -Path (Join-Path $payloadRoot "*") -Destination $installRoot -Recurse -Force
Copy-Item -Path (Join-Path $packageScriptsRoot "*") -Destination $installerRoot -Recurse -Force

$sharedConfigExample = Join-Path $packageConfigRoot "appsettings.shared.example.json"
$sharedConfig = Join-Path $configRoot "appsettings.shared.json"
if ((Test-Path -LiteralPath $sharedConfigExample) -and -not (Test-Path -LiteralPath $sharedConfig)) {
    Copy-Item -LiteralPath $sharedConfigExample -Destination $sharedConfig -Force
}

$workstationConfig = @{
    Api = @{
        BaseUrl = $ApiBaseUrl
    }
    Workstation = @{
        Package = "{{PackageName}}"
        Version = "{{Version}}"
        Runtime = "{{Runtime}}"
        InstallScope = $InstallScope
        InstalledAtUtc = (Get-Date).ToUniversalTime().ToString("o")
    }
}

$workstationConfig |
    ConvertTo-Json -Depth 5 |
    Set-Content -LiteralPath (Join-Path $configRoot "appsettings.workstation.json") -Encoding UTF8

$installedExe = Join-Path $installRoot $payloadExe.Name
$appShortcut = Join-Path $startMenuRoot "ITEQ ERP V3 Workstation.lnk"
$uninstallShortcut = Join-Path $startMenuRoot "Uninstall ITEQ ERP V3 Workstation.lnk"
$uninstallScript = Join-Path $installerRoot "uninstall-workstation.ps1"

New-Shortcut `
    -Path $appShortcut `
    -TargetPath $installedExe `
    -WorkingDirectory $installRoot `
    -IconLocation "$installedExe,0"

$powerShellExe = Join-Path $env:SystemRoot "System32\WindowsPowerShell\v1.0\powershell.exe"
New-Shortcut `
    -Path $uninstallShortcut `
    -TargetPath $powerShellExe `
    -Arguments "-NoProfile -ExecutionPolicy Bypass -File `"$uninstallScript`" -InstallScope $InstallScope" `
    -WorkingDirectory $installRoot

if (-not $NoDesktopShortcut) {
    New-Shortcut `
        -Path (Join-Path $desktopRoot "ITEQ ERP V3 Workstation.lnk") `
        -TargetPath $installedExe `
        -WorkingDirectory $installRoot `
        -IconLocation "$installedExe,0"
}

$installRecord = @{
    Package = "{{PackageName}}"
    Version = "{{Version}}"
    Runtime = "{{Runtime}}"
    InstallScope = $InstallScope
    InstallRoot = $installRoot
    ConfigRoot = $configRoot
    ApiBaseUrl = $ApiBaseUrl
    InstalledAtUtc = (Get-Date).ToUniversalTime().ToString("o")
}

$installRecord |
    ConvertTo-Json -Depth 5 |
    Set-Content -LiteralPath (Join-Path $installerRoot "install-record.json") -Encoding UTF8

Write-Host ""
Write-Host "ITEQ ERP V3 Workstation installed successfully." -ForegroundColor Green
Write-Host "Configuration folder: $configRoot"

if ($LaunchAfterInstall) {
    Start-Process -FilePath $installedExe -WorkingDirectory $installRoot
}
