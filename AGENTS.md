# AGENTS.md

## Cursor Cloud specific instructions

### Project overview

ITEQ ERP V3 is a native Windows ERP: **WPF desktop + ASP.NET Core API + PostgreSQL**, targeting
**.NET 8**. The solution `ITEQ.ERP.sln` references ~25 projects under `src/`, `tools/`, and
`tests/` (see `README.md`). The primary UI (`src/ITEQ.ERP.Desktop`) is WPF, which is
**Windows-only and cannot run on the Linux Cloud VM**. The Linux-runnable parts are the API
(`src/ITEQ.ERP.Api`), the CLI tools under `tools/`, and the xUnit tests under
`tests/ITEQ.ERP.Tests`.

### IMPORTANT: the source tree is currently missing from the repository

As of this writing the repository tracks **only** the solution/metadata and PowerShell scripts —
the actual source tree is **not committed** on any branch or anywhere in git history:

- Missing directories: `src/`, `tools/`, `tests/`, `database/`, `config/`, `docs/`.
- `dotnet restore ITEQ.ERP.sln` fails with `MSB3202 ... .csproj was not found` for every one of
  the ~25 referenced projects.

Until the source is pushed, the application **cannot be built, tested, or run**. If a future
session still sees no `src/` directory, the source has not yet been added — ask the repository
owner to commit/push it before attempting a build.

### Toolchain

- **.NET 8 SDK** is installed on the VM image (`dotnet --version` → `8.0.x`, on `PATH` via
  `/usr/local/bin/dotnet`). It is a system dependency provided by the VM/snapshot, not by the
  update script.
- **PostgreSQL** is **not** installed by default. The API and DB-backed tests need PostgreSQL
  14+ with the schema under `database/migrations/` applied (see `README.md` /
  `database/README.md` once present).
- The root `*.ps1` scripts (`build.ps1`, `run-stage7-tests.ps1`, etc.) are **PowerShell** and
  assume a Windows dev box; `pwsh` is not installed on the Linux VM. On Linux invoke the
  equivalent `dotnet` commands directly (below).

### How to build / test / run (once the source is present)

- **Restore:** `dotnet restore ITEQ.ERP.sln`.
- **Build:** `dotnet build ITEQ.ERP.sln -c Release`. Note: building the whole solution on Linux
  will fail on the WPF `ITEQ.ERP.Desktop` project (Windows-only). On Linux, build/run the
  individual non-WPF projects instead, e.g.
  `dotnet build src/ITEQ.ERP.Api/ITEQ.ERP.Api.csproj`.
- **API (Linux-runnable):** `dotnet run --project src/ITEQ.ERP.Api` — listens on
  `http://0.0.0.0:5050`; health at `http://localhost:5050/api/health`. Requires PostgreSQL and a
  `config/appsettings.shared.json` (copy from `config/appsettings.shared.example.json` and set
  the Postgres password — see `README.md`).
- **WPF desktop:** `dotnet run --project src/ITEQ.ERP.Desktop` — **Windows only**, not runnable
  on the Linux VM.
- **Tests:** `dotnet test tests/ITEQ.ERP.Tests/ITEQ.ERP.Tests.csproj -c Release`. Optional
  DB-backed tests are gated behind the env var `ITEQ_RUN_DB_TESTS=1` (see `run-stage7-tests.ps1`).
