# Local Development Setup

This guide runs the checked-out Postiz source on Windows and uses the repository's development Compose stack for PostgreSQL, Redis, and Temporal. No paid services or cloud credentials are needed for local login, drafting, scheduling, and media uploads. Publishing to social networks and AI features require credentials from those providers and remain unavailable until configured.

## Verified Repository Baseline

- Branch and source revision inspected: `main`, `98aae0b1df3f44e58c865f046125e92efaf9f00a`.
- Required Node.js: `22.23.4` (`package.json` `engines.node`).
- Required pnpm: `10.6.1` (`package.json` `packageManager`), invoked through Corepack.
- Git: `2.x` is sufficient; this machine has Git `2.55.0.windows.1`.
- Docker Desktop with the WSL 2 backend and Docker Compose v2 are required by `docker-compose.dev.yaml`. The repository does not pin Docker Desktop or WSL versions.
- The checked machine is Windows 11 Home, PowerShell `5.1`, 7.3 GB visible RAM, and 60.8 GB free on the workspace drive at inspection. Docker Desktop is not installed and WSL is not installed. Docker's default data disk should be moved to the workspace drive; 7.3 GB RAM may cause resource pressure.

## Install User-Local Node

Run from PowerShell. This installs the repository's exact Node release under your user profile, verifies the official checksum, and does not change system-wide PATH or require elevation.

```powershell
$toolRoot = Join-Path $env:LOCALAPPDATA 'PostizDev'
$archive = Join-Path $toolRoot 'node-v22.23.4-win-x64.zip'
New-Item -ItemType Directory -Path $toolRoot -Force | Out-Null
Invoke-WebRequest 'https://nodejs.org/dist/v22.23.4/node-v22.23.4-win-x64.zip' -OutFile $archive
Invoke-WebRequest 'https://nodejs.org/dist/v22.23.4/SHASUMS256.txt' -OutFile (Join-Path $toolRoot 'SHASUMS256.txt')
$line = Select-String -Path (Join-Path $toolRoot 'SHASUMS256.txt') -Pattern 'node-v22\.23\.4-win-x64\.zip' | Select-Object -First 1
$expected = ($line.Line -split '\s+')[0]
$actual = (Get-FileHash -Algorithm SHA256 $archive).Hash.ToLowerInvariant()
if ($actual -ne $expected) { throw 'Node archive checksum mismatch.' }
Expand-Archive $archive -DestinationPath $toolRoot -Force
$nodePath = Join-Path $toolRoot 'node-v22.23.4-win-x64'
$shimPath = Join-Path $toolRoot 'bin'
New-Item -ItemType Directory -Path $shimPath -Force | Out-Null
& (Join-Path $nodePath 'corepack.cmd') enable --install-directory $shimPath
$env:PATH = "$shimPath;$nodePath;$env:PATH"
node --version
corepack pnpm --version
pnpm --version
```

Expected versions are `v22.23.4` and `10.6.1`. Repeat the PATH line in each new terminal, or add both user-local directories to your user PATH if desired. The pnpm shim is needed because repository lifecycle scripts invoke `pnpm` directly.

## Install Docker Desktop

Install the current stable Docker Desktop for Windows and select its WSL 2 backend. On Windows Home, WSL 2 is required. Installing WSL and Docker Desktop changes system components, needs administrator approval, and may require a reboot; no privileged installation has been performed as part of this setup. Use Docker Desktop Settings to put its disk image on a drive with sufficient free space.

After installation, open Docker Desktop and verify:

```powershell
docker --version
docker compose version
docker info
wsl --status
```

## Configure and Start

From the repository root (`postiz-app`):

```powershell
.\scripts\setup-local.ps1
corepack pnpm install --frozen-lockfile
docker compose -f docker-compose.dev.yaml config -q
docker compose -f docker-compose.dev.yaml up -d
docker compose -f docker-compose.dev.yaml ps
```

`scripts/setup-local.ps1` copies `.env.example` to ignored `.env`, sets local service URLs and local file storage, generates fresh JWT and token-encryption secrets, and creates the ignored `uploads` directory. It refuses to overwrite an existing `.env`. Keep `.env` local; never add secrets to Git.

Wait for PostgreSQL, Redis, and Temporal to become ready, then initialize the isolated development database without resetting it:

```powershell
corepack pnpm run prisma-generate
corepack pnpm run prisma-db-push
docker compose -f docker-compose.dev.yaml exec postiz-postgres psql -U postiz-local -d postiz-db-local -c '\dt'
```

Run the editable frontend, backend, and orchestrator from source in development/watch mode:

```powershell
corepack pnpm run --filter ./apps/backend --filter ./apps/frontend --filter ./apps/orchestrator --parallel dev
```

Open [http://localhost:4200](http://localhost:4200) and create a local account. With no email provider configured, local registration is automatically activated. The first account becomes the organization owner.

## Stop and Restart

Stop services while preserving containers and data:

```powershell
docker compose -f docker-compose.dev.yaml stop
```

Start them again:

```powershell
docker compose -f docker-compose.dev.yaml start
```

`docker compose ... down` removes the containers and network but leaves named volumes. Never use `down -v` for normal shutdown: it deletes local database and service data.
