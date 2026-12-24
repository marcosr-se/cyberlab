set -e
mkdir /root/evidence; cd /root/evidence
cp /var/tmp/.cache/helper /var/log/auth.log .; sha256sum helper auth.log > hashes.txt
l=$(grep Accepted /var/log/auth.log | grep -v ada@lantern); svc=$(grep -oE 'for [a-z-]+' <<< "$l" | cut -d' ' -f2)
w=$(cut -d' ' -f1 <<< "$l" | tr T ' ' | tr -d Z)
passwd -l "$svc"
ghost=$(grep -oE 'useradd -m [a-z0-9]+' /var/log/auth.log | cut -d' ' -f3)
rm /etc/cron.d/clean-cache; pkill -f /var/tmp/.cache/helper; rm -r /var/tmp/.cache; userdel -r "$ghost" 2>/dev/null || true
sed -i '/ada@lantern/!d' /root/.ssh/authorized_keys
for b in /srv/backup/*; do if [[ "$(basename "$b") 03:00:00" < "$w" ]]; then last=$b; fi; done
diff "$last/App.java" /srv/site/App.java || true
cp "$last/App.java" /srv/site/App.java; restart-site
