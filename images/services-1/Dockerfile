FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends samba samba-vfs-modules smbclient vsftpd redis-server tcpdump && rm -rf /var/lib/apt/lists/*
COPY smb.conf /etc/samba/
COPY vsftpd.conf /etc/
COPY lantern.conf /etc/redis/
COPY station /usr/local/sbin/
COPY NOTES.txt /root/
COPY App.java /srv/site/
COPY setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh && chmod 755 /usr/local/sbin/station && chmod 644 /etc/redis/lantern.conf && cd /srv/site && javac -d /tmp/try -cp /usr/local/lib/lab App.java && rm -r /tmp/try
