FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash student
COPY ask.py kql spl page.py page.html /usr/local/bin/
COPY setup.sh services.sh healthy.sh gen.py /lab/
RUN chmod 700 /lab/* && chmod 755 /usr/local/bin/*
