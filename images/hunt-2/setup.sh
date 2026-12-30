#!/bin/bash
# gen.py invents more than a year, and prints the answers. The student can write new tables; /run/lab keeps what the checks need.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py /srv > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer ti "$(got ti)"
lab-answer first "$(got first)"
lab-answer leak "$(got leak)"
lab-answer beacon "$(got beacon)"
install -d -m 700 /run/lab; grep -E '^(live|choke|first|leak)=' "$A" > /run/lab/secret
rm -f "$A" /lab/gen.py; chmod -R a+rX /srv/tables /srv/lake /srv/graph.json; chown -R student:student /srv/tables
cat > $H/job.yaml <<'Q'
name: Old visits
lookbackDays: 30
destinationTable: OldVisits
query: |
  ProxyTraffic_CL
  | where RemoteIP == "THE ADDRESS"
Q
cat > $H/summary.yaml <<'Q'
name: Bytes out
binSize: 1
destinationTable: BytesOut_CL
query: |
  ProxyTraffic_CL
  | where TimeGenerated > ago(1h)
  | project TimeGenerated, DeviceName, Url, SentBytes
Q
cat > $H/notebook.py <<'Q'
"""How regular is each conversation? A person has no rhythm. A program has.

In the real one this runs in Spark, and it begins like this:
    from sentinel_lake.providers import MicrosoftSentinelProvider
    table = MicrosoftSentinelProvider(spark).read_table("ProxyTraffic_CL", "lantern-soc")
Here, the same table comes from a file."""
import json
from collections import defaultdict
from datetime import datetime, timedelta
from statistics import mean, pstdev

rows = [json.loads(line) for line in open("LAKE/ProxyTraffic_CL.jsonl")]
since = datetime(2027, 3, 10, 12) - timedelta(days=7)
visits = defaultdict(list)
for r in rows:
    when = datetime.strptime(r["TimeGenerated"], "%Y-%m-%dT%H:%M:%SZ")
    if when > since and r["Url"]:
        visits[r["DeviceName"], r["Url"]].append(when)

print("minutes  tremble  visits  who and where")
table = []
for (device, url), times in visits.items():
    gaps = [(b - a).total_seconds() / 60 for a, b in zip(times, times[1:])]
    if len(gaps) >= 20:
        table.append((pstdev(gaps) / mean(gaps), mean(gaps), len(times), f"{device} -> {url}"))
for tremble, minutes, many, who in sorted(table)[:12]:
    print(f"{minutes:7.1f}  {tremble:7.2f}  {many:6}  {who}")
Q
sed -i 's#LAKE/#/srv/lake/#' $H/notebook.py
cat > $H/cut.txt <<'Q'
# One step to take away. For example:  mia -> Everybody
Q
cat > $H/NOTES.txt <<'N'
In the quick place we have the last seven days. In the lake, 400: only the traffic of the proxy, in ProxyTraffic_CL.

THE HUNT       "Somebody was already inside before we had Sentinel."
THE GRAPH      Leo's laptop fell last week. What could they reach from there? Take away ONE step.
               Hugo needs his account hugo-adm in Domain Admins, and Domain Admins must manage the servers.
               But an account like that has no business in a server where half a team is administrator.
                                                                              Nina
N
chown -R student:student $H
