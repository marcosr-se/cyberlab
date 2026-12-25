FROM cyberlab/base
RUN groupadd team && useradd -m -s /bin/bash -G team nina && useradd -m -s /bin/bash -G team leo
COPY App.java /srv/site/App.java
COPY setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh
