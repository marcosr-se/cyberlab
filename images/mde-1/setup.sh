#!/bin/bash
# gen.py invents a week, one sick computer and its investigation package, and prints the answers.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py /srv > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer dropped "$(got dropped)"
lab-answer task "$(got task)"
lab-answer reach "$(got reach)"
mkdir -p /var/lib/live; mv /srv/live/* /var/lib/live/; mv /srv/package $H/package
install -d -m 700 /run/lab; grep -E '^(sha|ip)=' "$A" > /run/lab/bad
rm -f "$A" /lab/gen.py; chmod -R a+rX /srv/tables /srv/mde; chown -R student:student /var/lib/live
cat > $H/groups.yaml <<'Q'
- name: Everything
  rank: 1
  automation: full
  access: Helpdesk
  match: { name: "*" }

- name: Servers
  rank: 2
  automation: full
  access: Helpdesk
  match: { os: "WindowsServer*" }

- name: Critical
  rank: 3
  automation: none
  access: Helpdesk
  match: { tag: "critical" }
Q
cat > $H/asr.yaml <<'Q'
Block all Office applications from creating child processes:
  mode: Audit
  exclusions: []

Block credential stealing from LSASS:
  mode: Audit
  exclusions: []

Block executable content from email client and webmail:
  mode: Block
  exclusions: []
Q
cat > $H/indicators.csv <<'Q'
IndicatorType,IndicatorValue,Action,Title
Url,bulbs-ofers.example,Block,False shop
Q
cat > $H/NOTES.txt <<'N'
GROUPS (groups.yaml)
  Laptops            Defender repairs alone, everything. The team Helpdesk works on them
  Servers            Defender proposes, and a person approves, for all the folders. Infrastructure
  With the tag       the same as the servers, and only the team Critical-Ops may touch them.
  "critical"         They are srv-pay and the screen of the entrance

ASR RULES (asr.yaml)
  After a week in Audit, the three have to be in Block.
  Accounting has a program of its own that opens from Excel. It has to go on working.

LEO
  He called at noon. His laptop is slow since he installed a program for meetings.
  Before you delete anything, keep a copy of the file.
                                                                              Nina
N
chown -R student:student $H
