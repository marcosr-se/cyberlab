FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends openssl && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash student && useradd -m -s /bin/bash ivan
COPY setup.sh /lab/setup.sh
RUN chmod 700 /lab/setup.sh
