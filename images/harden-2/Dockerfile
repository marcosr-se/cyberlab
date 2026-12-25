FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 auditd libpam-pwquality libpwquality-tools cracklib-runtime && rm -rf /var/lib/apt/lists/*
COPY NOTES.txt /root/
COPY audit-try profile-try /usr/local/bin/
COPY gen.py setup.sh /lab/
RUN chmod 700 /lab/setup.sh /lab/gen.py && chmod 755 /usr/local/bin/audit-try /usr/local/bin/profile-try
