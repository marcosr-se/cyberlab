#!/bin/bash
# gen.py invents the week, and prints the answers. The files of the student are the ones of a Sentinel that somebody switched on in a hurry.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py /srv > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer biggest "$(got biggest)"
lab-answer unseen "$(got unseen)"
lab-answer twice "$(got twice)"
rm -f "$A" /lab/gen.py; chmod -R a+rX /srv/tables /srv/events
cat > $H/roles.csv <<'Q'
person,role,scope
Nina,Owner,subscription
Vera,Microsoft Sentinel Contributor,subscription
Tom,Microsoft Sentinel Contributor,subscription
Mia,Owner,subscription
Q
cat > $H/windows-rule.json <<'Q'
{
  "kind": "Windows",
  "properties": {
    "dataSources": {
      "windowsEventLogs": [
        {
          "name": "security",
          "streams": ["Microsoft-SecurityEvent"],
          "xPathQueries": [
            "Security!*"
          ]
        }
      ]
    },
    "destinations": {
      "logAnalytics": [{ "name": "soc", "workspaceResourceId": "/subscriptions/…/workspaces/lantern-soc" }]
    },
    "dataFlows": [
      { "streams": ["Microsoft-SecurityEvent"], "destinations": ["soc"] }
    ]
  }
}
Q
cat > $H/linux-rule.json <<'Q'
{
  "kind": "Linux",
  "properties": {
    "dataSources": {
      "syslog": [
        {
          "name": "cef",
          "streams": ["Microsoft-CommonSecurityLog"],
          "facilityNames": ["local4", "auth"],
          "logLevels": ["*"]
        },
        {
          "name": "text",
          "streams": ["Microsoft-Syslog"],
          "facilityNames": ["*"],
          "logLevels": ["*"]
        }
      ]
    },
    "destinations": {
      "logAnalytics": [{ "name": "soc", "workspaceResourceId": "/subscriptions/…/workspaces/lantern-soc" }]
    },
    "dataFlows": [
      { "streams": ["Microsoft-CommonSecurityLog"], "destinations": ["soc"] },
      { "streams": ["Microsoft-Syslog"], "transformKql": "source", "destinations": ["soc"] }
    ]
  }
}
Q
cat > $H/tables.json <<'Q'
{
  "SecurityEvent":     { "tier": "analytics", "analyticsDays": 730, "totalDays": 730 },
  "Syslog":            { "tier": "analytics", "analyticsDays": 730, "totalDays": 730 },
  "SigninLogs":        { "tier": "analytics", "analyticsDays": 30,  "totalDays": 30 },
  "DeviceProcessEvents": { "tier": "xdr", "totalDays": 30 },
  "ProxyTraffic_CL":   { "tier": "analytics", "analyticsDays": 730, "totalDays": 730 }
}
Q
cat > $H/connectors.csv <<'Q'
Number,Source,Connector
1,"A Windows server in our cellar. We want the table SecurityEvent",
2,"The laptops that send their events to srv-collect",
3,"A firewall. Its lines begin with CEF:0",
4,"sshd and sudo of a Linux server",
5,"Who creates and deletes machines in all our subscriptions",
6,"A list of bad addresses that our sector shares, on a TAXII server",
7,"The shop, a program of our own. It writes JSON, and it can send it by HTTPS",
Q
cat > $H/NOTES.txt <<'N'
WHO DOES WHAT. Everything of Sentinel is in the resource group rg-soc.
  Nina   writes the rules and installs solutions
  Vera   works on the incidents, and starts playbooks by hand
  Tom    is the auditor. He only looks
  Mia    builds the playbooks. She does not look at incidents

WHAT WE NEED FROM WINDOWS
  4624 4625   somebody comes in, or does not
  4688        a program starts
  4697        a new service
  4720 4732   a new account, somebody enters a group
  1102        somebody has emptied the log

WHAT WE NEED FROM LINUX
  auth and authpriv, as text. The firewall and the VPN speak CEF, and they have their own table.
  The firewall uses local4. The VPN is old and can only use auth.

CONNECTORS (connectors.csv). Write one of these in each line:
  Windows Security Events via AMA, Windows Forwarded Events, Syslog via AMA, CEF via AMA,
  Azure Activity, Threat Intelligence - TAXII, Logs Ingestion API

HOW LONG
  SecurityEvent     rules every hour. Questions of the last 90 days. The law: one year
  SigninLogs        the same
  Syslog            rules every hour. Nothing older than 90 days
  DeviceProcessEvents   of Defender. We hunt in the last 90 days, and nothing older
  ProxyTraffic_CL   enormous. No rule asks it. We open it after an incident, up to two years back
                                                                              Nina
N
chown -R student:student $H
