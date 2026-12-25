FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends redis-server libcap2-bin python3 && rm -rf /var/lib/apt/lists/* /etc/cron.d/*
COPY App.java /srv/site/App.java
COPY memory.conf /etc/redis/memory.conf
COPY README.txt /root/
COPY setup.sh night.py services.sh healthy.sh /lab/
COPY station /usr/local/sbin/
RUN chmod 700 /lab/*.sh && chmod 755 /usr/local/sbin/station && chmod 644 /etc/redis/memory.conf
