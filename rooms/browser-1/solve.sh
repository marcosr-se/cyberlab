echo "origin=c"; echo "read=b"
echo "phone=$(curl -s http://localhost/me | grep -oE '"phone":"[0-9]+' | grep -oE '[0-9]+')"
L=/var/log/site/readers.log
bad=$(grep ' yes$' $L | cut -d' ' -f5 | sort -u | grep -vE '//(m\.)?lantern\.example$|//magazine\.example$')
echo "foreign=$bad"
echo "people=$(grep " GET /me $bad " $L | cut -d' ' -f2 | sort -u | wc -l | tr -d ' ')"
