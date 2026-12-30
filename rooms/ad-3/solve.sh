cd ~/domain
kinit audit < audit.txt >/dev/null 2>&1
echo "ticket=krbtgt"
echo "told=$(ldapsearch -LLL -Q '(description=*pw*)' sAMAccountName 2>/dev/null | sed -n 's/^sAMAccountName: //p')"
echo "easy=$(ldapsearch -LLL -Q '(userAccountControl:1.2.840.113556.1.4.803:=4194304)' sAMAccountName 2>/dev/null | sed -n 's/^sAMAccountName: //p')"
echo "hidden=$(ldapsearch -LLL -Q '(&(objectClass=user)(memberOf:1.2.840.113556.1.4.1941:=CN=Domain Admins,CN=Users,DC=marsh,DC=example))' sAMAccountName 2>/dev/null | sed -n 's/^sAMAccountName: //p' | grep -vx -e Administrator -e ada)"
n=$(grep -n WRONG_PASSWORD night.json | sed -n 2p | cut -d: -f1)
echo "victim=$(tail -n +"$n" night.json | grep NT_STATUS_OK | grep -o '"clientAccount": "[^"]*"' | cut -d'"' -f4 | cut -d@ -f1)"
