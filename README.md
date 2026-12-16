# HR Workforce Application

React (Material UI) frontend, Laravel JSON API, and PostgreSQL. The first-version runtime is **Docker Compose only** — you do not need PHP or Postgres installed on the host.

## Quick start (Docker)

From the repository root:

```bash
docker compose up --build
```

Wait until all services are healthy (the API runs migrations and seed data on first boot).

| Service    | URL |
| ---------- | --- |
| Frontend   | http://localhost:3000 |
| Laravel API | http://localhost:8000/api |
| Health check | http://localhost:8000/api/health |
| Postgres   | Internal to Compose only (`hrapp` / `password`, database `hr_app`) |

### Default login

- **Username:** `admin`
- **Password:** `admin123`

Optional supervisor account: `supervisor` / `supervisor123` (scoped to Site C).

## Compose services

- **frontend** — React app served by Nginx (port 3000 → container 80)
- **api** — Laravel API with Sanctum token auth (listens on host port **8000**)
- **postgres** — PostgreSQL 16 with persistent volume `pgdata` (host port **5432**)

On Linux, `api` and `postgres` use `network_mode: host` so the API can reach the database reliably. Stop any other service bound to port 5432 before starting Compose.

Environment variable for the frontend build:

- `REACT_APP_API_BASE_URL` — defaults to `http://localhost:8000/api` so the browser talks to the API on the host-mapped port.

## API overview

- `POST /api/login`, `POST /api/register`, `POST /api/logout`, `GET /api/me`
- `GET /api/dashboard`, `/api/sites`, `/api/employees`, `/api/shift-types`, `/api/crews`, `/api/rotation-patterns`
- `GET /api/roster?from=&to=`, `GET /api/transport?date=`
- `GET /api/exports/roster?from=&to=&format=pdf|xlsx`

Timezone: **Africa/Johannesburg**. Roster exports are capped at **92 days**.

## Legacy Spring Boot / MySQL

The previous factory demo backend under `backend/` is not part of the Compose stack. Factory modules and passkeys are planned for a later version.

## Stop

```bash
docker compose down
```

To remove the database volume as well: `docker compose down -v`.