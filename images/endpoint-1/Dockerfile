FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 cryptsetup-bin e2fsprogs binutils && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash student
COPY setup.sh gen.py /lab/
RUN chmod 700 /lab/* && ln -s /usr/sbin/cryptsetup /usr/local/bin/
