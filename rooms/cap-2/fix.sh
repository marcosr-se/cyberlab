cd /home/student/meridian/1-before/rules
cat > shell.yml <<'T'
title: The website starts a shell
logsource:
  category: process
detection:
  selection:
    parent|endswith: '/java'
    program|endswith:
      - '/sh'
      - '/bash'
  filter:
    command: 'sh -c /opt/shop/small-photos.sh'
  condition: selection and not filter
level: high
T
cat > pack.yml <<'T'
title: Somebody packs the files of the company
logsource:
  category: process
detection:
  selection:
    program|endswith: '/tar'
    command|contains: '/srv/files/'
  filter:
    parent: '/opt/meridian/nightly.sh'
  condition: selection and not filter
level: high
T
cat > /home/student/meridian/3-answer/playbook.py <<'T'
OURS = [line.split(",")[0] for line in open("ours.csv")]

def answer(alert, do):
    address = alert.get("address")
    if address is None:
        do.wake("An alert came without an address, from " + alert["machine"])
    elif address in OURS:
        do.wake("Look at this one, it is ours: " + address)
    elif do.last_hour >= 5:
        do.wake("Five cuts in one hour. I have stopped")
    else:
        do.block(address, 60)
        do.wake(alert["machine"] + " was sending something to " + address)
T
# From here on, the machine itself. On another computer (tools/dry.sh) there is nothing else to repair
[ -e /run/lab/case ] || exit 0
set -e
chown -R student:student /home/student
sed -i 's/^PermitRootLogin yes/PermitRootLogin no/; s/^PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config
sshd -t; station restart ssh
chmod 755 /opt/meridian/nightly.sh
echo "elena ALL=(root) NOPASSWD: /usr/local/sbin/station restart tasks" > /etc/sudoers.d/elena; visudo -c
three-weeks-later
a=$(grep sudo: /home/student/meridian/2-case/files-auth.log | grep "useradd -m -G sudo"); used=$(cut -d' ' -f5 <<< "$a"); ghost=${a##* }
logs=10.13.37.30; out=$(grep 'port 443' /root/README.txt | grep -oE '[0-9]+(\.[0-9]+){3}' | paste -sd, -)
sed -i "s/^    # write your rules here/    ip daddr $logs tcp dport { 22, 5514 } accept\n    ip daddr { $out } tcp dport 443 accept/; /chain output/,\$ s/policy accept;/policy drop;/" /etc/nftables.conf
nft -f /etc/nftables.conf
usermod -L -e 1 "$used"
f=$(grep -rl /var/tmp /etc/cron.d); d=$(grep -o '/var/tmp/\.[a-z]*' "$f" | head -1)
rm "$f"; pkill -f "$d" || true; rm -r "$d"
sed -i '/hugo@meridian/!d' /home/hugo/.ssh/authorized_keys
userdel -r "$ghost" 2>/dev/null || true
