#!/bin/bash
as() { setpriv --reuid www --regid www --init-groups env HOME=/home/www "$@"; }
(while true; do as /usr/local/bin/loki -config.file=/srv/siem/loki.yaml >> /var/log/site/error.log 2>&1; sleep 1; done) &
(while true; do as /opt/grafana/bin/grafana server --homepath /opt/grafana --config /srv/siem/grafana.ini >> /var/log/site/error.log 2>&1; sleep 1; done) &
python3 /lab/push.py /run/lab/records.json >> /var/log/site/error.log 2>&1 && rm -f /run/lab/records.json
wait
