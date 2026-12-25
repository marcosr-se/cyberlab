FROM cyberlab/base
COPY App.java /srv/site/App.java
COPY Chat.java Stranger.java /usr/local/lib/lab/
RUN cd /usr/local/lib/lab && javac -d . -cp . Chat.java Stranger.java
COPY chat /usr/local/bin/
COPY setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh && chmod 755 /usr/local/bin/chat
