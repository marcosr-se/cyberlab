set -e
sed -i '/^\[office\]/,$ s/guest ok = yes/guest ok = no\n   valid users = @office/' /etc/samba/smb.conf
station restart shares
cat /root/tom.pub >> /home/tom/.ssh/authorized_keys
station disable ftp
echo "tom:a-new-one-$(od -An -N8 -tx1 /dev/urandom | tr -d ' \n')" | chpasswd
sed -i 's/^bind .*/bind 127.0.0.1/; s/^protected-mode .*/protected-mode yes/' /etc/redis/lantern.conf
station restart redis
sleep 1
