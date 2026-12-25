#!/bin/bash
ssh-keygen -A > /dev/null; mkdir -p /lab/plan
printf 'PermitRootLogin no\nPasswordAuthentication no\nKbdInteractiveAuthentication no\n' > /etc/ssh/sshd_config.d/lantern.conf
