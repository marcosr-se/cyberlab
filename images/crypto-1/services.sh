#!/bin/bash
while true; do /usr/sbin/sshd -D -E /var/log/auth.log; sleep 1; done
