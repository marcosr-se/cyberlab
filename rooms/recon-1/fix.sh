cd /etc/station/services
for s in *; do case $s in ssh|shop|data) ;; *) station disable "$s" ;; esac; done
sed -i 's/data 0\.0\.0\.0/data 127.0.0.1/' data
station stop data; sleep 4
