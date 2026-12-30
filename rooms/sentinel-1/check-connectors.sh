python3 - <<'P'
import csv, sys
def no(t): print(t); sys.exit(1)
try: rows = {r["Number"].strip(): (r["Connector"] or "").strip().lower() for r in csv.DictReader(open("/home/student/connectors.csv")) if r.get("Number")}
except (OSError, KeyError): no("~/connectors.csv has to keep its first line: Number,Situation,Connector")
want = {'1': ('windows security events via ama', 'the table says it, and it has its own agent.'), '2': ('windows forwarded events', 'they come through a collector.'), '3': ('cef via ama', 'the format has its own table, with a column for each thing.'), '4': ('syslog via ama', 'it is text, from a Linux.'), '5': ('azure activity', 'it is about Azure itself.'), '6': ('threat intelligence - taxii', 'the name of the server is in the name of the connector.'), '7': ('logs ingestion api', 'nobody has made a connector for your program.')}
empty = [n for n in want if not rows.get(n)]
if empty: no(f"The line {empty[0]} is empty.")
wrong = [n for n, (a, why) in want.items() if rows[n] != a]
if wrong: no(f"{len(wrong)} of {len(want)} are not right. Begin with the line {wrong[0]}: {want[wrong[0]][1]}")
print("All of them are right.")
P
