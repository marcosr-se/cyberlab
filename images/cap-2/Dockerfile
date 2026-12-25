FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 python3-yaml cron nftables && rm -rf /var/lib/apt/lists/* /etc/cron.d/* /etc/cron.daily/* \
 && sed -i 's/^session *required *pam_loginuid.so/session optional pam_loginuid.so/' /etc/pam.d/cron \
 && useradd -m -s /bin/bash student
COPY sigma-try replay /usr/local/bin/
COPY station three-weeks-later /usr/local/sbin/
COPY sshd_config /etc/ssh/sshd_config
COPY nftables.conf /etc/nftables.conf
COPY setup.sh services.sh healthy.sh gen.py README.txt /lab/
RUN chmod 755 /usr/local/bin/sigma-try /usr/local/bin/replay /usr/local/sbin/station && chmod 700 /lab/* /usr/local/sbin/three-weeks-later
