python3 - "$(cat /run/lab/case)" <<'P'
import datetime as d, re, sys
false, name, version, web, real, *_ = sys.argv[1].split(";")
def no(text): print(text); sys.exit(1)
try: lines = open("/root/scan/exceptions.txt", errors="replace").read().splitlines()
except OSError: no("I cannot find /root/scan/exceptions.txt.")
rows = [[c.strip() for c in l.strip().strip("|").split("|")] for l in lines if l.strip()]
rows = [r for r in rows if r and not r[0].lower().startswith("finding")]
if not rows: no("The file only has its first line. It needs one line for the false positive, and another one for the exception.")
for r in rows:
    if len(r) != 5 or not all(r): no(f"Every line needs five columns, with | between them, and nothing empty. Look at this one: {' | '.join(r)[:80]}")
    if web in r[0] or real in r[0]: no(f"{web if web in r[0] else real} is a real flaw, and it has an update. That one is repaired, not written here.")
kind = lambda r: r[1].lower()
f = [r for r in rows if false in r[0]]
if not f:
    other = [r[0] for r in rows if "false" in kind(r)]
    no(f"{other[0]} is not the false positive." if other else "I do not see the false positive. Its first column is the number of the finding, LAB-2027-….")
if "false" not in kind(f[0]): no("That finding is not an exception: the flaw is not here. The second column has to say: false positive")
if version not in f[0][2] and "deb12u1" not in f[0][2]: no("The false positive has no proof. Whoever reads it needs the whole version that is installed, with its ending.")
e = [r for r in rows if "tcpforwarding" in r[0].lower().replace(" ", "") or "5.4" in r[0]]
if not e: no("The false positive is right. Now the exception: the rule of the guide that we leave for later. Its first column is AllowTcpForwarding.")
if "exception" not in kind(e[0]): no("AllowTcpForwarding is really open, so it is not a false positive. The second column has to say: exception")
if len(re.sub(r"[^A-Za-z]", "", e[0][2])) < 8: no("Say why AllowTcpForwarding stays open, in a few words.")
if "nina" not in e[0][3].lower(): no("NOTES.txt says who is responsible for the copies. That is the person who answers for this exception.")
def day(r):
    m = re.search(r"\b(20\d\d)-(\d\d?)-(\d\d?)\b", r[4])
    try: return m and d.date(*map(int, m.groups()))
    except ValueError: return None
for r, limit in ((e[0], d.date(2027, 9, 30)), (f[0], d.date(2028, 6, 30))):
    when = day(r)
    if not when: no(f"The line of {r[0]} needs a date at the end, like 2027-08-31.")
    if when <= d.date(2027, 6, 30): no(f"In this room today is 30 June 2027. The date of {r[0]} has to be after that.")
    if when > limit: no(f"The date of {r[0]} is too far away. " + ("The new program comes in August: look at it again in September at the latest." if r is e[0] else "Look at it again within a year."))
print("One line with its proof, and another one with its reason, its person and its end. Next month nobody loses a morning.")
P
