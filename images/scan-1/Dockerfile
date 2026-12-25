FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 lynis && rm -rf /var/lib/apt/lists/*
COPY sshd_config /etc/ssh/sshd_config
COPY NOTES.txt /root/
COPY pkgscan /usr/local/bin/
COPY station /usr/local/sbin/
COPY web.py guide.txt gen.py setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh /lab/gen.py && chmod 755 /usr/local/bin/pkgscan /usr/local/sbin/station && chmod 644 /etc/ssh/sshd_config
