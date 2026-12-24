FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash student
RUN apt-get update && apt-get install -y --no-install-recommends python3-yaml sleuthkit mtools dosfstools binutils && rm -rf /var/lib/apt/lists/*
COPY sigma-try /usr/local/bin/
COPY setup.sh gen.py /lab/
RUN chmod 755 /usr/local/bin/sigma-try && chmod 700 /lab/*
