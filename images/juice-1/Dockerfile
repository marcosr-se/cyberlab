# OWASP Juice Shop, by Björn Kimminich and the OWASP community (MIT licence): https://owasp-juice.shop
# Its own image has no shell, so the shop and its Node.js are put on top of our common ground.
FROM bkimminich/juice-shop:v20.5.0@sha256:c9fee339f833aafdcd7da115c9b99409f2766de5e2882f0267838efafbfedd09 AS shop

FROM cyberlab/base
COPY --from=shop /nodejs/bin/node /usr/local/bin/node
COPY --from=shop --chown=www:www /juice-shop /srv/juice
COPY services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh && cd /srv/juice && node -e 'require("sqlite3")'
