#!/bin/bash
# This machine invents everything, and gives the other two their papers.
set -e
D=/etc/station/services; P=/run/lab/plan; mkdir -p $D $P/office $P/laptop /var/log/bridge
printf '#!/bin/bash\nexec /usr/sbin/sshd -D\n' > $D/ssh; printf '#!/bin/bash\nexec lab-site\n' > $D/website; chmod 755 $D/*
ssh-keygen -A > /dev/null
for who in ada photos; do
  ssh-keygen -q -t ed25519 -N '' -C $who@laptop -f $P/laptop/$who
  install -d -m 700 -o $who -g $who /home/$who/.ssh; install -m 600 -o $who -g $who $P/laptop/$who.pub /home/$who/.ssh/authorized_keys
done
cp $P/laptop/ada.pub $P/office/

extra=$(shuf -n1 -e 3000 7000 8080 8888 9000); echo $extra > $P/office/extra
code=$(shuf -n1 -e amber cobalt walnut copper marble)-$(shuf -i 1000-9999 -n1); echo $code > $P/office/code
lab-answer extra $extra; lab-answer code $code

# The report of the month, and three copies of it. Only one is whole.
for i in $(seq 40); do echo "2027-09-$(printf %02d $((i % 28 + 1)));lamp-$(shuf -i 100-999 -n1);$(shuf -i 1-30 -n1)"; done > $P/office/report.csv
mkdir $P/laptop/copies; good=$(shuf -n1 -e monday tuesday friday)
for c in monday tuesday friday; do cp $P/office/report.csv $P/laptop/copies/$c.csv; done
for c in monday tuesday friday; do [ $c = $good ] || { n=$(shuf -i 3-38 -n1); sed -i "${n}s/;[0-9]*\$/;$(shuf -i 31-60 -n1)/" $P/laptop/copies/$c.csv; }; done
lab-answer good $good

python3 /lab/gen.py /var/log/bridge > /run/lab/logs
lab-answer long "$(sed -n 's/^long=//p' /run/lab/logs)"; lab-answer names "$(sed -n 's/^names=//p' /run/lab/logs)"
rm -f /run/lab/logs /lab/gen.py
