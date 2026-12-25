# Ada, with her key, still sees the panel
ssh -n -o BatchMode=yes -J ada@target ada@office curl -s -m 5 http://localhost/ 2>/dev/null | grep -q panel || { echo "Ada cannot see the panel from the office itself any more. What the machine says to itself has to go on: iif \"lo\" accept."; exit 1; }
echo "From the website, the office only answers at 22 and 5432. And Ada still sees her panel."
