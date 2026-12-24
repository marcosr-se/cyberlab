FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends cron && rm -rf /var/lib/apt/lists/* /etc/cron.d/* /etc/cron.daily/*
COPY App.java setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh
