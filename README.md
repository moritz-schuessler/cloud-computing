# Alarm-Monitor (Cloud-Computing Extension)

Cloud-Computing extension of the **Alarm-Monitor** bachelor-thesis project
([bachelor-thesis](https://github.com/moritz-schuessler/bachelor-thesis)):
a fire-brigade crew-tracking app (Next.js + NestJS + MQTT + BLE-Scanner),
packaged to run as a scalable cloud application.

**Repository:** [github.com/moritz-schuessler/cloud-computing](https://github.com/moritz-schuessler/cloud-computing)

## Project Goal

Turn the thesis prototype into a deployable, scalable cloud app for the Cloud-Computing bonus module (up to 10 points). The work is split into phases:

| Phase | Status | Content |
|-------|--------|---------|
| 0 | done | Architecture decisions (AWS/Terraform, Postgres, Mosquitto, ALB scaling) |
| 1 | done | Local base: Postgres migration, containerized apps, full-stack `docker-compose` |
| 2 | next | Terraform AWS core (Topf A) |
| 3 | planned | Extensions: Cloudflare, managed services, optional Pulumi (Topf B) |
| 4 | planned | Live IoT demo |
| 5 | planned | Presentation & submission |

## Architecture

| Service | Role |
|---------|------|
| **web** | Next.js frontend (static export → S3/CloudFront in production) |
| **backend** | NestJS API + MQTT consumer |
| **mqtt-broker** | Mosquitto message broker |
| **postgres** | Application database |
| **crew-scanner** | Go BLE scanner (optional, mock profile in Docker) |

---

## Quick Start (Docker — full stack)

The recommended way to run the complete application:

```bash
cp .env.example .env.local   # optional for local overrides; compose has defaults
docker compose up -d --build
docker compose exec backend pnpm --filter @alarm-monitor/backend db:seed
```

| URL | Service |
|-----|---------|
| [http://localhost:3000](http://localhost:3000) | Frontend |
| [http://localhost:3000/mock](http://localhost:3000/mock) | Mock "Leitstellen" UI |
| [http://localhost:3001/api/stations](http://localhost:3001/api/stations) | Backend API |

The backend runs `db:push` automatically on container start. Seeding is a one-time step.

Stop the stack:

```bash
docker compose down
```

### Optional: BLE scanner in Docker (mock mode)

```bash
docker compose --profile mock up -d scanner
```

Set `MOCK_BEACONS` in `.env.local` or pass it when starting compose.

---

## Local Development

For day-to-day development, run Postgres and Mosquitto in Docker and start backend + frontend locally with hot reload.

### 1. Install dependencies

```bash
pnpm i
cp .env.example .env.local
```

### 2. Start infrastructure

```bash
docker compose up -d postgres mqtt-broker
```

Or use the helper script (starts the same two services):

```bash
pnpm run mqtt:broker
```

### 3. Prepare the database

```bash
pnpm db:push
pnpm db:seed
```

> **Database Studio** — explore data with Drizzle Studio:
>
> ```bash
> pnpm db:studio
> ```

### 4. Start backend and frontend

```bash
pnpm dev
```

This runs NestJS on port `3001` and Next.js on port `3000`. API calls use `/api/*`; in dev, Next.js rewrites those requests to `BACKEND_URL`.

For Docker Compose or other split-origin setups, set `NEXT_PUBLIC_API_URL=http://localhost:3001` so the static frontend talks to the backend directly (CORS is enabled on the API).

### 5. BLE scanner (on the host)

Real BLE hardware (macOS/Linux with adapter):

```bash
pnpm ble:scan
```

Mock mode (no hardware):

```bash
cp .env.mock.example .env.mock
pnpm ble:mock
```

### Stop infrastructure

```bash
pnpm mqtt:broker:stop
```

---

## Environment Variables

Copy the example files and adjust as needed:

```bash
cp .env.example .env.local
cp .env.mock.example .env.mock   # only for mock scanner
```

### Application (`.env.local`)

| Variable | Description |
|----------|-------------|
| **WEB_URL** | URL where the Next.js frontend is served |
| **BACKEND_URL** | NestJS URL for Next.js dev rewrites (default `http://localhost:3001`) |
| **NEXT_PUBLIC_API_URL** | Optional browser-visible API base URL when frontend and backend run on different origins (e.g. Docker Compose web build) |
| **COOKIE_DOMAIN** | Cookie domain for auth |
| **AUTH_SECRET** | Secret for JWT/sessions |
| **DATABASE_URL** | Postgres connection string, e.g. `postgres://postgres:postgres@localhost:5432/alarm_monitor` |
| **MQTT_BROKER** | MQTT broker URL, e.g. `mqtt://localhost:1883` |
| **MQTT_BROKER_PORT** | MQTT port (default `1883`) |
| **MQTT_RADIO_ID** | Funkrufname — used as MQTT client ID and in topics |
| **DISTANCE_THRESHOLD** | Minimum beacon distance threshold |

### Docker Compose (optional overrides)

Used by `docker-compose.yml` when set in `.env.local` or the shell. Defaults are shown in parentheses.

| Variable | Description |
|----------|-------------|
| **POSTGRES_USER** | Postgres user (`postgres`) |
| **POSTGRES_PASSWORD** | Postgres password (`postgres`) |
| **POSTGRES_DB** | Database name (`alarm_monitor`) |
| **AUTH_SECRET** | Passed to the backend container |
| **MQTT_RADIO_ID** | Passed to the scanner container |
| **MOCK_BEACONS** | Comma-separated beacon UUIDs for the mock scanner |
| **MQTT_PORT** | Host port for MQTT (`1883`) |

Inside Docker, service hostnames differ from localhost (`postgres`, `mqtt-broker`, `backend`). The compose file sets `DATABASE_URL` and `MQTT_BROKER` for containers automatically.

### Mock scanner (`.env.mock`)

| Variable | Description |
|----------|-------------|
| **MOCK_SCANNER** | Enable mock mode (`true`/`false`) |
| **MOCK_BEACONS** | Comma-separated list of mock beacon UUIDs |
