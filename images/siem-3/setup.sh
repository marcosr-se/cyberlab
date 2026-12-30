#!/bin/bash
set -e
python3 /lab/gen.py > /run/lab/new
got() { sed -n "s/^$1=//p" /run/lab/new; }
lab-answer dead "$(got dead)"
lab-answer odd "$(got odd)"
lab-answer thief "$(got thief)"
lab-answer did "$(got did)"
rm -f /run/lab/new /lab/gen.py
install -d -o www -g www /var/log/site
cat > /home/student/NOTES.txt <<'N'
Lantern has opened an office in Vienna. People get into it through a gate, "gate-1".

- We connected the gate to the SIEM on Monday. Its records arrive, and no alarm looks at them:
  they are in an index of their own, "door", because nobody has had time.
- All the other machines are in logs-web, logs-mail, logs-files, logs-dc and logs-print.
- Every machine of Lantern writes its time in UTC. The gate was bought in a shop in Vienna.
- A company that we know has warned us: somebody tries doors from the network 198.51.100.0/24.
                                                                              Nina
N
chown student: /home/student/NOTES.txt
