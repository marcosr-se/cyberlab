#!/bin/bash
# The other two machines of Meridian: web and logs. Here they only have doors that open and close again,
# so that the firewall of files has somebody to call. Their records are in the folder of the case.
case $(hostname) in web) ports="22 80 443" ;; *) ports="22 5514 9999" ;; esac
for p in $ports; do (while true; do nc -l -N "$p" < /dev/null > /dev/null 2>&1 || sleep 0.2; done) & done
wait
