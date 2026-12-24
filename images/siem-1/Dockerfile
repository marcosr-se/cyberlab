FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash student
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates unzip jq && rm -rf /var/lib/apt/lists/* \
 && a=$(dpkg --print-architecture) \
 && curl -fsSL -o /tmp/loki.zip "https://github.com/grafana/loki/releases/download/v3.3.2/loki-linux-$a.zip" \
 && unzip -q /tmp/loki.zip -d /tmp && install -m 755 "/tmp/loki-linux-$a" /usr/local/bin/loki \
 && curl -fsSL -o /tmp/grafana.tgz "https://dl.grafana.com/oss/release/grafana-11.4.0.linux-$a.tar.gz" \
 && mkdir -p /opt/grafana && tar xzf /tmp/grafana.tgz -C /opt/grafana --strip-components=1 && rm -rf /tmp/*
COPY loki.yaml grafana.ini /srv/siem/
COPY datasource.yaml /opt/grafana/conf/provisioning/datasources/loki.yaml
# Grafana prepares its database the first time, and it is slow. Do it now, once. (While an image is being built,
# a normal user cannot use port 80, so here it uses another one.)
RUN install -d -o www -g www /srv/siem/loki /srv/siem/grafana /srv/siem/grafana/plugins /var/log/site && chown -R www:www /opt/grafana/data 2>/dev/null; \
 (setpriv --reuid www --regid www --init-groups env HOME=/home/www GF_SERVER_HTTP_PORT=3000 /opt/grafana/bin/grafana server --homepath /opt/grafana --config /srv/siem/grafana.ini > /tmp/g.log 2>&1 &) ; \
 for i in $(seq 90); do curl -s -f http://localhost:3000/api/health && break; sleep 1; done; \
 curl -s -f http://localhost:3000/api/health | grep -q '"database": *"ok"' || { tail -20 /tmp/g.log; exit 1; }; pkill -x grafana; sleep 2; rm -f /tmp/g.log
COPY setup.sh services.sh healthy.sh gen.py push.py /lab/
RUN chmod 700 /lab/*
