FROM cyberlab/base
COPY App.java /srv/site/App.java
COPY Docs.java Graph.java Notes.java /usr/local/lib/lab/
RUN cd /usr/local/lib/lab && javac -d . -cp . Docs.java Graph.java Notes.java
COPY ask /usr/local/bin/
COPY setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh && chmod 755 /usr/local/bin/ask
