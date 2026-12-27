cd ~/queue
who=$(grep 'pays the suppliers' people.csv | cut -d, -f1)
echo "first=$(grep -E ',(critical|high),' alerts.csv | grep -w "$who" | cut -d, -f1)"
# one value, then the ones that it brings
echo "$who" > ~/thread.txt
grep -w "$who" alerts.csv | grep -oE '[0-9]+(\.[0-9]+){3}|[a-z0-9-]+\.example' | sort -u >> ~/thread.txt
echo "case=$(grep -F -w -f ~/thread.txt alerts.csv | wc -l | tr -d ' ')"
dom=$(grep example ~/thread.txt); born=$(grep "^$dom," whois.csv | cut -d, -f2)
echo "age=$(python3 -c "from datetime import date; print((date(2027, 10, 5) - date(*map(int, '$born'.split('-')))).days)")"
echo "quiet=CD"
echo "facts=$(grep -E 'already outside|without looking' notes.txt | cut -d. -f1)"
echo "rows=1"
c=""
while read -r n id rule; do case "$rule" in
  "New administrator") k=B;;                                  # it happened, and it was planned
  "Program never seen before") k=T;;                          # one computer, today, 31 of 70
  *) a=$(grep "^$id," alerts.csv | cut -d, -f7); grep "^$a," whois.csv | grep -qE 'our own VPN|3400 websites' && k=F;; esac; c=$c$k
done < to-close.txt; echo "close=$c"
echo "hidden=$(grep 'Many files packed' alerts.csv | grep -v 'started by /opt' | cut -d, -f1)"
# These are worked out from the lesson, not from the machine.
echo "door=carla"
echo "camera=18:46"
echo "before=B4"
