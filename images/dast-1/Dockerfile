# The test copy of the shop, and ZAP beside it: the guard that knocks from outside.
FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends unzip python3 python3-yaml && rm -rf /var/lib/apt/lists/* \
 && curl -fsSL -o /tmp/zap.zip https://github.com/zaproxy/zaproxy/releases/download/v2.17.1/ZAP_2.17.1_Crossplatform.zip \
 && echo "128968bed4afebc7bc4d6170d34d31927f69e2b52913b164450c8567eef7100e  /tmp/zap.zip" | sha256sum -c - \
 && unzip -q /tmp/zap.zip -d /opt && rm /tmp/zap.zip && mv /opt/ZAP_* /opt/zap && rm -f /opt/zap/plugin/webdriver* /opt/zap/plugin/domxss* \
 && useradd -m zap && install -d -o zap -g zap /srv/guard && apt-get purge -y unzip
COPY App.java /srv/site/App.java
COPY plan.yaml /srv/guard/
COPY guard alerts /usr/local/bin/
COPY setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh && chmod 755 /usr/local/bin/guard /usr/local/bin/alerts
