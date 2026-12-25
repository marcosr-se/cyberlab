# Nobody becomes root with a program, and the intern can still read her log
l=/var/log/lantern/error.log; odd=$(cat /run/lab/odd)
[ -u "$odd" ] && { echo "The program that somebody left yesterday still runs as root: $odd"; exit 1; }
new=$(find / -xdev -perm -4000 -type f 2>/dev/null | sort | diff /root/clean.txt - | grep '^[<>]')
grep -q '^>' <<< "$new" && { echo "This program still runs as root for everybody, and it was not here when the server was new:"; echo "$new" | grep '^>'; exit 1; }
grep -q '^<' <<< "$new" && { echo "You have taken the s away from a program that needs it:"; echo "$new" | grep '^<'; exit 1; }
runuser -u mia -- head -1 $l 2>/dev/null | grep -q order || { echo "Mia cannot read error.log any more, and it is her work of every morning."; exit 1; }
runuser -u mia -- test -w $l && { echo "Mia can change error.log. She only has to read it: a record that anybody can change is worth nothing."; exit 1; }
for p in leo tom nina; do runuser -u $p -- test -r $l && { echo "Now $p can read error.log too, with the telephones of the customers in it."; exit 1; }; done
echo "Mia reads her log as mia, and no program gives root away."
