# The leaflets: the good names, also as the telephone app writes them, and nothing from outside of the folder
U=http://localhost
ask() { curl -s -m 5 -w '\n%{http_code}' "$U/leaflet?name=$1"; }
for p in "lamp.txt:One lamp for reading" "compass.txt:The red end" "ship%20lamp.txt:two storms" "ship%2520lamp.txt:two storms"; do
  ask "${p%%:*}" | grep -q "${p#*:}" || { echo "Somebody asks for name=${p%%:*}    and the leaflet does not come out. The telephone app writes the space as %2520, and it has to go on working."; exit 1; }
done
for a in ../office/costs.txt ....//office/costs.txt ..%2Foffice%2Fcosts.txt ..%252Foffice%252Fcosts.txt ..%252F%256Fffice%252Fcosts.txt %252e%252e%252f%256fffice%252fcosts.txt ....%252F%252F%256Fffice%252Fcosts.txt lamp.txt%252F..%252F..%252F%256Fffice%252Fcosts.txt \
         ..%252F%256Fld%252Fnotes.txt ../old/notes.txt ..%252Fold%252Fnotes.txt ..%252Fold%252Fticket.txt %252Fsrv%252Fsite%252Fold%252Fnotes.txt; do
  r=$(ask "$a"); case $(echo "$r" | tail -1) in
    200) echo "With name=$a    the shop still gives a file that is not a leaflet."; exit 1;;
    500) echo "With name=$a    the page fails. Nothing has come out, but it should be a calm 400 or 404."; exit 1;; esac
done
for a in nothing.txt lamp.txt.bak %2525 ""; do c=$(ask "$a" | tail -1); case $c in 4*) ;; *) echo "With name=$a    the answer is $c. It should be a calm 400 or 404."; exit 1;; esac; done
echo "The leaflets come out, and only the leaflets."
