f=/home/student/door-codes.txt
as() { u=$1; shift; setpriv --reuid "$u" --regid "$u" --init-groups "$@"; }
# normal use first
[ -f $f ] || { echo "door-codes.txt is not there any more."; exit 1; }
as student cat $f 2>/dev/null | grep -q "Door 1: 4471 / Door 2: 9035 / Generator: 2268" || { echo "You must still be able to read your own file, with its content untouched."; exit 1; }
as student bash -c "[ -w $f ]" || { echo "You must still be able to write in your own file."; exit 1; }
# then the attack, as other people of the station
for u in marta ivan noor www; do
  as $u cat $f >/dev/null 2>&1 && { echo "The user $u can still read it."; exit 1; }
  as $u bash -c "[ -w $f ]" && { echo "The user $u can still write in it."; exit 1; }
done
case $(stat -c %A $f) in -rw-------) ;; *) echo "Almost: the permissions are $(stat -c %A $f) and they should be -rw-------."; exit 1;; esac
echo "Only you can read it and write in it."
