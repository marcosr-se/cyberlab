FROM cyberlab/base
RUN useradd -m -s /bin/bash student
COPY panel-tls /usr/local/bin/
COPY setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh && chmod 755 /usr/local/bin/panel-tls
