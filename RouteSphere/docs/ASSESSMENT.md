# RouteSphere assessment implementation notes

| # | Assessment | Included baseline / evidence to capture |
|---|---|---|
| 01 | Logistics frontend | Responsive Next.js dispatcher dashboard, shipment table, login; capture dashboard and mobile layout. Additional driver/warehouse/customer-specific screens are future work. |
| 02 | Backend APIs | Express REST endpoints for shipments, fleet, drivers, assignment, tracking, POD and maintenance. Capture Swagger/API request-response examples. |
| 03 | Database | PostgreSQL schema with foreign keys, checks, unique constraints and tracking index. Assignment/POD use transactions. |
| 04 | Location & role security | JWT, role middleware, customer shipment visibility guard; extend driver-to-assigned-shipment filtering before production. |
| 05 | Python route optimization | FastAPI nearest-neighbour + haversine distance, capacity guard, time-window fields accepted but not optimally solved. |
| 06 | FastAPI tracking | Validated GPS ingestion, event-key deduplication, latest event projection, indicative ETA and fleet aggregate. In-memory state is demo-only. |
| 07 | Dispatch/event engine | Transactional row locking and uniqueness prevent duplicate assignment; explicit status enum. Delayed-event worker/retry queue remains an extension. |
| 08 | Integrations | Local mock notification outbox; maps and label provider boundaries documented. No real third-party provider claimed. |
| 09 | Docker stack | Compose for Next, Express, FastAPI, PostgreSQL, Redis with health checks and persistent DB volume. |
| 10 | Git collaboration | Git-ready structure; create branches, PRs, protected main and release tags in your own GitHub repository. |
| 11 | CI/CD | GitHub Actions tests API and Python. Add lint, image publishing and deployment secrets/steps for your hosting target. |
| 12 | Testing | Jest/Supertest smoke test and pytest success, duplicate, invalid coordinate and capacity tests. Add DB-backed concurrency and Playwright E2E tests. |
| 13 | API documentation | OpenAPI from FastAPI, endpoint reference and Postman collection. Express API docs are described in docs/API.md. |
| 14 | Deployment | Docker-ready local environment. HTTPS, domain, backups, monitoring and cloud deployment require your infrastructure and secrets. |
| 15 | Incident simulation | Failure-path tests and operational notes; perform and document live incident drills, RCA and regression tests as an assessment exercise. |

## Architecture decisions
Express owns business entities and PostgreSQL is the source of truth. FastAPI owns the bounded tracking/route computation responsibility; its current event projection is intentionally in-memory to keep the demo easy to run. A production version should persist raw GPS events, enforce tenant scoping, and publish durable outbox events. Redis is provisioned but no durable worker is claimed.

## State model
`created -> allocated -> picked_up -> in_transit -> out_for_delivery -> delivered`; `delayed` and `cancelled` are exception states. The API validates allowed status values. A stricter transition graph and audit table should be added before production.

## Reliability and security
- GPS event keys are unique in PostgreSQL; FastAPI also rejects duplicate keys within its process.
- Assignment locks shipment, driver and vehicle rows inside one transaction.
- Parameterized SQL and Zod validation protect API boundaries.
- JWT is short-lived (8h); implement refresh-token rotation/revocation for a production identity lifecycle.
- Mock notification sends are recorded locally; real provider calls need timeouts, bounded retries, webhook signature checks and idempotency.
- Do not expose GPS history to customers without shipment ownership checks and a retention policy.

## Suggested demonstration
1. Start compose and seed data.
2. Log in to the dashboard.
3. Use the API collection to create a shipment and inspect the list.
4. Assign a driver and vehicle; demonstrate capacity and unavailable-resource errors.
5. Submit GPS events, including a duplicate and an older event; latest projection must use event time.
6. Submit a route optimization request and exceed vehicle capacity to show validation.
7. Record proof of delivery and verify shipment status.
8. Run tests and show health endpoints.
