FROM cyberlab/base
COPY App.java /srv/site/App.java
COPY Street.java /usr/local/lib/lab/
RUN javac -d /usr/local/lib/lab /usr/local/lib/lab/Street.java
COPY setup.sh services.sh healthy.sh pictures.txt /lab/
RUN chmod 700 /lab/*.sh
