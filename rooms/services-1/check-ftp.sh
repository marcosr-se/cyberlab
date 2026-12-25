# Tom sends his photos with SFTP, FTP is off, and his old password is worth nothing
grep -qF "$(cut -d' ' -f2 /root/tom.pub)" /home/tom/.ssh/authorized_keys 2>/dev/null || { echo "The key of Tom is not in /home/tom/.ssh/authorized_keys, so SFTP does not let him in."; exit 1; }
ss -Hltn | grep -q ':21 ' && { echo "Port 21 is still open: FTP is still running."; exit 1; }
[ -x /etc/station/services/ftp ] && { echo "FTP is stopped now, but it will start again. Look at: station list"; exit 1; }
[ "$(getent shadow tom | cut -d: -f2)" = "$(cat /run/lab/tom-before)" ] && { echo "FTP is off. But the password of Tom has been travelling in plain text for years, and it still works."; exit 1; }
touch /run/lab/now
for _ in $(seq 40); do sleep 0.5; [ -n "$(find /srv/photos -type f -newer /run/lab/now)" ] && { echo "The photos of Tom arrive with SFTP, FTP is off, and the old password is worth nothing."; exit 0; }; done
echo "FTP is off, but the photos of Tom do not arrive any more. His key has to be in /home/tom/.ssh/authorized_keys, which belongs to tom."; exit 1
