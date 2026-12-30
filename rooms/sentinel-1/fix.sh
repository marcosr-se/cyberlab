cd /home/student
cat > roles.csv <<'Q'
person,role,scope
Nina,Microsoft Sentinel Contributor,rg-soc
Vera,Microsoft Sentinel Responder,rg-soc
Vera,Microsoft Sentinel Playbook Operator,rg-soc
Tom,Microsoft Sentinel Reader,rg-soc
Mia,Logic App Contributor,rg-soc
Q
python3 - <<'P'
import csv, json
r = list(csv.reader(open("connectors.csv")))
with open("connectors.csv", "w", newline="") as o: csv.writer(o).writerows([r[0]] + [x[:2] + [y] for x, y in zip(r[1:], ['Windows Security Events via AMA', 'Windows Forwarded Events', 'CEF via AMA', 'Syslog via AMA', 'Azure Activity', 'Threat Intelligence - TAXII', 'Logs Ingestion API'])])
r = json.load(open("windows-rule.json")); r["properties"]["dataSources"]["windowsEventLogs"][0]["xPathQueries"] = ["Security!*[System[(EventID=4624 or EventID=4625 or EventID=4688 or EventID=4697 or EventID=4720 or EventID=4732 or EventID=1102)]]"]
json.dump(r, open("windows-rule.json", "w"), indent=2)
r = json.load(open("linux-rule.json")); r["properties"]["dataSources"]["syslog"][1]["facilityNames"] = ["auth", "authpriv"]
r["properties"]["dataFlows"][1]["transformKql"] = 'source | where ProcessName !contains "CEF" and SyslogMessage !contains "CEF:0"'
json.dump(r, open("linux-rule.json", "w"), indent=2)
json.dump({"SecurityEvent": {"tier": "analytics", "analyticsDays": 90, "totalDays": 365}, "Syslog": {"tier": "analytics", "analyticsDays": 90, "totalDays": 90}, "SigninLogs": {"tier": "analytics", "analyticsDays": 90, "totalDays": 365}, "DeviceProcessEvents": {"tier": "analytics", "analyticsDays": 90, "totalDays": 90}, "ProxyTraffic_CL": {"tier": "lake", "totalDays": 730}}, open("tables.json", "w"), indent=2)
P
dcr-try windows-rule.json; dcr-try linux-rule.json
