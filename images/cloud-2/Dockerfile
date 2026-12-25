FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash student
COPY try-policy /usr/local/bin/
RUN chmod 755 /usr/local/bin/try-policy
COPY setup.sh gen.py /lab/
RUN chmod 700 /lab/*
