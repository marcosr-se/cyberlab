"""Invents the scan of a company: machines, flaws and packages. Nothing in it is real, and the names say so (LAB-…).
gen.py FOLDER [FOLDER_FOR_PACKAGES]   writes the case and prints its answers."""
import gzip, os, random, sys
R = random.SystemRandom()
out = sys.argv[1]; os.makedirs(out + "/advisories", exist_ok=True)

used = set()
def flaw_id():
    while True:
        n = R.randint(107, 9890)
        if n not in used: used.add(n); return f"LAB-2026-{n:04d}"
low, high = lambda: round(R.uniform(.001, .08), 3), lambda: round(R.uniform(.12, .6), 3)
score = lambda a, b: round(R.uniform(a, b), 1)

# ---- the machines
off = R.choice(["attic", "sandbox", "bench", "oldshop"])
machines = {"target": ("yes", "the beacon and the horn of the boats"), "shop": ("yes", "sells lamps to customers"), "mail": ("yes", "the mail of the company"),
  "files": ("no", "the documents that everybody shares"), "payroll": ("no", "the salaries"), "intranet": ("no", "the internal website"), "backup": ("no", "the copies of every night"),
  "print": ("no", "the printers of the office"), "meteo": ("no", "collects the data of the sensors"), off: ("no", "test machine: turned off since June")}
inside = [m for m in machines if machines[m][0] == "no" and m != off]
busy = R.choice(["shop", "mail", "files", "payroll", "intranet", "meteo"])      # the most findings that matter
noisy = R.choice([m for m in ["files", "payroll", "intranet", "backup", "print", "meteo"] if m != busy])  # the most findings

# ---- the flaws
names = ["gullmail", "fogledger", "netbuoy", "kelpdb", "corkindex", "driftlog", "anchorfs", "saltcache", "oldrope", "brasskey", "foglampd", "reefproxy", "tidequeue", "buoysync",
  "wharfchat", "gullprint", "kelpcal", "sandwiki", "ropeview", "jettyfs", "shoalmap", "lampreport"]; R.shuffle(names)
def flaw(cvss, epss, package=None, installed=None, fixed=None):
    a, b = R.randint(1, 6), R.randint(0, 9); c = R.randint(0, 5)
    return dict(id=flaw_id(), package=package or names.pop(), installed=installed or f"{a}.{b}.{c}", fixed=fixed or f"{a}.{b}.{c + R.randint(1, 4)}", cvss=cvss, epss=epss)
found = []                                                       # (machine, flaw)
add = lambda m, f: found.append((m, f))
top = flaw(R.choice([9.8, 9.9, 10.0]), low()); add(off, top)
first = flaw(score(5.3, 6.7), high(), "lantern-beacon", "2.1", "2.2"); add("target", first)
horn = flaw(score(6.8, 7.4), low(), "lantern-horn", "1.0", "none"); add("target", horn)
known = [flaw(score(6.5, 8.6), high()) for _ in range(2)]        # attackers use them, but these machines are inside
hot = [flaw(score(5.0, 9.0), high()) for _ in range(5)]          # not on the list, but likely
cold = [flaw(score(2.1, 9.1), low()) for _ in range(14)]
for f in R.sample(hot, 4) + ([known[0]] if busy in inside else []): add(busy, f)
other = [m for m in machines if m not in (busy, off, "target")]
matters = {m: 0 for m in other}
def spread(f, places):
    for m in places:
        if m in matters and matters[m] < 2 and (m, f) not in found: add(m, f); matters[m] += 1
for f in known: spread(f, R.sample([m for m in inside if m != busy], R.randint(1, 2)))
for f in hot: spread(f, R.sample(other, R.randint(0, 2)))
for f in R.sample(cold, 13): add(noisy, f)
for m in machines:
    if m not in (noisy, "target"):
        for f in R.sample(cold, 2 if m == off else R.randint(3, 5)): add(m, f)

# ---- three packages of the distribution, on this machine. In one, the repair is already there under the same main number
debs = ["tidemap", "lamplog", "gullview"]; R.shuffle(debs); packages = []
for i, name in enumerate(debs):
    a, b, c = R.randint(1, 4), R.randint(0, 9), R.randint(1, 5); d = c + R.randint(3, 6); rev = R.randint(1, 4)
    f = flaw(score(8.1, 9.1) if i == 0 else score(4.2, 8.0), low(), name, f"{a}.{b}.{c}", f"{a}.{b}.{d}"); add("target", f)
    old = flaw_id()                                              # an older flaw, which is not in the scan
    v, base = f"{a}.{b}.{c}-{rev}", []
    if i < 2:
        text = f"Add the repair of {f['id']}, taken from version {a}.{b}.{d}." if i == 0 else f"Add the repair of {old}, taken from version {a}.{b}.{c + 1}."
        base.append((v + "+deb12u1", "bookworm-security; urgency=high", ["Security update.", text], "Tue, 01 Dec 2026" if i == 0 else "Tue, 22 Sep 2026"))
    base.append((v, "unstable; urgency=medium", ["New version of the authors.", "Correct two mistakes in the manual."], "Tue, 03 Jun 2025"))
    packages.append((name, base, f))
false = packages[0][2]

# ---- the files
known_ids = sorted([first["id"]] + [f["id"] for f in known] + [flaw_id() for _ in range(7)])
order = list(machines); R.shuffle(order)
rows = sorted(found, key=lambda x: (order.index(x[0]), x[1]["id"]))
with open(out + "/findings.csv", "w") as f:
    f.write("id,machine,package,installed,fixed_in,cvss,epss\n")
    for m, x in rows: f.write(f"{x['id']},{m},{x['package']},{x['installed']},{x['fixed']},{x['cvss']},{x['epss']:.3f}\n")
with open(out + "/assets.csv", "w") as f:
    f.write("machine,internet,what_it_does\n" + "".join(f"{m},{machines[m][0]},{machines[m][1]}\n" for m in order))
open(out + "/known-exploited.txt", "w").write("\n".join(known_ids) + "\n")
band = lambda s: "Low" if s < 4 else "Medium" if s < 7 else "High" if s < 9 else "Critical"
def advisory(x, affected, what, todo):
    open(f"{out}/advisories/{x['id']}.txt", "w").write(f"ADVISORY {x['id']}\n\nPackage:    {x['package']}\nSeverity:   {x['cvss']} ({band(x['cvss'])})\nAffected:   {affected}\n"
      f"Repaired:   {'version ' + x['fixed'] if x['fixed'] != 'none' else 'not yet'}\n\nWhat happens\n  {what}\n\nWhat to do\n  {todo}\n")
advisory(first, "all the versions before 2.2", "The beacon answers the word DEBUG, which was only for tests. Anybody who can\n  reach its port reads all the settings, with the key that turns the light off.",
  "Update to version 2.2. There is no other way to turn that word off.")
advisory(horn, "all the versions", "The word TEST sounds the horn, and the horn does not ask who is there.",
  "We expect a repaired version at the end of January. Until then, write test=off\n  in /etc/lantern/horn.conf and restart the horn. The boats can still ask for STATUS.")
for name, _, x in packages: advisory(x, f"all the versions before {x['fixed']}", "A file made on purpose can stop the program, or make it run something else.", f"Update to version {x['fixed']}.")
open(out + "/README.txt", "w").write("""The scan of last night: the whole company, 10 machines.

findings.csv          one line for each problem that the scanner found
                      id, machine, package, installed, fixed_in, cvss, epss
assets.csv            the machines: name, if the internet can reach it, what it does
known-exploited.txt   the flaws that attackers are already using, somewhere in the world
advisories            what the authors say about the packages of this machine, target

The flaws and the packages are invented. That is why they are called LAB-2026-…
and not CVE-2026-…: do not look for them on the internet.
""")

# ---- the packages, ready for dpkg-deb
if len(sys.argv) > 2:
    for name, news, _ in packages:
        p = f"{sys.argv[2]}/{name}"
        for d in ("DEBIAN", "usr/bin", f"usr/share/doc/{name}"): os.makedirs(f"{p}/{d}", exist_ok=True)
        open(p + "/DEBIAN/control", "w").write(f"Package: {name}\nVersion: {news[0][0]}\nArchitecture: all\nMaintainer: The Packagers <packages@debian.example>\nSection: utils\nPriority: optional\nDescription: a small tool of the station\n")
        open(f"{p}/usr/bin/{name}", "w").write(f"#!/bin/sh\necho '{name} {news[0][0].split('-')[0]}'\n"); os.chmod(f"{p}/usr/bin/{name}", 0o755)
        with gzip.open(f"{p}/usr/share/doc/{name}/changelog.Debian.gz", "wt") as g:
            for v, kind, lines, day in news: g.write(f"{name} ({v}) {kind}\n\n" + "".join(f"  * {l}\n" for l in lines) + f"\n -- The Packagers <packages@debian.example>  {day} 09:00:00 +0000\n\n")

# ---- the answers, counted again from what was written
facing = {m for m in machines if machines[m][0] == "yes"}
hits = [(m, x) for m, x in found if x["id"] in known_ids]
count, total = {}, {}
for m, x in found:
    total[m] = total.get(m, 0) + 1
    if x["id"] in known_ids or x["epss"] >= .1: count[m] = count.get(m, 0) + 1
best = sorted(count.values())[-2:]
assert [x["id"] for m, x in hits if m in facing] == [first["id"]] and best[1] > best[0] and max(count, key=count.get) == busy and max(total, key=total.get) == noisy
assert max(x["cvss"] for m, x in found if x is not top) < top["cvss"] and len(set((m, x["id"]) for m, x in found)) == len(found)
for k, v in dict(highest=off, known=len(hits), first=first["id"], machine=busy, false=false["id"]).items(): print(f"{k}={v}")
if len(sys.argv) > 2: print(f"horn={horn['id']}")
