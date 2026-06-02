# infra — Shared Postgres + Redis

Docker Compose stack for **shared-infra**: one Postgres and one Redis instance used by multiple app repos (CarApp, inventory, etc.) on the same machine.

## Layout

```
infra/
├── docker-compose.yml
├── .env.example
└── postgres/docker-entrypoint-initdb.d/01-create-multiple-databases.sh
```

## Quick start

```bash
cp .env.example .env   # edit passwords and DB names
npm run up             # or: docker compose --env-file .env up -d
```

Creates Docker network **`shared-infra`** with:

| Service  | Host (from other compose files) | Default host port |
|----------|----------------------------------|-------------------|
| Postgres | `postgres:5432`                  | `5432`            |
| Redis    | `redis:6379`                     | `6379`            |

App compose files should declare an **external** network:

```yaml
networks:
  shared-infra:
    external: true
    name: shared-infra
```

## Multiple databases

Set `POSTGRES_MULTIPLE_DATABASES` in `.env` (comma-separated, e.g. `carapp,inventory`). The primary DB is still `POSTGRES_DB`. Extra DBs are created by the init script **only on first start** when the Postgres volume is empty. To add DBs later, `CREATE DATABASE` as superuser or recreate the volume (data loss).

## CarApp (and other apps)

Clone this repo next to your app (e.g. `startup/infra` and `startup/CarApp`), start infra once, then run the app stack. CarApp defaults to `INFRA_DIR=../infra` via `scripts/infra-compose.sh`.

Override path:

```bash
export INFRA_DIR=/path/to/infra
npm run infra:start   # from CarApp root
```

## Scripts

| Command | Action |
|---------|--------|
| `npm run up` | Start Postgres + Redis |
| `npm run down` | Stop stack |
| `npm run recreate:postgres` | Force-recreate Postgres container |
