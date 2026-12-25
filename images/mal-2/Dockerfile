FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 yara unzip && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash student
COPY setup.sh gen.py /lab/
RUN chmod 700 /lab/*
