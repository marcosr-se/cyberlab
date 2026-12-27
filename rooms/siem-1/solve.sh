L=http://localhost:3100/loki/api/v1; now=$(date +%s)
lines() { curl -s -G $L/query_range --data-urlencode "query=$1" --data-urlencode "start=$((now - 86400))" --data-urlencode "end=$now" --data-urlencode limit=500 | jq -r '.data.result[].values[][1]'; }
echo "gadget=$(curl -s "$L/label/job/values?start=$((now - 86400))" | jq -r '.data[]' | grep -vxE 'auth|web')"
echo "locked=$(lines '{job="auth"} |= "account-locked"' | grep -oE 'user=[a-z]+' | cut -d= -f2)"
echo "broken=$(lines '{job="web"} | logfmt | status="500"' | grep -oE 'page=[^ ]+' | cut -d= -f2 | sort -u)"
a=$(curl -s -G $L/query_range --data-urlencode 'query=sum by (ip) (count_over_time({job="auth"} |= "login-fail" | logfmt [5m]))' --data-urlencode "start=$((now - 86400))" --data-urlencode "end=$now" --data-urlencode step=120 | jq -r '.data.result[] | "\([.values[][1] | tonumber] | max) \(.metric.ip)"' | sort -n | tail -1 | cut -d' ' -f2)
echo "attacker=$a"
echo "host=$(curl -s -G $L/query_range --data-urlencode "query={job=\"auth\"} |= \"$a\"" --data-urlencode "start=$((now - 86400))" --data-urlencode "end=$now" | jq -r '.data.result[0].stream.host')"
echo "peak=$(lines "{job=\"auth\"} |= \"login-fail\" |= \"$a\"" | grep -oE 'user=[a-z]+' | cut -d= -f2 | sort -u)"
curl -s http://localhost/api/datasources/uid/loki/health >&2
# These are worked out from the lesson, not from the machine.
echo "send=ASTG"
echo "join=35"
