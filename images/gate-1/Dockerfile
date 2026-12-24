FROM cyberlab/base
RUN useradd -m -s /bin/bash night && useradd -m -s /bin/bash ivan
COPY App.java /srv/site/App.java
COPY setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh
