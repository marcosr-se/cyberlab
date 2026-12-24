FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash student
COPY App.java /srv/site/App.java
COPY gen.py speed.py setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*
