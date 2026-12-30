IFS=';' read -r told easy secret stamp group hidden a b closed back < /run/lab/case
get() { ldbsearch -H /var/lib/samba/private/sam.ldb "(sAMAccountName=$1)" "$2" 2>/dev/null | sed -n "s/^$2: //p"; }
for s in "$told" "$easy"; do u=$(get "$s" userAccountControl); [ -n "$u" ] || { echo "I do not find $s any more. Its program needs it."; exit 1; }
  [ $((u & 2)) = 0 ] || { echo "$s is closed, and its program has stopped. Repair the account, and leave it open."; exit 1; }; done
get "$told" description | grep -qF "$secret" && { echo "Anybody in the company can still read a password in the description of $told."; exit 1; }
[ "$(get "$told" pwdLastSet)" != "$stamp" ] || { echo "The text has gone, but the password of $told is the same, and many people have read it."; exit 1; }
[ $(( $(get "$easy" userAccountControl) & 4194304 )) = 0 ] || { echo "The domain still gives an answer for $easy without asking for a proof."; exit 1; }
echo "Nobody can read a password, and nobody gets an answer without a proof."
