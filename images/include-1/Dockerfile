FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends php-cli php-cgi && rm -rf /var/lib/apt/lists/* \
 && printf 'display_errors=0\nlog_errors=1\noutput_buffering=4096\n' > /etc/php/8.2/cgi/conf.d/99-lab.ini
COPY App.java /srv/site/App.java
COPY Template.java Php.java /usr/local/lib/lab/
RUN cd /usr/local/lib/lab && javac -d . Template.java Php.java
COPY index.php gift.php hours.php where.php returns.php close-day.php /lab/
COPY setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh
