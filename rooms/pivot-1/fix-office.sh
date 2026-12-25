sed -i 's/policy accept;/policy drop;/; s/# write your rule here/ip saddr 10.13.38.10 tcp dport { 22, 5432 } accept/' /etc/nftables.conf
nft -f /etc/nftables.conf
