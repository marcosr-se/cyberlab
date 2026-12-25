FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash student
COPY sees tunnel /usr/local/bin/
COPY setup.sh gen.py /lab/
RUN chmod 700 /lab/* && chmod 755 /usr/local/bin/sees /usr/local/bin/tunnel
