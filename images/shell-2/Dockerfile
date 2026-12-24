FROM cyberlab/base
RUN groupadd night && useradd -m -s /bin/bash -G night student \
 && for u in marta ivan noor; do useradd -m -s /bin/bash "$u"; done
COPY setup.sh services.sh healthy.sh /lab/
COPY beacon /usr/local/bin/beacon
RUN chmod 700 /lab/*.sh && chmod 755 /usr/local/bin/beacon
