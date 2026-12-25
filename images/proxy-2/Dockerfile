FROM cyberlab/base
COPY App.java ship-lamp.svg /srv/site/
COPY Cache.java /usr/local/lib/lab/
RUN cd /usr/local/lib/lab && javac -d . -cp . Cache.java
COPY setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh
