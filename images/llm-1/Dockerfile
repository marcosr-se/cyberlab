FROM cyberlab/base
COPY App.java /srv/site/App.java
COPY Model.java /usr/local/lib/lab/
RUN cd /usr/local/lib/lab && javac -d . Model.java
COPY setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh
