set -e
sed -i 's/policy accept;/policy drop;/; s/^    # write your rules here/    tcp dport 80 accept\n    ip saddr 10.13.37.20 tcp dport { 22, 9000 } accept/' /etc/nftables.conf
nft -f /etc/nftables.conf
cat > /root/ids/admin.rules <<'T'
alert http $EXTERNAL_NET any -> $HOME_NET any (msg:"Somebody outside asks for the admin page"; http.uri; content:"/admin"; startswith; sid:1000002; rev:1;)
T
cd /root/ids; ids-try admin.rules morning.pcap; ids-try admin.rules encrypted.pcap
