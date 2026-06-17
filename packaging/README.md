# ITEQ ERP V3 Packaging

This folder contains scripts for building Windows installer ZIP packages.

## Workstation package

First verify that the checkout has the required source files and tooling:

```powershell
.\packaging\test-workstation-package-readiness.ps1 -RequireWindows
```

Build the workstation installer ZIP from a Windows machine with the full source tree:

```powershell
.\packaging\build-workstation-package.ps1
```

The output is written to:

```text
dist\ITEQ-ERP-V3-Workstation-<version>-win-x64.zip
```

By default the package is framework-dependent and requires the target workstation to have the .NET 8 Desktop Runtime installed.

To build a self-contained package:

```powershell
.\packaging\build-workstation-package.ps1 -SelfContained
```

To build every package currently supported by this repository:

```powershell
.\packaging\build-packages.ps1
```

## Package validation without publishing

When the full `src\ITEQ.ERP.Desktop` project is not available, validate the installer layout and ZIP creation with:

```powershell
.\packaging\build-workstation-package.ps1 -NoPublish
```

The `-NoPublish` package contains a placeholder payload and is only for script validation. It is not installable.

## Workstation install command

After copying the generated ZIP to the Windows workstation:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\install-workstation.ps1 -InstallScope Machine -ApiBaseUrl "http://YOUR-SERVER:5050"
```

Use `-InstallScope CurrentUser` when the user does not have Administrator rights.
