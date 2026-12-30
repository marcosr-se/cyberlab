IFS=';' read -r told easy secret stamp group hidden a b closed back < /run/lab/case
m=$(samba-tool group listmembers "Domain Admins" 2>/dev/null)
[ -n "$m" ] || { echo "I cannot read the members of Domain Admins. Does samba still work?"; exit 1; }
echo "$m" | grep -qx "$group" && { echo "There is still a group inside Domain Admins: whoever enters it becomes an administrator."; exit 1; }
for n in Administrator ada; do echo "$m" | grep -qx "$n" || { echo "$n has to stay in Domain Admins. NOTES.txt has the two names."; exit 1; }; done
x=$(echo "$m" | grep -vx -e Administrator -e ada); [ -z "$x" ] || { echo "NOTES.txt has two names. There is somebody else: $(echo $x)"; exit 1; }
samba-tool group listmembers "$group" 2>/dev/null | grep -qx "$hidden" || { echo "The group $group has lost its person. It was only in the wrong place: its members still need it for their work."; exit 1; }
echo "Two names, and no doors at the side. And $group goes on working."
