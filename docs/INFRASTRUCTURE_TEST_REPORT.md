# Infrastructure Test Report

Inspection date: 2026-12-08. Results below distinguish checks actually run from checks blocked by missing system software. No Docker containers, database migrations, or application server startup are claimed as successful.

## Machine and Repository

- Operating system: Windows 11 Home Single Language, 64-bit, build `10.0.26300` — **PASS**
- Available RAM: 7.3 GB; workspace drive free space: 60.8 GB — **PASS**, with a resource warning for Docker/Elasticsearch
- Repository branch/revision at inspection: `main`, `98aae0b1df3f44e58c865f046125e92efaf9f00a` — **PASS**
- Git `2.55.0.windows.1` — **PASS**
- Required source files and development Compose configuration inspected — **PASS**
- Required ports `3000`, `4200`, `5432`, `5540`, `6379`, `7233`, `8080`, and `8085` were free at inspection — **PASS**

## Setup Changes and Checks

- User-local Node `22.23.4` installed and official SHA-256 verified — **PASS**
- Corepack invoked the repository-pinned pnpm `10.6.1` from the repository — **PASS**
- Local `.env` generated from `.env.example`; required local URLs and non-empty generated secrets checked without displaying secrets — **PASS**
- Parsed `.env` with the installed `dotenv` package; database, Redis, Temporal, app URLs, local storage, development registration, secret length, and blank AI key checks — **PASS**
- `.env` remains ignored by Git; local uploads directory is created and ignored — **PASS**
- Edited `docker-compose.dev.yaml` parsed and passed Prettier formatting — **PASS**
- PowerShell setup script syntax and all five documentation files passed parser/format checks — **PASS**
- `pnpm install --frozen-lockfile` with Node `22.23.4` / pnpm `10.6.1`, lockfile unchanged — **PASS**; Prisma Client `6.5.0` generated during postinstall
- Native-package smoke test: Prisma Client, SWC, esbuild, Sharp, bcrypt, and Temporal worker loaded — **PASS**; optional `canvas` peer binding is absent because pnpm blocked its install script (no direct app-source imports found)

## Docker and Application Checks

- Docker CLI/Desktop — **BLOCKED**; neither is installed or on PATH
- Docker Compose config, container startup/health, service network connectivity, restart, and volume persistence — **BLOCKED** until Docker Desktop is installed and running
- WSL2 — **BLOCKED**; WSL is not installed
- PostgreSQL connection, Prisma client generation/schema push, tables, Redis PING, and Temporal health — **BLOCKED** because the services are not running
- Local upload write/read — directory creation passed; application read/write — **BLOCKED** until the app runs
- Frontend/backend/orchestrator hot reload and local HTTP access — **BLOCKED** until dependencies and services are started
- Paid AI/social/OAuth integration tests — **NOT CONFIGURED BY DESIGN**; provider credentials and approvals are intentionally absent

## Current Outcome

Environment bootstrap and safe local configuration are prepared, but Phase 2 success criteria are not met yet. Docker Desktop/WSL2 installation is the controlling blocker; after it is available, follow [LOCAL_SETUP.md](LOCAL_SETUP.md) and rerun the blocked checks above. The app cannot yet be truthfully reported as accessible at localhost.
