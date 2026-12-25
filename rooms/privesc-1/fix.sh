set -e
rm /etc/sudoers.d/leo /etc/sudoers.d/nina
chgrp signs /etc/lantern/banner.txt; chmod 664 /etc/lantern/banner.txt
echo "tom ALL=(root) NOPASSWD: /usr/local/sbin/save-orders" > /etc/sudoers.d/tom; visudo -c
rm "$(cat /run/lab/odd)"
chmod u-s /usr/local/bin/show-log; usermod -aG adm mia
chown -R root:root "$(cat /run/lab/jobs)"; chmod 755 "$(cat /run/lab/jobs)"
