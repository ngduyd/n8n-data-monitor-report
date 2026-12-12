# 90-second demo (no personal data)
1. Show README + workflow map.
2. Import `workflows/data-monitor-report.demo.json` in n8n.
3. Post `feed-run-1.json` -> 2 new items.
4. Post `feed-run-2.json` -> only 1 new item, 2 duplicates filtered (idempotent).
5. Explain production version: Schedule + HTTP source + Sheets/Slack/Gmail + dead-letter handler.
