# The analytics rules and the automation rules of Microsoft Sentinel, tried against two days of invented logs.
FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 python3-yaml && rm -rf /var/lib/apt/lists/* && useradd -m -s /bin/bash student
COPY kql.py sentinel-try /usr/local/lib/kql/
COPY setup.sh gen.py /lab/
RUN ln -s /usr/local/lib/kql/kql.py /usr/local/bin/kql && ln -s /usr/local/lib/kql/sentinel-try /usr/local/bin/sentinel-try && chmod 755 /usr/local/lib/kql/* && chmod 700 /lab/*
