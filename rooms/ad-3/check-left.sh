IFS=';' read -r told easy secret stamp group hidden a b closed back < /run/lab/case
open=$(samba-tool user list --hide-disabled 2>/dev/null)
all=$(samba-tool user list 2>/dev/null)
[ -n "$open" ] || { echo "I cannot read the list of accounts. Does samba still work?"; exit 1; }
for n in $a $b $closed; do
  echo "$all" | grep -qx "$n" || { echo "$n is not in the directory any more. Close the account, and do not delete it: its files have its number."; exit 1; }
  echo "$open" | grep -qx "$n" && { echo "$n left, and the account is still open."; exit 1; }
done
echo "$open" | grep -qx "$back" || { echo "$back cannot work this morning. Read the notes of left.csv."; exit 1; }
for n in $(ldbsearch -H /var/lib/samba/private/sam.ldb '(&(objectClass=user)(userAccountControl:1.2.840.113556.1.4.803:=2))' sAMAccountName 2>/dev/null | sed -n 's/^sAMAccountName: //p'); do
  case $n in "$a"|"$b"|"$closed"|Guest|krbtgt) ;; *) echo "$n is closed, and is not on the list of who left."; exit 1;; esac
done
echo "Who left is out, and everybody else can work."
