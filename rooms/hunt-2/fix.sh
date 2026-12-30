cd /home/student
one() { kql --json "$1" | python3 -c 'import json,sys; print(list(json.load(sys.stdin)["rows"][0].values())[0])'; }
IP=$(one 'let good = ThreatIntelIndicators | summarize arg_max(TimeGenerated, *) by Id | where IsActive == true and ValidUntil > now(); DeviceNetworkEvents | join kind=inner good on $left.RemoteIP == $right.ObservableValue | distinct RemoteIP')
cat > job.yaml <<Q
name: Old visits
lookbackDays: 400
destinationTable: OldVisits_KQL_CL
query: |
  ProxyTraffic_CL
  | where RemoteIP == "$IP"
Q
cat > summary.yaml <<'Q'
name: Bytes out
binSize: 1440
destinationTable: BytesOut_CL
query: |
  ProxyTraffic_CL
  | summarize Sent = sum(SentBytes), Visits = count() by DeviceName, Url
Q
runuser -u student -- lake job job.yaml; runuser -u student -- lake summary summary.yaml
blast lt-leo | grep -B1 'hugo-adm' | head -2 | sed -n '1s/.*--> //p' | sed 's/$/ -> hugo-adm/' > cut.txt
cat cut.txt
