# The inside of Microsoft Sentinel, in files: who may do what, which logs come in, and how long they stay. All the data is invented.
FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 && rm -rf /var/lib/apt/lists/* && useradd -m -s /bin/bash student
COPY kql.py dcr-try /usr/local/lib/kql/
COPY setup.sh gen.py /lab/
RUN ln -s /usr/local/lib/kql/kql.py /usr/local/bin/kql && ln -s /usr/local/lib/kql/dcr-try /usr/local/bin/dcr-try && chmod 755 /usr/local/lib/kql/* && chmod 700 /lab/*
