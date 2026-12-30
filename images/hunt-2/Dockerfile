# Hunting in more than a year of logs: threat intelligence, a job in the data lake, a summary rule, a notebook and a graph. Invented data.
FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 python3-yaml && rm -rf /var/lib/apt/lists/* && useradd -m -s /bin/bash student
COPY kql.py lake blast /usr/local/lib/kql/
COPY setup.sh gen.py /lab/
RUN for c in lake blast; do ln -s /usr/local/lib/kql/$c /usr/local/bin/$c; done; ln -s /usr/local/lib/kql/kql.py /usr/local/bin/kql && chmod 755 /usr/local/lib/kql/* && chmod 700 /lab/*
