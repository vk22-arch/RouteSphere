# RouteSphere API reference

Base URL: `http://localhost:4000/api/v1`. JSON requests. Authenticate with `POST /auth/login`, then send `Authorization: Bearer <token>`. Errors use `{ "error": { "message": "...", "requestId": "..." } }`.

| Method | Path | Roles | Purpose |
|---|---|---|---|
| POST | `/auth/login` | public | Issue JWT |
| GET | `/me` | authenticated | Current principal |
| GET | `/dashboard` | authenticated | KPI summary |
| GET/POST | `/shipments` | authenticated / admin, dispatcher, warehouse | List or create shipment |
| GET | `/shipments/:id` | authenticated | Shipment detail; customers limited to own email |
| PATCH | `/shipments/:id/status` | admin, dispatcher, driver, warehouse | Update status |
| GET/POST | `/drivers` | admin, dispatcher, warehouse / admin, dispatcher | Driver roster/create |
| GET/POST | `/vehicles` | admin, dispatcher, warehouse / admin, dispatcher | Fleet roster/create |
| POST | `/dispatch/assign` | admin, dispatcher | Transactional driver/vehicle assignment |
| POST | `/tracking/events` | admin, dispatcher, driver | Idempotent GPS event ingestion |
| GET | `/tracking/shipments/:id` | authenticated | Latest GPS event |
| POST | `/proof-of-delivery` | admin, dispatcher, driver | Record delivery proof |
| GET/POST | `/maintenance` | admin, dispatcher / admin, dispatcher | Maintenance records |
| GET/POST | `/notifications` and `/notifications/mock-send` | admin, dispatcher | Notification outbox and mock send |
| GET | `/analytics/summary` | admin, dispatcher | Shipment status aggregate |

FastAPI: `POST /events`, `GET /shipments/{id}/latest`, `GET /shipments/{id}/eta`, `POST /routes/optimize`, `GET /analytics/fleet`, `GET /health`. Interactive schema at `http://localhost:8000/docs`.
