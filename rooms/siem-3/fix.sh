set -e
cd /home/student
cat > door-pipeline.json <<'P'
{
  "description": "The gate of Vienna",
  "processors": [
    { "grok": { "field": "message", "patterns": [
      "%{TIMESTAMP_ISO8601:when} gate %{NOTSPACE:event.action} user=%{NOTSPACE:user.name} from=%{IP:source.ip}"
    ] } },
    { "date": { "field": "when", "formats": ["yyyy-MM-dd HH:mm:ss"], "timezone": "Europe/Vienna" } }
  ],
  "on_failure": [
    { "set": { "field": "tags", "value": "not-understood" } },
    { "set": { "field": "@timestamp", "value": "{{received}}" } }
  ]
}
P
sed -i 's/"ip":     { "type": "text" }/"ip":     { "type": "ip" }/' door-index.json
siem PUT /_ingest/pipeline/door door-pipeline.json
siem PUT /logs-door door-index.json
siem POST '/_reindex?refresh=true' reindex.json
lookup 'logs-*' 'source.ip:"198.51.100.0/24" AND event.action:login-ok'
