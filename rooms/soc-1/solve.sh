cd ~/shift
ad=$(grep 'Port scan' alerts.csv | cut -d, -f4); echo "scanner=$(grep ",$ad," assets.csv | cut -d, -f1)"
who=$(grep 'another country' alerts.csv | cut -d, -f5); echo "city=$(grep "^$who," people.csv | grep -oE 'in [A-Z][a-z]+' | cut -d' ' -f2)"
for l in $(grep 'Many failed' alerts.csv | cut -d, -f4,5); do
  a=${l%,*}; u=${l#*,}
  [[ $a == 10.* ]] || { grep -q "login-ok user=$u from=$a " logins.log && echo "victim=$u"; }
done
db=$(grep ',critical$' assets.csv | cut -d, -f2); echo "first=$(grep ",$db," alerts.csv | cut -d, -f1)"
h=$(grep holiday people.csv | cut -d, -f1); grep -q "login-ok user=$h " logins.log && echo "missed=$h"
echo "noisy=$(grep ',false' last-month.csv | sort | uniq -c | sort -nr | head -1 | sed 's/^ *[0-9]* //; s/,false//')"
# These are worked out from the lesson, not from the machine.
echo "usecase=D"
