#!/bin/bash
nft -f /etc/nftables.conf
# Short addresses in ss: 10.13.37.20, and not [::ffff:10.13.37.20]
export JDK_JAVA_OPTIONS=-Djava.net.preferIPv4Stack=true
exec lab-site
