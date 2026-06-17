# Validates whether this checkout can build the Windows workstation package.
[CmdletBinding()]
param(
    [string]$Solution = "ITEQ.ERP.sln",
    [string]$DesktopProject = "src\ITEQ.ERP.Desktop\ITEQ.ERP.Desktop.csproj",
    [switch]$RequireWindows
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

function Add-Result {
    param(
        [System.Collections.Generic.List[object]]$Results,
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][bool]$Passed,
        [Parameter(Mandatory = $true)][string]$Message
    )

    $Results.Add([pscustomobject]@{
        Check = $Name
        Passed = $Passed
        Message = $Message
    }) | Out-Null
}

function Test-IsWindows {
    if ($PSVersionTable.PSVersion.Major -ge 6) {
        return $IsWindows
    }

    return $env:OS -eq "Windows_NT"
}

$results = [System.Collections.Generic.List[object]]::new()
$solutionPath = Resolve-RepoPath $Solution
$desktopProjectPath = Resolve-RepoPath $DesktopProject

$dotnet = Get-Command dotnet -ErrorAction SilentlyContinue
Add-Result $results ".NET SDK" ($null -ne $dotnet) $(if ($dotnet) { "Found dotnet at $($dotnet.Source)." } else { "dotnet was not found on PATH. Install the .NET 8 SDK." })

$runningOnWindows = Test-IsWindows
if ($RequireWindows) {
    Add-Result $results "Windows build host" $runningOnWindows $(if ($runningOnWindows) { "Running on Windows." } else { "WPF workstation publish should be run on Windows." })
} else {
    Add-Result $results "Windows build host" $true $(if ($runningOnWindows) { "Running on Windows." } else { "Not Windows. Use -RequireWindows to fail non-Windows preflight runs." })
}

$solutionExists = Test-Path -LiteralPath $solutionPath
Add-Result $results "Solution file" $solutionExists $(if ($solutionExists) { "Found $Solution." } else { "Missing $Solution." })

$desktopProjectExists = Test-Path -LiteralPath $desktopProjectPath
Add-Result $results "Desktop project" $desktopProjectExists $(if ($desktopProjectExists) { "Found $DesktopProject." } else { "Missing $DesktopProject." })

$missingProjects = @()
if ($solutionExists) {
    $projectPattern = 'Project\("[^"]+"\)\s*=\s*"[^"]+",\s*"([^"]+\.csproj)"'
    foreach ($line in Get-Content -LiteralPath $solutionPath) {
        $match = [regex]::Match($line, $projectPattern)
        if ($match.Success) {
            $projectPath = Resolve-RepoPath $match.Groups[1].Value
            if (-not (Test-Path -LiteralPath $projectPath)) {
                $missingProjects += $match.Groups[1].Value
            }
        }
    }
}

Add-Result $results "Solution project files" ($missingProjects.Count -eq 0) $(if ($missingProjects.Count -eq 0) { "All .csproj files referenced by the solution are present." } else { "Missing $($missingProjects.Count) project file(s): $($missingProjects -join ', ')" })

Write-Host "ITEQ ERP V3 workstation package readiness" -ForegroundColor Cyan
foreach ($result in $results) {
    if ($result.Passed) {
        Write-Host "[PASS] $($result.Check): $($result.Message)" -ForegroundColor Green
    } else {
        Write-Host "[FAIL] $($result.Check): $($result.Message)" -ForegroundColor Red
    }
}

$failed = @($results | Where-Object { -not $_.Passed })
if ($failed.Count -gt 0) {
    Write-Host ""
    Write-Host "Readiness check failed. Restore the missing source files or prerequisites before building the real workstation package." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Readiness check passed. You can build the workstation package with:" -ForegroundColor Green
Write-Host ".\packaging\build-workstation-package.ps1"
