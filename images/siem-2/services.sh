#!/bin/bash
while true; do SEARCH_DATA=/home/student/records setpriv --reuid www --regid www --init-groups env HOME=/home/www python3 /usr/local/bin/page.py 80 >> /var/log/site/error.log 2>&1; sleep 1; done
