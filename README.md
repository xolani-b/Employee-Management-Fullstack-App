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
| Postgres   | On the Compose network as `postgres` (`hrapp` / `password`, database `hr_app`). Port 5432 is published for rare environments where container-to-container TCP is blocked; the API entrypoint falls back to `host.docker.internal` after `postgres` times out. |

### Default login

- **Username:** `admin`
- **Password:** `admin123`

Optional supervisor account: `supervisor` / `supervisor123` (scoped to Site C).

## Compose services

- **frontend** — React app served by Nginx (port 3000 → container 80)
- **api** — Laravel API with Sanctum token auth (port 8000 → container 8000); connects to Postgres at host `postgres`
- **postgres** — PostgreSQL 16 on the default Compose network (not published to the host)

All three services share the default Compose bridge network and reach each other by service name.

Environment variable for the frontend build:

- `REACT_APP_API_BASE_URL` — defaults to `/api`. Nginx in the frontend container proxies `/api` to the Laravel service, so login works on the same origin (including `http://localhost:3000` or your machine’s LAN IP on port 3000). For `npm start` outside Docker, set `REACT_APP_API_BASE_URL=http://localhost:8000/api`.

If login shows **“Failed to fetch”**, the browser could not reach the API: run `docker compose ps` and ensure **api** is healthy, then check http://localhost:8000/api/health in the browser.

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