FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash ada && useradd -m -s /bin/bash photos
COPY App.java /srv/site/App.java
COPY sshd_config /etc/ssh/sshd_config
COPY README.txt /root/
COPY station /usr/local/sbin/
COPY gen.py setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh && chmod 755 /usr/local/sbin/station
