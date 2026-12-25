FROM cyberlab/base
COPY App.java /srv/site/App.java
COPY Order.java Notice.java Hours.java Make.java /usr/local/lib/lab/
RUN cd /usr/local/lib/lab && javac -d . Order.java Notice.java Hours.java Make.java
COPY setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh
