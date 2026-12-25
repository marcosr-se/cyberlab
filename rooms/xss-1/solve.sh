echo "gone=<big or small>"; echo "runs=c"
echo "victims=$(($(grep 'lantern-gifts' /var/log/site/last-night.log | cut -d' ' -f2 | sort -u | wc -l) - 1))"
