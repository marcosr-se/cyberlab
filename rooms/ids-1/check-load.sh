out=$(nft -f /etc/nftables.conf 2>&1) || { echo "The firewall does not accept the file:"; echo "$out" | head -6; exit 1; }
nft list table inet wall 2>/dev/null | grep -q "hook input" || { echo "There is no chain for what comes in. Start again from the original file."; exit 1; }
