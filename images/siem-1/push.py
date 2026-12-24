import json, sys, time, urllib.request
for s in json.load(open(sys.argv[1])):
    for i in range(0, len(s["values"]), 1000):
        data = json.dumps({"streams": [{"stream": s["stream"], "values": s["values"][i:i + 1000]}]}).encode()
        for _ in range(100):
            try: urllib.request.urlopen(urllib.request.Request("http://localhost:3100/loki/api/v1/push", data, {"Content-Type": "application/json"}), timeout=5); break
            except Exception as e: last = e; time.sleep(.3)
        else: sys.exit(f"Loki does not accept the records: {last}")
open("/run/lab/pushed", "w").close()
