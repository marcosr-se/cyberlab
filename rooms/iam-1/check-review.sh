cd /home/student/access || exit 1
[ -s grants.csv ] && [ -s accounts.csv ] || { echo "grants.csv or accounts.csv is missing or empty. Press Reset, and begin again."; exit 1; }
for p in $(tail -n +2 left.csv | cut -d, -f1); do
  grep -q "^$p,yes" accounts.csv && { echo "The account of $p is still open, and $p left. Write no in the second column."; exit 1; }
  grep -q "^$p," accounts.csv || { echo "You have deleted the line of $p from accounts.csv. Close it (no), and do not delete it: the records of what that person did still need the name."; exit 1; }
  grep -q "^$p," grants.csv && { echo "$p left, and still has $(grep "^$p," grants.csv | head -1 | cut -d, -f2)."; exit 1; }
done
# everybody has to have exactly what their role says
while IFS=, read -r p role _; do
  for x in $(grep "^$role," roles.csv | cut -d, -f2); do grep -qx "$p,$x" grants.csv || { echo "$p has lost $x, and needs it to work: the role is $role."; exit 1; }; done
  for x in $(grep "^$p," grants.csv | cut -d, -f2); do grep -qx "$role,$x" roles.csv || { echo "$p still has $x, and the role is $role."; exit 1; }; done
  grep -q "^$p,yes" accounts.csv || { echo "You have closed the account of $p, who works here."; exit 1; }
done < <(tail -n +2 staff.csv)
echo "Everybody has what their work needs, and nobody else has anything."
