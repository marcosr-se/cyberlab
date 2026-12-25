cd /home/student/map
{ echo "# allow or deny, FROM, TO, PORT. The first line that fits decides."; tail -n +2 needs.csv | cut -d, -f1-3 | sed 's/,/ /g; s/^/allow /'; echo "deny any any any"; } > rules.txt
