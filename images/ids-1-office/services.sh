#!/bin/bash
ssh-keygen -A >/dev/null
exec /usr/sbin/sshd -D
