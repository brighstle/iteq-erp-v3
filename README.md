# ITEQ ERP V3

**ITEQ Solutions Ltd.** — Native Windows ERP (WPF + .NET 8 + PostgreSQL)

## Stage 3 — Database + import (current)

Full PostgreSQL schema, staging/import tables, and .NET import engine. See [database/README.md](database/README.md).

```powershell
.\database\scripts\apply-all.ps1
dotnet run --project tools\ITEQ.ERP.ImportCli -- --analyze-only   # no DB required
dotnet run --project tools\ITEQ.ERP.ImportCli                   # dry-run → staging tables
```

## Stage 2 — QB POS-style shell (complete)

WPF operational shell (menus, sidebar, module tiles, grids, dialogs).

## Stage 1 — Foundation (complete)

Project structure, API host, PostgreSQL wiring, logging, error handling, backup folders, and installers layout.

| Component | Location |
|-----------|----------|
| Solution | `ITEQ.ERP.sln` |
| WPF desktop | `src/ITEQ.ERP.Desktop` |
| API / backend host | `src/ITEQ.ERP.Api` |
| Services | `src/ITEQ.ERP.Services` |
| Data access | `src/ITEQ.ERP.Data` |
| Shared + infrastructure | `src/ITEQ.ERP.Shared`, `src/ITEQ.ERP.Infrastructure` |
| PostgreSQL scripts | `database/migrations/` |
| Shared config | `config/appsettings.shared.json` |
| Backups | `backups/database/`, `backups/files/` |
| Installers (placeholders) | `installer/Server/`, `installer/Workstation/` |
| Legacy archive | `_archive/` (safe copy of pre-.NET assets) |

## Prerequisites

- Windows 10/11
- [.NET 8 SDK](https://dotnet.microsoft.com/download/dotnet/8.0)
- PostgreSQL 14+ (for API health check and future migrations)
- Visual Studio 2022 (optional) with **.NET desktop development** workload

## Setup

```powershell
cd "f:\ITEQ ERP V3"

# 1. Configuration (edit Postgres password)
Copy-Item config\appsettings.shared.example.json config\appsettings.shared.json

# 2. Create database and apply Stage 1 migration
createdb -U postgres iteq_erp_v3
psql -U postgres -d iteq_erp_v3 -f database\migrations\000_foundation.sql

# 3. Build and test
.\build.ps1
```

## Run

**API** (listens on `http://0.0.0.0:5050`):

```powershell
dotnet run --project src\ITEQ.ERP.Api
```

Health: [http://localhost:5050/api/health](http://localhost:5050/api/health)

**WPF desktop:**

```powershell
dotnet run --project src\ITEQ.ERP.Desktop
```

Shows the **ITEQ ERP V3** startup screen with PostgreSQL connection placeholders.

## Build a Windows workstation installer

From a Windows build machine with the full source tree and .NET 8 SDK:

```powershell
.\packaging\test-workstation-package-readiness.ps1 -RequireWindows
.\packaging\build-workstation-package.ps1
```

The generated ZIP is written to `dist\`. Copy it to the workstation, extract it, and run:

```powershell
.\scripts\install-workstation.ps1 -InstallScope Machine -ApiBaseUrl "http://YOUR-SERVER:5050"
```

See [packaging/README.md](packaging/README.md) for current-user installs, self-contained packages, and uninstall commands.

## Logging

- API logs: `logs/ITEQ.ERP.Api-*.log` (rolling daily)
- Console output in development

## Full build plan

See [docs/README.md](docs/README.md) for Stages 1–11.

## Stage 2 next

QuickBooks POS 2008-style shell: main window, menus, module buttons, sidebar, status bar, shortcuts, grids, receipt preview, printer/scanner hooks.
