# One attack that crosses the mail, an app, an account and the domain, in the tables of Microsoft Defender XDR. All the data is invented.
FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 python3-yaml && rm -rf /var/lib/apt/lists/* && useradd -m -s /bin/bash student
COPY kql.py xdr /usr/local/lib/kql/
COPY setup.sh gen.py /lab/
RUN ln -s /usr/local/lib/kql/kql.py /usr/local/bin/kql && ln -s /usr/local/lib/kql/xdr /usr/local/bin/xdr && chmod 755 /usr/local/lib/kql/* && chmod 700 /lab/*
