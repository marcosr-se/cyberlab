cd /home/student/audit || exit 1
[ -s test.py ] || { echo "I cannot find ~/audit/test.py."; exit 1; }
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT; cp -R original "$d/before"; cp -R quay "$d/after"; export PYTHONDONTWRITEBYTECODE=1
run() { timeout 30 python3 test.py "$1" > "$d/out" 2>&1; }
run "$d/before"; s=$?; grep -q 'Traceback' "$d/out" && { echo "Your test breaks with the original program:"; tail -1 "$d/out"; exit 1; }
[ $s = 1 ] || { echo "With the original program, your test has to end with 1, and it ends with $s. The ticket of Boris can be read by Alba there."; exit 1; }
run "$d/after"; s=$?; [ $s = 0 ] || { echo "With the repaired program, your test has to end with 0, and it ends with $s."; tail -1 "$d/out"; exit 1; }
# a program that gives nothing to anybody is not repaired
sed 's/^def ticket(who, form):/def ticket(who, form):\n    raise Stop(403, "no")\ndef ticket_before(who, form):/' "$d/after/app.py" > "$d/x"; mv "$d/x" "$d/after/app.py"
run "$d/after"; [ $? != 0 ] || { echo "When nobody can see any ticket, not even their own, your test says that all is well."; exit 1; }
echo "Your test says no to the old program, yes to the new one, and no to one that is broken."
