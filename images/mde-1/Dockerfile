# The part of Microsoft Defender for Endpoint that an analyst touches every day, with invented computers.
FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 python3-yaml && rm -rf /var/lib/apt/lists/* && useradd -m -s /bin/bash student
COPY kql.py mde live-response /usr/local/lib/kql/
COPY setup.sh gen.py /lab/
RUN for c in mde live-response; do ln -s /usr/local/lib/kql/$c /usr/local/bin/$c; done; ln -s /usr/local/lib/kql/kql.py /usr/local/bin/kql && chmod 755 /usr/local/lib/kql/* && chmod 700 /lab/*
