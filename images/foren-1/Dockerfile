FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash student
RUN apt-get update && apt-get install -y --no-install-recommends sleuthkit mtools dosfstools binutils && rm -rf /var/lib/apt/lists/*
COPY setup.sh gen.py /lab/
RUN chmod 700 /lab/*
