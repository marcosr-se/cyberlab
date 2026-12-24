FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash student
COPY setup.sh gen.py report.md page.txt /lab/
COPY read-report /usr/local/sbin/
RUN chmod 700 /lab /lab/setup.sh /usr/local/sbin/read-report
