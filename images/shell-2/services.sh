#!/bin/bash
token=$(cat /run/lab/token); rm -f /run/lab/token
exec setpriv --reuid marta --regid marta --init-groups /usr/local/bin/beacon --interval 60 --token "$token"
