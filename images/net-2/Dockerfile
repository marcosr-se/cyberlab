FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends tcpdump && rm -rf /var/lib/apt/lists/*
COPY App.java /srv/site/App.java
COPY services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh
