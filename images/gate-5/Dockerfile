FROM cyberlab/base
COPY App.java /srv/site/App.java
COPY Draft.java Board.java Drafts.java /usr/local/lib/lab/
RUN cd /usr/local/lib/lab && javac -d . Draft.java Board.java Drafts.java
COPY setup.sh services.sh healthy.sh pictures.txt /lab/
RUN chmod 700 /lab/*.sh
