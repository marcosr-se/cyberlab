FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 cron && rm -rf /var/lib/apt/lists/* /etc/cron.d/* /etc/cron.daily/* \
 && sed -i 's/^session *required *pam_loginuid.so/session optional pam_loginuid.so/' /etc/pam.d/cron \
 && usermod -s /usr/sbin/nologin www && useradd -m -s /bin/bash ada
COPY sshd_config /etc/ssh/sshd_config
COPY lantern.py /opt/lantern/lantern.py
COPY README.txt CHECKLIST.txt /root/
COPY setup.sh services.sh healthy.sh /lab/
COPY station until-morning /usr/local/sbin/
RUN chmod 700 /lab/*.sh /usr/local/sbin/until-morning && chmod 755 /usr/local/sbin/station
