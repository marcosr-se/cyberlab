FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash student
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends tshark xxd && rm -rf /var/lib/apt/lists/*
COPY setup.sh gen.py /lab/
RUN chmod 700 /lab/*
