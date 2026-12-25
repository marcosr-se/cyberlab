FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash student
# openssl makes the certificates of the case and the first packet of QUIC.
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends tshark tcpdump xxd openssl && rm -rf /var/lib/apt/lists/*
COPY setup.sh gen.py netpcap.py /lab/
RUN chmod 700 /lab/*
