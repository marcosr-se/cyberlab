# Tables with the names and the columns of Microsoft Defender and Sentinel, and a piece of their language, KQL. All the data is invented.
FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 && rm -rf /var/lib/apt/lists/* && useradd -m -s /bin/bash student
COPY kql.py /usr/local/lib/kql/kql.py
COPY setup.sh gen.py /lab/
RUN ln -s /usr/local/lib/kql/kql.py /usr/local/bin/kql && chmod 755 /usr/local/lib/kql/kql.py && chmod 700 /lab/*
