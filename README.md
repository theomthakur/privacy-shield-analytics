# Privacy Shield Analytics

Privacy Shield Analytics is a Rails API application for privacy-aware product analytics. It ingests events with PII minimization, pseudonymizes subjects with HMAC tokens, enforces raw-data retention, and supports export, deletion, and warehouse propagation workflows while keeping long-lived reporting in aggregate form. The stack is Ruby 3.3, Rails 7.1 API mode, SQLite for local storage, Sidekiq + Redis for background jobs, and RSpec for tests.

## Overview

This is a runnable Rails API application implementing privacy-aware product analytics:

- PII minimization at ingest
- Pseudonymous subject tokenization (HMAC)
- Raw event retention enforcement
- Export and deletion workflows
- Deletion propagation markers for warehouse consumers
- Daily aggregate reporting
- Sidekiq + Redis background processing
- Idempotency controls for ingest and governance request creation

## Stack

- Ruby 3.3
- Rails 7.1 API mode
- SQLite (local)
- Sidekiq + Redis
- RSpec

## Quick start

1. Install dependencies

```bash
bundle install
```

2. Prepare database

```bash
bundle exec rails db:prepare
```

3. Start Redis (example)

```bash
brew services start redis
```

4. Start app and worker (two terminals)

```bash
bundle exec rails server -p 3000
bundle exec sidekiq -C config/sidekiq.yml
```

Alternative:

```bash
foreman start -f Procfile.dev
```

## End-to-end API flow

### 1) Ingest an event (idempotent)

Provide an Idempotency-Key header (or idempotency_key param).

```bash
curl -X POST http://localhost:3000/analytics/events \
	-H "Content-Type: application/json" \
	-H "Idempotency-Key: ingest-evt-001" \
	-d '{
		"identity_type":"user_id",
		"identity_value":"42",
		"event_name":"dashboard_viewed",
		"source":"web",
		"properties":{"page":"dashboard","feature":"insights","email":"never-stored@example.com"}
	}'
```

### 2) Request data export (idempotent)

```bash
curl -X POST http://localhost:3000/analytics/export_requests \
	-H "Content-Type: application/json" \
	-H "Idempotency-Key: export-req-001" \
	-d '{"subject_token":"<subject_token_from_ingest>"}'
```

### 3) Request deletion (idempotent)

```bash
curl -X POST http://localhost:3000/analytics/deletion_requests \
	-H "Content-Type: application/json" \
	-H "Idempotency-Key: delete-req-001" \
	-d '{"subject_token":"<subject_token_from_ingest>"}'
```

### 4) Poll request status

```bash
curl http://localhost:3000/analytics/export_requests/<id>
curl http://localhost:3000/analytics/deletion_requests/<id>
```

### 5) Query aggregate reporting

```bash
curl "http://localhost:3000/analytics/rollups?start_date=2026-04-01&end_date=2026-04-06"
```

## Idempotency behavior

- Event ingest deduplicates by (source, ingest_idempotency_key).
- Export requests deduplicate by request_idempotency_key.
- Deletion requests deduplicate by request_idempotency_key.
- Reusing a governance idempotency key with a different subject returns 409.

## Privacy controls

- Event properties are allowlisted.
- Subject identity is tokenized using HMAC.
- Raw data has TTL (expires_at) and is hard deleted by retention job.
- Deletion emits warehouse markers for downstream purge.

## Operational tasks

```bash
bundle exec rake privacy_analytics:enforce_retention
bundle exec rake privacy_analytics:generate_daily_rollups
bundle exec rake privacy_analytics:process_export_requests
bundle exec rake privacy_analytics:process_deletion_requests
bundle exec rake privacy_analytics:process_warehouse_deletion_markers
```

Run a local full pipeline smoke test:

```bash
bundle exec rake privacy_analytics:demo_e2e
```

## Testing

```bash
bundle exec rspec
```

## Important note

This repository is a technical implementation pattern for privacy-aware analytics engineering and not legal advice.
