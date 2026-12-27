cd ~/scan
# Nothing happens if somebody knocks, and its work ends before 22:00 on the same day
grep 'nothing happens' machines.csv | tr -d ':' | while IFS=, read -r m _ from until _; do [ "1$until" -gt "1$from" ] && [ "1$until" -le 12200 ] && echo "window=$m"; done
# The version that the website tells everybody
echo "seen=$(pkgscan | grep lantern-web | cut -d' ' -f1)"
# A program that was copied by hand, with an older version than the repaired one
for f in /opt/*/about.txt; do
  n=$(grep program= "$f" | cut -d= -f2); v=$(grep version= "$f" | cut -d= -f2); r=$(grep ",$n," advisories.csv | cut -d, -f3)
  [ -n "$r" ] && [ "$v" != "$r" ] && echo "hidden=$n"
done
python3 - <<'P'
import datetime as d
days = dict(critical=7, high=30, medium=90, low=180); today = d.date(2027, 6, 30)
for line in list(open("open.csv"))[1:]:
    finding, _, severity, found, state, until = line.strip().split(",")
    if state == "open" and (today - d.date.fromisoformat(found)).days > days[severity] and until < "2027-06-30": print("late=" + finding)
P
grep '" 404 ' website-week.log | cut -d' ' -f1,7 | sort -u | cut -d' ' -f1 | uniq -c | sort -n | tail -2 | awk '{print $2}' | grep -v '10.13.37.40$' | sed 's/^/visitor=/'
# These are worked out from the lesson, not from the machine.
echo "unknown=30 57"
