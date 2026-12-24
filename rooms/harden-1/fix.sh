set -e
# doors. SSH comes later: first Ada needs her key, and that is done from the attack box
station disable "$(cut -d' ' -f1 /run/lab/old)"
sed -i 's/^listen=.*/listen=127.0.0.1/' /etc/lantern/stock.conf
station restart stock
# people
gone=$(cat /run/lab/name)
usermod -L -e 1 "$gone"
echo "ada ALL=(root) NOPASSWD: /usr/local/sbin/station restart website" > /etc/sudoers.d/ada
visudo -c
# files
chmod go-w "/opt/lantern/$(cat /run/lab/task).sh"
chmod 600 /etc/lantern/stock.key
