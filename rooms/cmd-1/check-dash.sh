# The labels that begin with a dash: for the program, a dash is the beginning of an option
U=http://localhost
label() { curl -s -m 5 -G --data-urlencode "name=$1" $U/label | grep '^| ' | sed 's/^| //; s/ |$//'; }
[ "$(label Ada)" = Ada ] || { echo "The label of Ada does not come out any more."; exit 1; }
for name in "-50 % today" "-u" "-c 3" "--" "- Lantern -" "-- new --"; do
  got=$(label "$name")
  [ "$got" = "$name" ] || { echo "Somebody asks for a label with this text: $name    and the label says: ${got:-nothing}"; exit 1; }
done
echo "A dash is only a dash."
