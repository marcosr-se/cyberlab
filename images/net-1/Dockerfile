FROM cyberlab/base
COPY Station.java /opt/station/
RUN javac -d /opt/station /opt/station/Station.java
COPY setup.sh services.sh healthy.sh /lab/
COPY station /usr/local/sbin/station
RUN chmod 700 /lab/*.sh && chmod 755 /usr/local/sbin/station
