# n8n Data Monitor & Daily Report

n8n workflow that fetches data on a schedule, normalizes it, dedupes new items, sends alerts for important changes, and produces a summary report.

Portfolio/demo for Upwork jobs like data monitoring, scraping-to-report pipelines, price/lead alerts, and scheduled ops reporting.

## What this solves

Teams manually check sources (APIs, listings, forms, sheets) and miss new/changed items. Reports are late and inconsistent.

This workflow:
- runs on schedule (or webhook/manual in demo)
- fetches source data (HTTP Request)
- normalizes fields and generates `item_key` for dedup/idempotency
- detects new/changed items only
- alerts on important new items
- logs items and produces a daily summary
- captures failures in dead-letter + alert

## Demo

![Demo](docs/demo.gif)

## Workflow diagram

![Workflow diagram](docs/workflow-diagram.png)

## Workflow map

```text
Schedule Trigger
  -> Fetch Source (HTTP Request)
  -> Dedup & Detect New (Code, static data)
  -> Has New Items? (IF, new_count > 0)
     yes -> Alert (Slack) -> Append Log (Sheets)
     no  -> Append Log (Sheets)
  -> Build Summary (Code)
  -> Should Send Report? (IF, send_report)
     yes -> Send Daily Report (Slack)

Error Handler (separate workflow)
  Error Trigger -> Format -> Dead_Letters sheet + Slack alert
```

The demo workflow replaces Schedule/Fetch with a webhook and replaces the Slack/Sheets/report tail with webhook responses (`new_items` / `no_changes`).

`Build Summary (Code)` keeps a per-day counter (`date`, `runs`, `new_total`) in workflow static data. On runs at or after `REPORT_HOUR` (default `18`, UTC) it sets `send_report` once for that UTC day; `Should Send Report?` then sends the daily report to `#ops-alerts`. The report is sent at most once per UTC day.

## Repo contents

- `workflows/data-monitor-report.demo.json` — demo mode, no credentials (webhook + sample data + dedup)
- `workflows/data-monitor-report.json` — production template (Schedule + HTTP + Sheets/Slack/Gmail placeholders)
- `workflows/error-handler.json` / `error-handler.demo.json`
- `sample-data/feed-run-1.json`, `feed-run-2.json` — sample payloads showing dedup
- `scripts/demo.sh` — posts two runs
- `scripts/render-demo-video.sh` — renders demo mp4 (no personal data)

## Demo mode (no credentials)

```bash
docker run -it --rm --name n8n-demo -p 5678:5678 n8nio/n8n
```
Import `workflows/data-monitor-report.demo.json`, activate, then:
```bash
./scripts/demo.sh http://localhost:5678/webhook/data-monitor
```
Run 1 reports new items; run 2 shows duplicates filtered by `item_key`.

## Production setup

Import `workflows/data-monitor-report.json`, connect credentials in n8n UI:
- Google Sheets OAuth2 (state/log/dead-letter)
- Slack/Telegram (alerts/report)
- Gmail (optional daily report email)
- Any API credentials needed for your source

Set env vars:
- `MONITOR_SHEET_ID`
- `MONITOR_SOURCE_URL` (optional, source endpoint)
- `REPORT_HOUR` (optional, UTC hour of the daily report; default `18`)

> No credentials stored in repo.

## Why this is useful

- Idempotent: same item won't alert twice.
- Alert-now vs daily-summary pattern.
- Failure-safe: dead-letter log on errors.
- Easy to adapt to price monitoring, lead listings, job feeds, stock/availability checks.
