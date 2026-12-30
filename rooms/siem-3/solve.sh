cd ~
export LAST=$(siem GET '/logs-*/_search' last.json) DOOR=$(siem GET '/door/_search?size=2000') DC=$(siem GET '/logs-dc/_search?size=2000')
echo "clock=60"
python3 - <<'P'
import datetime as dt, json, os
get = lambda k: json.loads(os.environ[k])
b = get("LAST")["aggregations"]["machines"]["buckets"]; print("silent=" + min(b, key=lambda x: x["last"]["value"])["key"])
door = [h["_source"] for h in get("DOOR")["hits"]["hits"]]; print("odd=" + str(sum(" user=" not in d["message"] for d in door)))
into = next(d for d in door if "login-ok" in d["message"] and "from=198.51.100." in d["message"]); who = into["message"].split("user=")[1].split()[0]; print("thief=" + who)
at = lambda s: dt.datetime.strptime(s, "%Y-%m-%dT%H:%M:%SZ")
dc = [h["_source"] for h in get("DC")["hits"]["hits"]]
print("did=" + next(d["event"]["action"] for d in dc if d["user"]["name"] == who and 0 < (at(d["@timestamp"]) - at(into["received"])).total_seconds() < 900))
P
