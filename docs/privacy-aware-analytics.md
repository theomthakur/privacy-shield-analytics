# Privacy-Aware Analytics Pipeline

## Objective

Build a product analytics platform that supports product decision-making while minimizing personal data exposure.

## Architecture

1. Application ingest boundary (Rails):
- Product code emits events to `PrivacyAnalytics::IngestEvent`.
- Identity is converted to a pseudonymous `subject_token` using HMAC.
- Only allowlisted event properties are stored.

2. Raw event store (OLTP DB):
- `analytics_events` stores short-lived, queryable event data.
- `expires_at` controls retention and hard deletion.

3. Governance workflows:
- `analytics_export_requests` drives per-subject data export.
- `analytics_deletion_requests` drives deletion propagation.

4. Warehouse boundary:
- ETL jobs copy allowed raw data to warehouse staging tables.
- Deletion markers emitted by app layer trigger warehouse deletes by `subject_token`.

5. Aggregate layer:
- `analytics_daily_rollups` contains event-level aggregate metrics safe for longer retention.

## Data minimization design

- Never store plaintext email, phone, or full name in analytics tables.
- Keep a strict properties allowlist.
- For diagnostic logs, redact known sensitive keys before writing logs.
- Keep separate encryption and access boundaries:
  - application DB credentials for operational analytics
  - warehouse credentials for BI/reporting

## Deletion propagation pattern

1. User requests deletion.
2. App creates `analytics_deletion_requests` row.
3. Deletion worker deletes matching rows in operational tables.
4. Worker emits warehouse delete marker keyed by `subject_token`.
5. Warehouse consumer executes deletes against event fact tables.
6. Request moves to `completed` with deletion report and timestamps.

Implemented components:

- Analytics::DeletionRequestsController#create creates the request and enqueues ProcessDeletionRequestJob.
- PrivacyAnalytics::DeleteSubjectData removes operational rows and emits AnalyticsWarehouseDeletionMarker.
- PrivacyAnalytics::ProcessWarehouseDeletionMarkers processes pending markers for warehouse delete execution.

## Export workflow pattern

1. User requests export.
2. App creates `analytics_export_requests` row.
3. Worker fetches all subject rows still within retention.
4. Worker serializes payload and stores to secure location.
5. Request moves to `completed` with location pointer.

Implemented components:

- Analytics::ExportRequestsController#create creates the request and enqueues ProcessExportRequestJob.
- PrivacyAnalytics::ExportSubjectData generates subject payload JSON and stores a path pointer.
- Analytics::ExportRequestsController#show returns workflow status and result location.

## API surface

- POST /analytics/events
- POST /analytics/export_requests
- GET /analytics/export_requests/:id
- POST /analytics/deletion_requests
- GET /analytics/deletion_requests/:id
- GET /analytics/rollups?start_date=YYYY-MM-DD&end_date=YYYY-MM-DD

## End-to-end local run sequence

1. POST /analytics/events to ingest pseudonymous event data.
2. POST /analytics/export_requests for data export and poll until completed.
3. POST /analytics/deletion_requests for subject deletion and poll until completed.
4. Run warehouse marker consumer until marker status is completed.
5. Run daily rollup generation and query rollups endpoint.

## Retention policy example

- Raw events: 90 days (hard delete after `expires_at`).
- Governance request logs: 1 year.
- Daily rollups: 2 years or business policy-defined duration.

## Threat and failure considerations

- HMAC key rotation needs versioning support (e.g., `token_version` column).
- Replay or duplicate events: add event UUID idempotency key if needed.
- Warehouse delete lag: monitor SLA from request to warehouse completion.
- Access governance: isolate analyst role from identity resolution services.

## Suggested next production hardening

1. Add event schema validation (JSON schema or dry-validation).
2. Add background jobs with retries and dead-letter handling.
3. Add audit logs with redaction middleware.
4. Add encryption-at-rest and key management review.
5. Add test suite for retention and deletion correctness.
