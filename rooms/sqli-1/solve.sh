echo "ends=b"; echo "rows=c"; echo "least=b"
echo "winner=$(grep %27 /var/log/site/last-night.log | grep ' 200$' | cut -d' ' -f2 | sort -u)"
