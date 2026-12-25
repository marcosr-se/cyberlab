set -e
echo "root:a-new-one-$(od -An -N8 -tx1 /dev/urandom | tr -d ' \n')" | chpasswd
rm "$(cat /run/lab/file)"
sed -i 's/^exec java/exec runuser -u panel -- java/' /etc/station/services/panel
station restart panel
setcap -r /usr/local/bin/pack
rm "/srv/tools/$(cat /run/lab/trap)"
chown -R root:root /srv/tools; chmod 755 /srv/tools
sed -i 's|PATH=/srv/tools:$PATH|PATH=$PATH:/srv/tools|' /etc/profile.d/tools.sh
sleep 2
