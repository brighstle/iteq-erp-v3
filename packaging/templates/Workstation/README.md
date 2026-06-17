# ITEQ ERP V3 Workstation Installer

Package: `{{PackageName}}`

This ZIP installs the ITEQ ERP V3 Windows workstation client on a local Windows machine.

## Prerequisites

- Windows 10 or Windows 11
- .NET 8 Desktop Runtime, unless this package was built with `-SelfContained`
- Network access to the ITEQ ERP API/server

Download the .NET 8 Desktop Runtime from:

https://dotnet.microsoft.com/download/dotnet/8.0

## Install

1. Right-click the ZIP, choose **Properties**, and select **Unblock** if Windows shows that option.
2. Extract the ZIP to a temporary folder.
3. Open PowerShell.
4. For a machine-wide install, run PowerShell as Administrator:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\install-workstation.ps1 -InstallScope Machine -ApiBaseUrl "http://YOUR-SERVER:5050"
```

For a current-user install that does not require Administrator:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\install-workstation.ps1 -InstallScope CurrentUser -ApiBaseUrl "http://YOUR-SERVER:5050"
```

Replace `http://YOUR-SERVER:5050` with the API address for your ITEQ ERP server.

## What the installer does

- Copies the workstation app to:
  - Machine scope: `%ProgramFiles%\ITEQ\ERP V3\Workstation`
  - Current user scope: `%LOCALAPPDATA%\Programs\ITEQ\ERP V3\Workstation`
- Creates Start Menu shortcuts
- Creates a Desktop shortcut unless `-NoDesktopShortcut` is used
- Writes workstation configuration to:
  - Machine scope: `%ProgramData%\ITEQ\ERP\V3\config`
  - Current user scope: `%APPDATA%\ITEQ\ERP\V3\config`

## Uninstall

Use the Start Menu shortcut named **Uninstall ITEQ ERP V3 Workstation**, or run:

```powershell
.\scripts\uninstall-workstation.ps1 -InstallScope Machine
```

For a current-user install:

```powershell
.\scripts\uninstall-workstation.ps1 -InstallScope CurrentUser
```

Add `-RemoveConfig` only if you also want to delete local workstation configuration.
