"""Invents the case of the scanner: machines, flaws, packages, deadlines and a week of the website. Nothing in it is real.
gen.py FOLDER [FOLDER_FOR_PACKAGES]   writes the case and prints its answers."""
import datetime as d, gzip, os, random, sys
R = random.SystemRandom()
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
put = lambda name, text: open(f"{out}/{name}", "w").write(text)
used = set()
def flaw_id():
    while True:
        n = R.randint(107, 9890)
        if n not in used: used.add(n); return f"LAB-2027-{n:04d}"
score = lambda a, b: f"{R.uniform(a, b):.1f}"

# ---- which machine may be scanned on Tuesday from 22:00 to 24:00: exactly one
hour = lambda h: f"{h:02d}:{R.choice(['00', '30'])}"
free = [("payroll", "the salaries"), ("intranet", "the internal website"), ("mail", "the mail of the company"), ("files", "the documents of everybody"), ("meteo", "collects the data of the sensors")]
R.shuffle(free)
rows = [(*free[0], hour(R.randint(6, 8)), hour(R.randint(18, 20)), "nothing happens"),
  (*free[1], hour(R.randint(20, 21)), "06:00", "nothing happens"), (*free[2], hour(R.randint(9, 11)), "23:30", "nothing happens"),
  ("shop", "sells lamps to the whole world", "00:00", "24:00", "nothing happens"), ("cutter", "cuts the glass since 2004", "06:00", hour(R.randint(17, 19)), "it stops in the middle of a cut"),
  ("printer", "the labels of the boxes", hour(7), hour(R.randint(17, 19)), "it prints pages full of rubbish"), ("door", "opens the warehouse", hour(6), hour(20), "nobody knows. Its owner is on holiday")]
R.shuffle(rows)
put("machines.csv", "machine,what_it_does,works_from,works_until,if_somebody_knocks\n" + "".join(",".join(r) + "\n" for r in rows))

# ---- the packages and the flaws
names = ["gullmail", "fogledger", "netbuoy", "kelpdb", "corkindex", "driftlog", "anchorfs", "saltcache", "brasskey", "reefproxy", "tidemap", "lamplog", "gullview", "kelpcal", "ropeview", "shoalmap"]; R.shuffle(names)
def version(): return [R.randint(1, 4), R.randint(0, 9), R.randint(1, 5)]
dots = lambda v: ".".join(map(str, v))
later = lambda v: [v[0], v[1], v[2] + R.randint(2, 5)]
web = dict(id=flaw_id(), name="lantern-web", old=[1, 4, 2], new=[1, 4, 9], cvss=score(5.3, 6.8), used="yes")
def tool(cvss): v = version(); return dict(id=flaw_id(), name=names.pop(), old=v, new=later(v), cvss=cvss, used="no")
real, false, clean = tool(score(7.1, 8.0)), tool(score(8.8, 9.6)), tool(score(4.1, 9.0))
hand, fine = tool(score(7.0, 8.9)), tool(score(5.0, 8.9))      # two programs that somebody copied by hand
other = names.pop()                                              # and one more, without any known flaw
feed = [web, real, false, clean, hand, fine] + [tool(score(3.0, 9.0)) for _ in range(6)]
for x in feed[6:]:
    if R.random() < .3: x["used"] = "yes"
R.shuffle(feed)
put("advisories.csv", "finding,package,repaired_in,cvss,already_used\n" + "".join(f"{x['id']},{x['name']},{dots(x['new'])},{x['cvss']},{x['used']}\n" for x in feed))
rev = R.randint(1, 4)
versions = {"lantern-web": "1.4.2-1", real["name"]: f"{dots(real['old'])}-{rev}", false["name"]: f"{dots(false['old'])}-{rev}+deb12u1", clean["name"]: f"{dots(clean['new'])}-1"}

# ---- what is still open, and its deadline
today, limit = d.date(2027, 6, 30), dict(critical=7, high=30, medium=90, low=180)
back = lambda n: today - d.timedelta(n)
machines = [r[0] for r in rows]
table = []
def finding(severity, days, state="open", until=""): table.append((flaw_id(), R.choice(machines), severity, back(days).isoformat(), state, until)); return table[-1][0]
sure = lambda s: R.randint(2, limit[s] - 2)
for s in ("critical", "high", "high", "medium", "medium", "low"): finding(s, sure(s))
finding("critical", R.randint(12, 30), "closed"); finding("medium", R.randint(100, 140), "closed")
finding("high", R.randint(40, 70), until=(today + d.timedelta(R.randint(20, 60))).isoformat())   # late, with an exception in force
finding("low", R.randint(150, 175))                              # the oldest, and in time
late = finding(*R.choice([("high", R.randint(45, 80)), ("medium", R.randint(97, 125))]), until=(today - d.timedelta(R.randint(5, 25))).isoformat())
table.sort(key=lambda r: r[3])
put("open.csv", "finding,machine,severity,found,state,exception_until\n" + "".join(",".join(r) + "\n" for r in table))

# ---- a week of the website: people, an old bookmark, our scanner, and somebody else
people = R.sample(range(60, 99), 7); bookmark = people.pop(); visitor = R.randint(45, 58)
pages = ["/", "/", "/", "/prices", "/hours", "/lamps/blue", "/lamps/reading", "/lamps/garden"]
doors = ["/admin", "/login", "/backup.zip", "/old", "/test", "/config", "/phpinfo.php", "/.git/config", "/.env", "/db.sql", "/console", "/private", "/api", "/users", "/server-status", "/wp-login.php", "/manager/html", "/cgi-bin/", "/dump.sql",
  "/site.bak", "/debug", "/logs", "/tmp", "/upload", "/setup", "/install", "/web.config", "/.svn/entries", "/robots.txt", "/panel", "/secret", "/keys", "/shell", "/portal", "/dev", "/beta", "/staging", "/export", "/reports", "/invoices"]
browser, scanner = "Mozilla/5.0 (X11; Linux x86_64) Firefox/128.0", "LanternScan/2.1 (questions: Ada, extension 12)"
log = []
def visit(at, ip, path, code, agent): log.append((at, f'10.13.37.{ip} - - [{at:%d/%b/%Y:%H:%M:%S} +0000] "GET {path} HTTP/1.1" {code} {R.randint(60, 900)} "-" "{agent}"\n'))
for day in range(24, 31):
    if day == 30: break
    base = d.datetime(2027, 6, day, 8)
    for _ in range(R.randint(90, 120)): visit(base + d.timedelta(seconds=R.randint(0, 12 * 3600)), R.choice(people), R.choice(pages), 200, browser)
    for _ in range(R.randint(14, 20)): visit(base + d.timedelta(seconds=R.randint(0, 12 * 3600)), bookmark, "/prices-2019.html", 404, browser)
    for _ in range(3): visit(base + d.timedelta(seconds=R.randint(0, 12 * 3600)), R.choice(people), R.choice(["/favicon.ico", "/lamps/blu"]), 404, browser)
def scan(ip, start, step, some):
    at = start
    for p in some: at += d.timedelta(seconds=R.randint(*step)); visit(at, ip, p, 404, scanner)
night = d.datetime(2027, 6, 29, 22)                               # the last Tuesday
scan(40, night + d.timedelta(seconds=R.randint(60, 300)), (1, 3), doors)
scan(visitor, night + d.timedelta(minutes=R.randint(20, 40)), (20, 70), R.sample(doors, R.randint(24, 32)))
log.sort(key=lambda x: x[0])
put("website-week.log", "".join(l for _, l in log))

put("exceptions.txt", "finding | false positive, or exception | the proof, or the reason | who answers for it | look again on\n")
put("README.txt", """THE SCAN OF THIS MONTH

machines.csv       the machines, their hours, and what happens if somebody knocks
advisories.csv     the list of flaws that pkgscan uses
guide.txt          our guide for a Linux server
exceptions.txt     what we do NOT repair, and why. Today it only has its first line
open.csv           what is still open from other months, in the whole company
website-week.log   who has visited the website, from the 24th to the 29th of June

The flaws and the packages are invented: that is why they are called LAB-2027-…
and not CVE-2027-…. Lynis, dpkg, nmap and SSH are the real ones.
""")

# ---- the packages, ready for dpkg-deb, and the programs that no package brought
if len(sys.argv) > 2:
    debs = sys.argv[2]
    def pack(where, name, v, news, files):
        p = f"{debs}/{where}/{name}"
        for folder in ("DEBIAN", f"usr/share/doc/{name}"): os.makedirs(f"{p}/{folder}", exist_ok=True)
        open(p + "/DEBIAN/control", "w").write(f"Package: {name}\nVersion: {v}\nArchitecture: all\nMaintainer: The Packagers <packages@debian.example>\nSection: utils\nPriority: optional\nDescription: {'the shop window' if name == 'lantern-web' else 'a small tool of the shop'}\n")
        for path, text in files.items():
            os.makedirs(os.path.dirname(f"{p}/{path}"), exist_ok=True); open(f"{p}/{path}", "w").write(text); os.chmod(f"{p}/{path}", 0o755)
        with gzip.open(f"{p}/usr/share/doc/{name}/changelog.Debian.gz", "wt") as g:
            for nv, kind, line, day in news: g.write(f"{name} ({nv}) {kind}\n\n  * {line}\n\n -- The Packagers <packages@debian.example>  {day} 09:00:00 +0000\n\n")
    source = open("/lab/web.py").read()
    def website(v): return "".join(l.replace("  # only 1.4.2", "") for l in source.replace("@VERSION@", v).splitlines(True) if v == "1.4.2" or "# only 1.4.2" not in l)
    first = lambda v: (v, "unstable; urgency=medium", "New version of the authors.", "Tue, 03 Nov 2026")
    pack("now", "lantern-web", "1.4.2-1", [first("1.4.2-1")], {"usr/lib/lantern/web.py": website("1.4.2")})
    pack("new", "lantern-web", "1.4.9-1", [("1.4.9-1", "unstable; urgency=high", f"New version of the authors. The page /status is gone ({web['id']}).", "Tue, 15 Jun 2027"), first("1.4.2-1")], {"usr/lib/lantern/web.py": website("1.4.9")})
    program = lambda name, v: {f"usr/bin/{name}": f"#!/bin/sh\necho '{name} {v}'\n"}
    pack("now", real["name"], versions[real["name"]], [first(versions[real["name"]])], program(real["name"], dots(real["old"])))
    pack("new", real["name"], f"{dots(real['new'])}-1", [(f"{dots(real['new'])}-1", "unstable; urgency=high", f"New version of the authors, with the repair of {real['id']}.", "Tue, 08 Jun 2027"), first(versions[real["name"]])], program(real["name"], dots(real["new"])))
    pack("now", false["name"], versions[false["name"]], [(versions[false["name"]], "bookworm-security; urgency=high", f"Add the repair of {false['id']}, taken from version {dots(false['new'])}.", "Tue, 01 Jun 2027"), first(f"{dots(false['old'])}-{rev}")], program(false["name"], dots(false["old"])))
    pack("now", clean["name"], versions[clean["name"]], [first(versions[clean["name"]])], program(clean["name"], dots(clean["new"])))
    for name, v in ((hand["name"], dots(hand["old"])), (fine["name"], dots(fine["new"])), (other, dots(version()))):
        os.makedirs(f"/opt/{name}", exist_ok=True)
        open(f"/opt/{name}/about.txt", "w").write(f"program={name}\nversion={v}\nCopied by hand by Tom, in 2025\n")

# ---- the answers, worked out again from what was written
may = [r[0] for r in rows if r[4] == "nothing happens" and (r[3] > r[2]) and r[3] <= "22:00"]
over = [r[0] for r in table if r[4] == "open" and (today - d.date.fromisoformat(r[3])).days > limit[r[2]] and not (r[5] and r[5] >= today.isoformat())]
asked = {}
for _, l in log:
    if '" 404 ' in l: asked.setdefault(l.split()[0], set()).add(l.split()[6])
many = [ip for ip, s in asked.items() if len(s) > 10]
assert may == [free[0][0]] and over == [late] and sorted(many) == sorted(["10.13.37.40", f"10.13.37.{visitor}"]) and len({x["name"] for x in feed}) == len(feed)
for k, v in dict(window=free[0][0], seen=web["id"], hidden=hand["name"], late=late, visitor=f"10.13.37.{visitor}").items(): print(f"{k}={v}")
if len(sys.argv) > 2:
    print(f"case={false['id']};{false['name']};{versions[false['name']]};{web['id']};{real['id']};{real['name']};{dots(real['new'])}-1")
