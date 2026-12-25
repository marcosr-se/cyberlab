echo "where=/srv/site/news/2.txt"; echo "starts=c"
echo "taken=/srv/site/office/$(grep -i '%2e%2e%2f' /var/log/site/last-night.log | grep ' 200$' | sed 's/.*%2f//; s/ 200$//')"
