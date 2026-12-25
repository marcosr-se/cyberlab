FROM cyberlab/base
# H2 is a small database written in Java. Its classes go next to the ones of the website.
RUN curl -fsSL -o /tmp/h2.jar https://repo1.maven.org/maven2/com/h2database/h2/2.4.240/h2-2.4.240.jar \
 && echo "29b70e427cc1c40cdc376283adbb0cc62853073797bb5fe5761f81fe73d57ce0  /tmp/h2.jar" | sha256sum -c - \
 && cd /usr/local/lib/lab && jar xf /tmp/h2.jar && rm /tmp/h2.jar
COPY App.java /srv/site/App.java
COPY setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh
