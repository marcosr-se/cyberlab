#!/bin/bash
/usr/local/sbin/lab-site &
while true; do /usr/sbin/sshd -D -E /var/log/auth.log; sleep 1; done
