echo "asks=b"; echo "travels=a"
echo "website=$(cut -d' ' -f6 /var/log/site/changes.log | sort -u | grep -v 'lantern.example\|quaypay' | sed 's/https:..//')"
