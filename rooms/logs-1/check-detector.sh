s=/home/student/brute.sh
[ -f $s ] || { echo "I cannot find /home/student/brute.sh."; exit 1; }
d=$(mktemp -d); chmod 755 "$d"
bad() { for _ in $(seq "$2"); do echo "Dec 23 00:20:41 lantern sshd[41]: Failed password for mia from $1 port 5123 ssh2"; done; }
ok() { echo "Dec 23 00:21:00 lantern sshd[42]: Accepted password for mia from $1 port 5123 ssh2"; }
run() { chmod 644 "$d/log"; setpriv --reuid student --regid student --init-groups env HOME=/home/student timeout 20 bash $s "$d/log" 2>&1 | sort; }
same() { [ "$1" = "$2" ] || { echo "$3"; echo "Expected:"; echo "${2:-(nothing)}"; echo "Your script printed:"; echo "${1:-(nothing)}" | head -8; exit 1; }; }
{ bad 10.0.0.7 2; ok 10.0.0.7; bad 198.51.100.4 90; ok 10.0.0.8; } > "$d/log"
same "$(run)" "" "A normal night: somebody who mistypes twice, and an attack that does not get in. It must stay quiet."
{ bad 203.0.113.5 10; ok 203.0.113.5; bad 203.0.113.6 9; ok 203.0.113.6; bad 198.51.100.4 90; } > "$d/log"
same "$(run)" "203.0.113.5" "One address with 10 failures that gets in, and another with 9."
{ bad 203.0.113.12 30; ok 203.0.113.1; bad 192.0.2.50 25; ok 192.0.2.50; ok 192.0.2.50; bad 203.0.113.77 11; ok 203.0.113.77; } > "$d/log"
same "$(run)" "$(printf '192.0.2.50\n203.0.113.77')" "Two real attacks, one of them with two logins, and two addresses that look alike (203.0.113.1 and 203.0.113.12)."
echo "It warns about the real attacks and stays quiet on a normal night."
