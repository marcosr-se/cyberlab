cd ~/answer
echo "mttr=$(sed 's/minutes(began, seen)/minutes(seen, stopped)/' minutes.py > ~/two.py; python3 ~/two.py | cut -d. -f1)"
echo "person=C"
echo "harm=$(grep bank ours.csv | cut -d, -f1 | while read -r a; do replay leo.py | grep -F -w "$a" | grep blocked | grep -oE '[0-9]+(\.[0-9]+){3}' | sort -u; done)"
echo "weapon=$(grep administrator people.csv | cut -d, -f1 | while read -r u; do replay leo.py | grep "locked: $u" | sed 's/.*locked: //'; done)"
echo "silent=$(replay -s leo.py | grep 'without an answer' | grep -oE '[0-9]+')"
echo "lie=$(grep 'test of the security team' summary.txt | cut -d. -f1)"
# These are worked out from the lesson, not from the machine.
echo "ticket=NRCOA"
echo "worth=B3"
echo "outcomes=DWIFT"
