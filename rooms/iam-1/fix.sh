cd /home/student/access
for p in $(tail -n +2 left.csv | cut -d, -f1); do sed "s/^$p,yes/$p,no/" accounts.csv > .x; cat .x > accounts.csv; grep -v "^$p," grants.csv > .x; cat .x > grants.csv; done
while IFS=, read -r p role _; do for x in $(grep "^$p," grants.csv | cut -d, -f2); do grep -qx "$role,$x" roles.csv || { grep -vx "$p,$x" grants.csv > .x; cat .x > grants.csv; }; done; done < <(tail -n +2 staff.csv)
rm -f .x
