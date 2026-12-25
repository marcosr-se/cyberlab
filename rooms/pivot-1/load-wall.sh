# On the office: does the file say the same as the wall that is working?
out=$(nft -c -f /etc/nftables.conf 2>&1) || { echo "The firewall does not accept the file:"; echo "$out" | head -6; exit 1; }
nft -f /etc/nftables.conf
nft list chain inet wall input 2>/dev/null | grep -q "policy drop" || { echo "The policy of the chain input is still to accept: what you have not thought of comes in."; exit 1; }
nft list chain inet wall input | grep dport | grep -vq "10.13.38.10" && { echo "One of your rules lets anybody in. Say from whom: ip saddr."; exit 1; }
echo "The file is right too."
