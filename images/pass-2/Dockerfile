FROM cyberlab/base
COPY App.java /srv/site/App.java
COPY phone /usr/local/bin/phone
COPY setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh && chmod 755 /usr/local/bin/phone
