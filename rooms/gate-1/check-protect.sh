f=/home/night/keys.txt
as() { u=$1; shift; setpriv --reuid "$u" --regid "$u" --init-groups "$@"; }
as night grep -q "Main door 7731, safe 4-18-42, alarm 0092" $f 2>/dev/null || { echo "The operator must still be able to read the file, with its content untouched."; exit 1; }
as night bash -c "[ -w $f ]" || { echo "The operator must still be able to write in it."; exit 1; }
for u in ivan www; do
  as $u cat $f >/dev/null 2>&1 && { echo "The user $u can still read it."; exit 1; }
  as $u bash -c "[ -w $f ]" && { echo "The user $u can still write in it."; exit 1; }
done
echo "Only the operator can use it."
