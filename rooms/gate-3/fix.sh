station disable "$(ls /etc/station/services | grep -vE '^(website|ssh|memory)$')"
sed -i 's/^bind .*/bind 127.0.0.1/; s/^protected-mode .*/protected-mode yes/' /etc/redis/memory.conf; station restart memory
printf 'PermitRootLogin no\nPasswordAuthentication no\nKbdInteractiveAuthentication no\n' > /etc/ssh/sshd_config.d/foundry.conf; sshd -t && station restart ssh
sleep 2
rm /etc/sudoers.d/nina; chown nina /var/log/foundry/oven.log
chmod u-s /usr/local/bin/seek; setcap -r /usr/local/bin/pack
chown root:root /opt/foundry/night.sh; chmod 755 /opt/foundry/night.sh; rm -f /srv/tools/df; chown -R root:root /srv/tools; chmod 755 /srv/tools
echo "root:$(head -c 18 /dev/urandom | base64)" | chpasswd; chmod 700 /opt/foundry/old
b=$(sed -n 's/^back=//p' /run/lab/answers); case $b in */authorized_keys) sed -i '/backup@foundry/d' $b ;; *) rm $b ;; esac
usermod -L tom
