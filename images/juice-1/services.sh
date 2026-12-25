#!/bin/bash
# Keeps the Juice Shop alive as the user www.
install -d -o www -g www /var/log/site
while true; do
  (cd /srv/juice && exec setpriv --reuid www --regid www --init-groups env HOME=/home/www PORT=80 \
    node build/app.js) >> /var/log/site/error.log 2>&1
  sleep 1
done
