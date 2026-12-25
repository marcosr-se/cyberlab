echo "still=mia"; echo "many=10000"
# After a logout, somebody goes on from another address
echo "victim=$(sort /var/log/site/sessions.log | awk '$1 == s && out && $3 != ip { print $4; exit } { s = $1; ip = $3; out = ($5 == "/logout") }')"
