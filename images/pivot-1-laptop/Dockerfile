FROM cyberlab/base
RUN useradd -m -s /bin/bash ada
COPY ssh_config /etc/ssh/ssh_config.d/lantern.conf
COPY setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh
