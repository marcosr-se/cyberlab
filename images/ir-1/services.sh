#!/bin/bash
read -r svc _ < /run/lab/names
setpriv --reuid "$svc" --regid "$svc" --init-groups flock -n /var/tmp/.cache/lock /var/tmp/.cache/helper &
cron
/usr/sbin/sshd -E /var/log/sshd.log
exec lab-site
