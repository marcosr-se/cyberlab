#!/bin/bash
# OpenSearch, as the user www. The first time, it receives the records of the night.
as() { setpriv --reuid www --regid www --init-groups env HOME=/home/www OPENSEARCH_JAVA_OPTS="-Xms400m -Xmx400m -XX:TieredStopAtLevel=1" "$@"; }
(while true; do as /opt/opensearch/bin/opensearch >> /var/log/site/error.log 2>&1; sleep 1; done) &
U=http://localhost:9200
for _ in $(seq 200); do curl -s -f -m 2 -o /dev/null "$U/_cluster/health?wait_for_status=yellow&timeout=1s" && break; sleep 0.2; done
one='{"settings":{"number_of_replicas":0},"mappings":{"properties":{"@timestamp":{"type":"date"},"host":{"type":"keyword"},"event":{"properties":{"action":{"type":"keyword"}}},"user":{"properties":{"name":{"type":"keyword"}}},"source":{"properties":{"ip":{"type":"ip"}}}}}}'
for i in web mail files dc print; do curl -s -o /dev/null -X PUT -H 'Content-Type: application/json' -d "$one" $U/logs-$i; done
curl -s -o /dev/null -X PUT -H 'Content-Type: application/json' -d '{"settings":{"number_of_replicas":0}}' $U/door
curl -s -X POST -H 'Content-Type: application/x-ndjson' --data-binary @/run/lab/bulk "$U/_bulk?refresh=true&filter_path=errors" | grep -q '"errors":false' && touch /run/lab/loaded && rm -f /run/lab/bulk
wait
