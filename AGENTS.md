# AGENTS.md

## Cursor Cloud specific instructions

### Project overview

ITEQ ERP V3 is a native Windows ERP: **WPF desktop + ASP.NET Core API + PostgreSQL**, targeting
**.NET 8**. The solution `ITEQ.ERP.sln` references ~25 projects under `src/`, `tools/`, and
`tests/` (see `README.md`). The primary UI (`src/ITEQ.ERP.Desktop`) is WPF, which is
**Windows-only and cannot run on the Linux Cloud VM**; the Linux-runnable parts are the API
(`src/ITEQ.ERP.Api`), the CLI tools under `tools/`, and the xUnit tests under
`tests/ITEQ.ERP.Tests`.

### IMPORTANT: source tree is currently missing from the repository

As of this writing, the repository tracks **only** the solution/metadata and PowerShell scripts —
the actual source tree is **not committed** on any branch or anywhere in git history:

- Missing directories: `src/`, `tools/`, `tests/`, `database/`, `config/`, `docs/`.
- `dotnet restore ITEQ.ERP.sln` fails with `MSB3202 ... .csproj was not found` for all 25
  referenced projects.

Until the source code is pushed to the repository, the application **cannot be built, tested,
or run**. If a future session still sees no `src/` directory, the source has not yet been added —
ask the repository owner to commit/push it before attempting a build.

### Toolchain / how to build & run (once source is present)

- **SDK:** .NET 8 SDK is required and is installed on the VM (`dotnet --version` → `8.0.x`). This
  is a system dependency, not part of the codebase, so it is provided via the VM image, not the
  update script.
- **Restore/build:** `dotnet restore ITEQ.ERP.sln` then `dotnet build ITEQ.ERP.sln -c Release`.
  Note: building the whole solution on Linux will fail on the WPF `ITEQ.ERP.Desktop` project
  (Windows-only). On Linux, build/run the individual non-WPF projects instead, e.g.
  `dotnet build src/ITEQ.ERP.Api/ITEQ.ERP.Api.csproj`.
- **API (Linux-runnable):** `dotnet run --project src/ITEQ.ERP.Api` — listens on
  `http://0.0.0.0:5050`; health at `http://localhost:5050/api/health`. Requires PostgreSQL and a
  `config/appsettings.shared.json` (copy from the example and set the Postgres password — see
  `README.md`).
- **WPF desktop:** `dotnet run --project src/ITEQ.ERP.Desktop` — **Windows only**, not runnable
  on the Linux VM.
- **Tests:** `dotnet test tests/ITEQ.ERP.Tests/ITEQ.ERP.Tests.csproj -c Release`. Optional DB
  tests are gated behind `ITEQ_RUN_DB_TESTS=1` (see `run-stage7-tests.ps1`).
- **PostgreSQL:** not installed by default on the VM. The API and DB-backed tests need
  PostgreSQL 14+ and the schema under `database/migrations/` applied (see `README.md` and
  `database/README.md` once present).

### Build helper scripts

The root `*.ps1` scripts (`build.ps1`, `run-stage7-tests.ps1`, etc.) are PowerShell and assume a
Windows dev box; on Linux invoke the equivalent `dotnet` commands directly as above.
