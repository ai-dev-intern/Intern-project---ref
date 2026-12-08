# Troubleshooting

## Docker or WSL Is Missing

Install Docker Desktop for Windows with its WSL 2 backend, then reboot if requested and start Docker Desktop. Verify `docker info` succeeds and `wsl --status` reports a working WSL 2 installation. Installing either component changes system configuration and requires administrator approval.

## Docker Runs Out of Memory or Disk

The inspected machine has 7.3 GB RAM and only 13.0 GB free on `C:`. Temporal's Elasticsearch adds memory and disk load. Move Docker Desktop's disk image to the drive with adequate free space and close memory-heavy applications. If Docker cannot start Elasticsearch reliably, use a machine with at least 8 GB RAM (16 GB recommended for the full development stack).

## A Port Is Already in Use

Check listeners with:

```powershell
Get-NetTCPConnection -State Listen | Where-Object LocalPort -in 3000,4200,5432,5540,6379,7233,8080,8085
```

Stop the conflicting local service or coordinate a port change across Compose and `.env`. Do not publish these services on `0.0.0.0`.

## PostgreSQL Is Not Ready

```powershell
docker compose -f docker-compose.dev.yaml ps
docker compose -f docker-compose.dev.yaml logs postiz-postgres
docker compose -f docker-compose.dev.yaml exec postiz-postgres pg_isready -U postiz-local -d postiz-db-local
```

Check that `DATABASE_URL` matches the Compose user, password, database, and localhost port. Do not run `prisma-reset` or `down -v`; those can destroy data.

## Redis or Temporal Is Not Ready

```powershell
docker compose -f docker-compose.dev.yaml logs postiz-redis temporal temporal-postgresql temporal-elasticsearch
docker compose -f docker-compose.dev.yaml exec postiz-redis redis-cli ping
docker compose -f docker-compose.dev.yaml exec temporal-admin-tools tctl --address temporal:7233 cluster health
```

Redis should return `PONG`. Check that Temporal PostgreSQL is healthy and Elasticsearch has finished starting before retrying Temporal health.

## Prisma Cannot Connect

Start the Compose services, confirm `.env` exists, then run `corepack pnpm run prisma-generate` and `corepack pnpm run prisma-db-push` from the repository root. The database URL targets the isolated local `postiz-db-local` database. Do not use Prisma reset commands.

## Node or pnpm Version Is Wrong

In each new PowerShell terminal, add the user-local Node directory to PATH:

```powershell
$env:PATH = "$env:LOCALAPPDATA\PostizDev\node-v22.23.4-win-x64;$env:PATH"
$env:PATH = "$env:LOCALAPPDATA\PostizDev\bin;$env:PATH"
node --version
corepack pnpm --version
pnpm --version
```

Expected versions: Node `v22.23.4`, pnpm `10.6.1`. Run commands from `postiz-app` so Corepack reads its `packageManager` pin.

## Social or AI Feature Is Unavailable

Local login, drafting, scheduling infrastructure, and uploads do not need paid credentials. Publishing requires each platform's own developer app/OAuth setup; AI tools need a supported model provider key. Keep these features unconfigured until the team obtains legitimate credentials and follows that provider's approval process.
