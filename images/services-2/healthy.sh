#!/bin/bash
# Ready when the four services answer
dig +short +time=1 +tries=1 @127.0.0.1 www.lantern.lab | grep -q 10.13.37.12 || exit 1
snmpget -v2c -c public -t 1 -r 0 localhost 1.3.6.1.2.1.1.6.0 | grep -q cupboard || exit 1
echo QUIT | nc -w 2 localhost 25 | grep -q ^220 || exit 1
pgrep -f "stock-copy --password" > /dev/null
