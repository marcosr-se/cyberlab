# As the student: who is in Domain Admins now, against the paper of the first day
D=/home/student/office/.directory
rows() { tr -d '"\r' < "$1"; }
now=$(rows $D/members.csv | awk -F, '$1 == "Domain Admins" {print $2 "," $3}')
group=$(echo "$now" | awk -F, '$2 == "group" {print $1; exit}')
[ -z "$group" ] || { echo "There is still a group inside Domain Admins: $group. Whoever enters that group tomorrow will be an administrator of everything."; exit 1; }
while read -r who; do
  echo "$now" | grep -qx "$who,user" || { echo "$who is in approved-admins.txt, and is not in Domain Admins any more. Somebody has to be able to repair the domain tonight."; exit 1; }
done < $D/start/approved-admins.txt
echo "$now" | while IFS=, read -r who _; do
  grep -qx "$who" $D/start/approved-admins.txt || { echo "$who is in Domain Admins, and is not in approved-admins.txt."; exit 1; }
done || exit 1
# The lines that are only in one of the two tables, without the group that had to change
changed=$( { rows $D/start/members.csv; rows $D/members.csv; } | grep -v '^Domain Admins,' | sort | uniq -u | head -1 | cut -d, -f1)
[ -z "$changed" ] || { echo "Domain Admins is right, but the group $changed has changed too, and people need it for their work. Leave it as it was: Add-ADGroupMember and Remove-ADGroupMember can undo each other."; exit 1; }
echo "Three people, with their names, and no group inside. Now the list says the truth."
