cd /home/student/disk || exit 1
[ -f timeline.py ] || { echo "I cannot find ~/disk/timeline.py."; exit 1; }
sha256sum -c hashes.txt > /dev/null 2>&1 || { echo "One of the tables has changed, and they are the evidence: sha256sum -c hashes.txt says which. Correct the program, and not the data. Stop the machine and start it to have them back."; exit 1; }
# the same program, with a small computer that nobody has seen
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; cp timeline.py "$T/"
python3 - "$T" <<'P'
import csv, sys
def put(name, rows):
    head = next(csv.reader(open(name))); w = csv.DictWriter(open(f"{sys.argv[1]}/{name}", "w", newline=""), head, restval=""); w.writeheader(); w.writerows(rows)
put("prefetch.csv", [{"ExecutableName": "LATE.EXE", "LastRun": "2027-09-14 18:00:00"}, {"ExecutableName": "EARLY.EXE", "LastRun": "2027-09-14 10:00:00"}])
put("lnk.csv", [{"SourceModified": "2027-09-14 12:00:00", "LocalPath": "C:\\tea.docx"}])
put("registry.csv", [{"Description": "USBSTOR", "KeyPath": "ROOT\\Disk&Ven_Test", "ValueData3": "Installed: 2027-01-01 08:00:00.0000000FirstInstalled: 2027-01-01 08:00:00.0000000LastConnected: 2027-09-14 11:00:00.0000000LastRemoved: 2027-09-14 17:30:00.0000000"}])
put("mft.csv", [{"ParentPath": ".\\ProgramData\\x", "FileName": "liar.exe", "Created0x10": "2020-02-02 02:02:02.0000000", "Created0x30": "2027-09-14 13:00:00.1234567", "Timestomped": "True"},
 {"ParentPath": ".\\Users\\x", "FileName": "honest.txt", "Created0x10": "2027-09-14 14:00:00.1234567", "Created0x30": "", "Timestomped": "False"}])
put("bin.csv", [{"FileName": "C:\\rubbish.txt", "DeletedOn": "2027-09-14 16:00:00"}])
put("history.csv", [{"URL": "https://five.example/", "Title": "five", "Visit Time": "14/09/2027 17:00:00"}, {"URL": "https://night.example/", "Title": "night", "Visit Time": "15/09/2027 00:30:00"}])
P
r=$(cd "$T" && timeout 20 python3 timeline.py 2>&1 < /dev/null) || { echo "The program stops with an error: $(tail -1 <<< "$r")"; exit 1; }
at() { grep -F "$1" <<< "$r" | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}' | head -1; }
for x in LATE.EXE EARLY.EXE tea.docx Ven_Test liar.exe honest.txt rubbish.txt five.example night.example; do [ -n "$(at $x)" ] || { echo "In my test, $x does not come out of your list any more, or it has no date. Everything has to be in it."; exit 1; }; done
[ "$(at EARLY.EXE)$(at tea.docx)$(at rubbish.txt)" = "2027-09-14 10:00:002027-09-14 12:00:002027-09-14 16:00:00" ] || { echo "The dates of the programs, the shortcuts or the bin have changed, and they were already in UTC. Only one of the tables has another clock."; exit 1; }
f=$(at five.example)
[ "$f" = "2027-09-14 17:00:00" ] && { echo "The browser still has the clock of the office. A page seen at 17:00 in the office is written at 17:00, and in UTC it is another hour."; exit 1; }
[ "$f" = "2027-09-14 15:00:00" ] || { echo "A page seen at 17:00 in the office, in September, comes out at ${f#* }. In which direction, and how many hours?"; exit 1; }
[ "$(at night.example)" = "2027-09-14 22:30:00" ] || { echo "A page seen at half past midnight belongs, in UTC, to the day before. Yours says $(at night.example)."; exit 1; }
[ "$(at liar.exe)" = "2020-02-02 02:02:02" ] && { echo "The file with the false date is still in 2020. The MFT has a second date for it."; exit 1; }
[ "$(at liar.exe)" = "2027-09-14 13:00:00" ] || { echo "The file with two dates comes out at $(at liar.exe), and it is none of the two that I expected."; exit 1; }
[ "$(at honest.txt)" = "2027-09-14 14:00:00" ] || { echo "A normal file, with only one date, comes out at $(at honest.txt) and it should be 2027-09-14 14:00:00."; exit 1; }
o=$(grep -oE '^[^0-9]*[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}' <<< "$r" | grep -oE '[0-9]{4}-.*')
[ "$o" = "$(sort <<< "$o")" ] || { echo "The clocks are right, but the list is not in order of time."; exit 1; }
echo "One clock, the real dates, and everything in order."
