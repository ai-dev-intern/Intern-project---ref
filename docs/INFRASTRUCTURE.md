# Local Infrastructure

The source application runs on the Windows host for live editing and hot reload. The existing `docker-compose.dev.yaml` supplies its local dependencies; no prebuilt Postiz application image is used.

## Services

| Service                | Image/version from Compose                            | Host endpoint                                  | Data                                                  |
| ---------------------- | ----------------------------------------------------- | ---------------------------------------------- | ----------------------------------------------------- |
| Postiz PostgreSQL      | `postgres:17-alpine`                                  | `localhost:5432`                               | Named `postgres-volume`                               |
| Redis                  | `redis:7-alpine`                                      | `localhost:6379`                               | Named `redis-volume`, append-only enabled             |
| Temporal               | `temporalio/auto-setup:1.28.1`                        | `localhost:7233`                               | Uses its own PostgreSQL and Elasticsearch             |
| Temporal PostgreSQL    | `postgres:16`                                         | Internal Temporal network only                 | Named `temporal-postgresql-volume`                    |
| Temporal Elasticsearch | `elasticsearch:7.17.27`                               | Internal Temporal network only                 | Named `temporal-elasticsearch-volume`                 |
| Temporal UI            | `temporalio/ui:2.34.0`                                | [http://localhost:8080](http://localhost:8080) | No application data                                   |
| pgAdmin                | `dpage/pgadmin4:latest`                               | [http://localhost:8085](http://localhost:8085) | Credentials are local development defaults in Compose |
| RedisInsight           | `redis/redisinsight:latest`                           | [http://localhost:5540](http://localhost:5540) | Named `redisinsight`                                  |
| Temporal admin tools   | `temporalio/admin-tools:1.28.1-tctl-1.18.4-cli-1.4.1` | Internal Temporal network only                 | No application data                                   |

All published host ports in the development Compose file bind to `127.0.0.1`; they are not exposed to the LAN. PostgreSQL, Redis, and Temporal PostgreSQL have Compose health checks. Temporal UI is attached to the same internal network as Temporal.

## Application Endpoints

- Frontend: `http://localhost:4200`
- Backend: `http://localhost:3000`
- Internal backend URL: `http://localhost:3000`
- Temporal gRPC: `localhost:7233`
- PostgreSQL: `localhost:5432`, database `postiz-db-local`, user `postiz-local`
- Redis: `localhost:6379`

## Compose Operations

```powershell
docker compose -f docker-compose.dev.yaml up -d
docker compose -f docker-compose.dev.yaml ps
docker compose -f docker-compose.dev.yaml logs -f
docker compose -f docker-compose.dev.yaml stop
docker compose -f docker-compose.dev.yaml start
```

The Compose project creates named volumes and a private bridge network. `stop`, `start`, and `down` preserve named volumes. Avoid `docker compose down -v`, `docker volume prune`, or manually removing these volumes unless the team explicitly intends to erase local data. The main app database is separate from Temporal's internal database.
