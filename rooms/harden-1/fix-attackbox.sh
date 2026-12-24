set -e
O="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR"
su hacker -c 'mkdir -p -m 700 ~/.ssh; [ -f ~/.ssh/id_ed25519 ] || ssh-keygen -q -t ed25519 -N "" -f ~/.ssh/id_ed25519' < /dev/null
# what ssh-copy-id does, without questions
sshpass -p tide-4481 ssh $O ada@target 'umask 077; mkdir -p ~/.ssh; cat >> ~/.ssh/authorized_keys' < /home/hacker/.ssh/id_ed25519.pub
su hacker -c "ssh -n $O -o BatchMode=yes ada@target true"
# and only now, close the rest
sshpass -p lantern ssh $O root@target "sed -i 's/^PermitRootLogin.*/PermitRootLogin no/; s/^PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config && /usr/sbin/sshd -t && /usr/local/sbin/station restart ssh" < /dev/null
