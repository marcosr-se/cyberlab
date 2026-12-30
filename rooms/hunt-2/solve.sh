cd ~
one() { kql --json "$1" | python3 -c 'import json,sys; r=json.load(sys.stdin)["rows"]; print(list(r[0].values())[0] if len(r)==1 else r)'; }
G='let good = ThreatIntelIndicators | summarize arg_max(TimeGenerated, *) by Id | where IsActive == true and ValidUntil > now(); DeviceNetworkEvents | join kind=inner good on $left.RemoteIP == $right.ObservableValue'
echo "table=DeviceRegistryEvents"
echo "ti=$(one "$G | distinct DeviceName")"
T=$(mktemp -d)
printf 'name: Old\nlookbackDays: 400\ndestinationTable: Try_KQL_CL\nquery: ProxyTraffic_CL | where RemoteIP == "%s"\n' "$(one "$G | distinct RemoteIP")" > $T/j.yaml; lake job $T/j.yaml > /dev/null
echo "first=$(one 'Try_KQL_CL | summarize min(TimeGenerated)' | cut -c1-10)"
printf 'name: S\nbinSize: 1440\ndestinationTable: Try_CL\nquery: ProxyTraffic_CL | summarize Sent = sum(SentBytes) by DeviceName, Url\n' > $T/s.yaml; lake summary $T/s.yaml > /dev/null
echo "leak=$(one 'Try_CL | summarize Total = sum(Sent) by DeviceName | top 1 by Total')"
echo "beacon=$(python3 notebook.py | sed -n 2p | sed 's/.*-> //')"
echo "bookmark=bookmark"
