FROM cyberlab/base
COPY App.java staff.csv /srv/site/
COPY Json.java Card.java /usr/local/lib/lab/
RUN cd /usr/local/lib/lab && javac -d . Json.java Card.java
COPY setup.sh services.sh healthy.sh words.txt /lab/
RUN chmod 700 /lab/*.sh
