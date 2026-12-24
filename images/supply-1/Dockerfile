FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash student
COPY mini-mvn deps-check /usr/local/bin/
COPY setup.sh gen.py /lab/
# The code of the small libraries is compiled here, once. Their names and versions change at each start.
RUN chmod 755 /usr/local/bin/mini-mvn /usr/local/bin/deps-check && chmod 700 /lab/* && python3 /lab/gen.py classes /lab/classes
