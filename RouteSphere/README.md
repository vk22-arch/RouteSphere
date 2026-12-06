# RouteSphere — Fleet, Shipment, Dispatch & Real-Time Delivery Tracking

A runnable learning-project implementation aligned to the supplied RouteSphere assessment brief. It includes a Next.js dashboard, Express REST API, PostgreSQL schema, Redis, a FastAPI tracking/route service, Docker Compose, tests, OpenAPI docs, sample data, and CI.

> **Implementation boundary:** GPS is simulated; map/geocoding, notifications and shipping labels use local mock adapters. Route sequencing is a deterministic nearest-neighbour heuristic, not a commercial road-routing engine. Cloud deployment, real device feeds, live maps, SMS/email providers and production secrets must be configured separately.

## Prerequisites
- Docker Desktop (recommended) with Docker Compose
- Or Node.js 20+, Python 3.11+, PostgreSQL 16 and Redis 7 for manual development

## Run with Docker (recommended)
1. Extract the ZIP and open a terminal in the `RouteSphere` folder.
2. Copy `.env.example` to `.env` (defaults are for local development only).
3. Start the stack:
   ```bash
   docker compose up --build
   ```
4. Open:
   - Web dashboard: http://localhost:3000
   - Express API: http://localhost:4000/api/v1
   - API health: http://localhost:4000/health
   - FastAPI docs: http://localhost:8000/docs
   - FastAPI health: http://localhost:8000/health
5. Seed demo records:
   ```bash
   docker compose exec api npm run seed
   ```
   Then refresh the dashboard. Demo login: `admin@routesphere.local` / `RouteSphere123!`

Stop: `docker compose down`. To delete local database data too: `docker compose down -v`.

## Manual run
Start PostgreSQL and Redis, create a database named `routesphere`, and configure `api/.env` from `api/.env.example`.
```bash
cd api && npm install && npm run migrate && npm run seed && npm run dev
```
In another terminal:
```bash
cd tracking-service && python -m venv .venv
# Windows: .venv\Scripts\activate
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```
In another terminal:
```bash
cd web && npm install && npm run dev
```
Set `NEXT_PUBLIC_API_URL=http://localhost:4000/api/v1` in `web/.env.local`.

## Demo credentials and roles
Seeded users: `admin@routesphere.local` (admin), `dispatcher@routesphere.local` (dispatcher), `driver@routesphere.local` (driver), `customer@routesphere.local` (customer). Password for all demo accounts: `RouteSphere123!`. Change these immediately outside a local demo.

## Main workflows
- Dashboard: fleet, shipments, delivery statuses and recent activity.
- Shipments: create/list shipments, assign driver and vehicle, transition status.
- Tracking: ingest GPS events and view latest positions / ETA.
- Fleet: manage vehicles, drivers and maintenance records.
- Route service: submit stops and receive a heuristic stop order.
- Proof of delivery: record receiver, note and proof URL.
- Notifications: local notification outbox records.
- Analytics: fleet and shipment summaries from FastAPI.

## API quick start
Authenticate:
```bash
curl -X POST http://localhost:4000/api/v1/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"email":"admin@routesphere.local","password":"RouteSphere123!"}'
```
Use returned `token` as `Authorization: Bearer <token>`.
Endpoints include `/shipments`, `/drivers`, `/vehicles`, `/dispatch/assign`, `/tracking/events`, `/tracking/shipments/:id`, `/maintenance`, `/proof-of-delivery`, `/notifications`, `/analytics/summary`. API reference: `docs/API.md`; import `postman/RouteSphere.postman_collection.json`.

## Tests and quality
```bash
cd api && npm test
cd tracking-service && pytest
cd web && npm test
```
The GitHub Actions workflow runs API and Python service tests. Frontend includes a smoke test. Add Playwright/browser tests and load/security tests before production use.

## Architecture and data ownership
- **Next.js:** presentation and client-side data fetching.
- **Express:** authoritative business API, identity/RBAC, shipments, drivers, vehicles, assignments, POD and maintenance.
- **PostgreSQL:** system of record; schema and migration are under `api/db`.
- **FastAPI:** bounded tracking ingestion/projection, ETA and route optimization; in this starter it keeps tracking event state in-process for local demonstration. For production, persist events in PostgreSQL (or a dedicated event store) and use a durable queue.
- **Redis:** available for cache/queue integration; the starter includes connection configuration and health dependency, but no claim of a fully configured BullMQ worker.
- **Adapters:** mock maps, notification and label providers under `api/src/adapters`.

## Security and operational notes
JWT authentication, bcrypt password hashing, role checks, input validation, parameterized SQL, rate limiting, Helmet, CORS allowlist, request IDs, structured request logs, health endpoints and graceful shutdown are included. The sample JWT secret and demo credentials are development-only. Configure TLS at a reverse proxy, rotate secrets, restrict network access, add backups/restore drills, monitoring/alerts and durable job processing before deployment. Location history is sensitive; apply retention and access policies appropriate to your jurisdiction.

## Assessment coverage map
See `docs/ASSESSMENT.md` for a 15-assessment checklist, architecture decisions, known limitations and evidence to capture. This is a substantial runnable baseline, not a claim that a production deployment or external provider integration has been completed.
