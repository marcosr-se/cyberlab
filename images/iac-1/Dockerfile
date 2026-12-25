FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 python3-yaml && rm -rf /var/lib/apt/lists/* \
 && curl -fsSL -o /usr/local/bin/hcl2json "https://github.com/tmccombs/hcl2json/releases/download/v0.6.8/hcl2json_linux_$(dpkg --print-architecture)" && chmod 755 /usr/local/bin/hcl2json \
 && useradd -m -s /bin/bash student
COPY tf-check yaml-check /usr/local/bin/
COPY building /lab/building
COPY setup.sh /lab/
RUN chmod 700 /lab/setup.sh && chmod 755 /usr/local/bin/*-check
