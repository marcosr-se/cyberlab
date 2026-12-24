f=/root/mitigations.txt; id=$(cat /run/lab/horn)
[ -f $f ] || { echo "The horn is quiet and still answers the boats. Now write it down: I cannot find $f."; exit 1; }
grep -q "$id" $f || { echo "$f does not have the identifier of the flaw of the horn (LAB-2026-…)."; exit 1; }
python3 - "$id" $f <<'P'
import datetime as d, re, sys
flaw, name = sys.argv[1:]; today = d.date.today()
text = open(name, errors="replace").read(); found = []
for y, m, day in re.findall(r"\b(20\d\d)-(\d\d?)-(\d\d?)\b", text.replace(flaw, "")):
    try: found.append(d.date(int(y), int(m), int(day)))
    except ValueError: pass
if not found: sys.exit(print("The note has no date. Write the day when you will look at it again, like 2027-01-31.") or 1)
later = [x for x in found if x > today]
if not later: sys.exit(print("The date to look at it again has to be after today.") or 1)
if min(later) > today + d.timedelta(days=92): sys.exit(print("That is more than three months from now. With a date so far away, a mitigation stays for ever.") or 1)
if len(re.sub(r"[\d\s|:;,.-]|LAB", "", text)) < 12: sys.exit(print("The identifier and the date are there. Say also what you have done, in a few words.") or 1)
P
[ $? = 0 ] || exit 1
echo "The horn is quiet, the boats still get their answer, and the note says until when."
