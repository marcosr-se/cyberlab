#!/bin/bash
# gen.py invents the hour and the map, and prints the answer.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py /srv > "$A"
lab-answer blind "$(sed -n 's/^blind=//p' "$A")"
rm -f "$A" /lab/gen.py; chmod -R a+rX /srv/tables /srv/events.jsonl
cat > $H/subscription.xml <<'Q'
<Subscription xmlns="http://schemas.microsoft.com/2006/03/windows/events/subscription">
  <SubscriptionId>Lantern-Laptops</SubscriptionId>
  <SubscriptionType>CollectorInitiated</SubscriptionType>
  <Description>What the laptops send to srv-collect</Description>
  <Enabled>true</Enabled>
  <Uri>http://schemas.microsoft.com/wbem/wsman/1/windows/EventLog</Uri>
  <ConfigurationMode>MinLatency</ConfigurationMode>
  <Query><![CDATA[
    <QueryList>
      <Query Id="0">
        <Select Path="System">*</Select>
      </Query>
    </QueryList>
  ]]></Query>
  <ReadExistingEvents>false</ReadExistingEvents>
  <TransportName>http</TransportName>
  <ContentFormat>RenderedText</ContentFormat>
  <LogFile>Application</LogFile>
  <AllowedSourceDomainComputers>O:NSG:NSD:(A;;GA;;;DC)(A;;GA;;;NS)</AllowedSourceDomainComputers>
</Subscription>
Q
cat > $H/pages.csv <<'Q'
Number,Situation,Page
1,"An email arrived at 60 people. Who opened it, and where is it now?",
2,"Somebody of Accounting sends card numbers to a private address",
3,"A person who leaves on Friday is downloading everything",
4,"A strange login from a country where nobody works",
5,"A database in Azure answers to the whole internet, and somebody is trying passwords",
6,"An app that people installed alone has permission to read all the files",
7,"The newspaper speaks of a new attack. Does it touch us?",
8,"The director wants to see the numbers of the month in one screen",
Q
cat > $H/buttons.csv <<'Q'
Number,Situation,Action
1,"Ada really was in Lisbon. The risk is false",
2,"It was not Ada. Somebody has her password",
3,"The email is bad, and it is in 60 mailboxes. If we are wrong, we want it back",
4,"A server of Azure does this each Monday, on purpose. The alert is not useful",
5,"The same laptop is in an incident of high severity, and nobody has told Leo in the night",
6,"A partner opens our documents from a private computer. They may read, and not download",
Q
cat > $H/NOTES.txt <<'N'
THE LAPTOPS   They send their events to srv-collect, and the agent of Azure reads them there.
              New laptops arrive each month: they have to begin alone, without a list.
              I need the logins that go well and the ones that do not, and the programs that start.
              They are saved in the log of forwarded events.

THE PAGES     pages.csv: write one of these in each line.
              Threat Explorer, Data loss prevention, Insider risk management, Risky users,
              Defender for Cloud, App governance, Threat analytics, Workbooks

THE BUTTONS   buttons.csv: write one of these in each line.
              Confirm compromised, Dismiss risk, Soft delete, Hard delete, Suppression rule,
              Email notification rule, Session policy
                                                                              Nina
N
chown -R student:student $H
