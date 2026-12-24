FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 python3-yaml && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash student
COPY setup.sh gen.py /lab/
RUN chmod 700 /lab/*
