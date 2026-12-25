import json, os, random, sys
from datetime import datetime, timedelta
out = sys.argv[1]
for d in ("1-before/records", "1-before/rules", "2-case", "3-answer"): os.makedirs(f"{out}/{d}", exist_ok=True)
os.chdir(out)
R = random.SystemRandom()
def save(name, lines): open(name, "w").write("\n".join(lines) + "\n")
H, M, S = (lambda n: timedelta(hours=n)), (lambda n: timedelta(minutes=n)), (lambda n: timedelta(seconds=n))
D = lambda n: timedelta(days=n)
z = lambda t: f"{t:%Y-%m-%dT%H:%M:%SZ}"
s = lambda t: f"{t:%Y-%m-%d %H:%M:%S}"

# ---- the company ----
WEB, FILES, LOGS = "10.13.37.20", "10.13.37.10", "10.13.37.30"
nums = R.sample(range(3, 250), 40)
def ip(net): return f"{net}.{nums.pop()}"
people = ["sara", "omar", "nuno"]; R.shuffle(people); broken, traveller, calm = people   # who can enter web with a password
home = {p: ip("192.0.2") for p in people + ["hugo"]}
printers, bank, updates = ip("198.51.100"), ip("192.0.2"), ip("192.0.2")
evil, drop, robot, scanner, hammer, hotel = ip("203.0.113"), ip("198.51.100"), ip("198.51.100"), ip("203.0.113"), ip("203.0.113"), ip("192.0.2")
customers = [f"100.64.{R.randint(1, 250)}.{R.randint(2, 250)}" for _ in range(60)]
ahead = R.choice([n for n in range(47, 114) if not 57 <= n <= 63])      # minutes that the clock of files is ahead
local = lambda t: t + M(ahead)
programs = ["maps", "photos", "stock"]; R.shuffle(programs)
early, middle, late = programs                                          # the order in which they work each night
at = {early: M(R.randint(8, 25)), middle: H(1) + M(R.randint(12, 28)), late: H(4) + M(R.randint(31, 55))}
used = R.choice([early, late])                                          # whose key the stranger takes
folders = ["customers", "orders", "invoices", "subscribers"]; R.shuffle(folders); left, looked = folders[:2]
ghost = R.choice(["support", "helper", "monitor", "service"]) + str(R.randint(2, 9))
task = R.choice(["fonts-update", "clean-cache", "disk-check", "time-check"])
nest = "/var/tmp/." + R.choice(["fonts", "cache", "icons"]); prog = R.choice(["keeper", "updater", "helper"])

class Week:
    """The records of some days, in the way in which each machine writes them."""
    def __init__(self, first, days):
        self.first, self.days = first, days
        self.r = {n: [] for n in ("web-access.log", "web-auth.log", "files-auth.log", "files-cron.log", "logs-auth.log", "logs-disk.log", "flows.log")}
        for d in range(days): self.normal(first + D(d))
    def add(self, name, t, text): self.r[name].append((t, text))
    def visit(self, t, who, method, page, status, size=None): self.add("web-access.log", t, f"{z(t)} {who} {method} {page} {status} {size or R.randint(700, 9000)}")
    def flow(self, t, a, b, port, secs, sent, got):
        if secs in (22, 443): secs += 1                                      # so that a search for a port only finds ports
        self.add("flows.log", t, f"{s(t)} {a} {b} {port} {secs} {sent} {got}")
    def web_in(self, t, who, address, how="password", ok=True):
        text = f"Accepted {how} for {who}" if ok else f"Failed password for {who}"
        self.add("web-auth.log", t, f"{z(t)} web sshd[{R.randint(700, 9000)}]: {text} from {address} port {R.randint(32000, 60000)} ssh2" + (f": {who}@meridian" if how == "publickey" else ""))
    def jump(self, t, who, secs, sent, got):
        """From web to files: the router writes it in UTC, and files with its own clock."""
        self.flow(t, "web", "files", 22, secs, sent, got)
        key = f"{who}@meridian" if who == "hugo" else f"{who}@web"
        self.add("files-auth.log", t, f"{s(local(t))} files sshd[{R.randint(700, 9000)}]: Accepted publickey for {who} from {WEB} port {R.randint(32000, 60000)} ssh2: {key}")
    def sudo(self, t, who, command, tty="pts/0"): self.add("files-auth.log", t, f"{s(local(t))} files sudo: {who} : TTY={tty} ; PWD=/home/{who} ; USER=root ; COMMAND={command}")
    def cron(self, t, command): self.add("files-cron.log", t, f"{s(local(t))} files CRON[{R.randint(700, 9000)}]: (root) CMD ({command})")
    def normal(self, day):
        some = lambda a, b: day + S(R.randint(a * 3600, b * 3600))
        work = day.weekday() < 5
        for _ in range(R.randint(110, 150)):
            self.visit(some(6, 23), R.choice(customers), "GET", R.choice(["/", "/maps", "/maps/alps", "/compasses", "/contact", "/basket"]), 200)
        for _ in range(R.randint(10, 16)):   # customers who log in, and sometimes write it wrong
            c, t = R.choice(customers), some(7, 22)
            for k in range(R.choice([0, 0, 0, 1, 2])): self.visit(t + S(k * 9), c, "POST", "/login", 401, 612)
            self.visit(t + S(31), c, "POST", "/login", 302, 0)
        for page in R.sample(["/backup.zip", "/old/site.zip", "/old/config.bak", "/.env", "/admin", "/test", "/db.sql", "/phpinfo.php"], 5): self.visit(some(0, 23), scanner, "GET", page, 404, 153)
        for _ in range(R.randint(25, 45)): self.web_in(some(0, 23), R.choice(["root", "admin", "test", "oracle", "ubuntu", "git"]), robot, ok=False)
        if work:
            for p in people:
                if p == traveller and self.days > 7 and self.first + D(3) <= day <= self.first + D(6): continue    # that one is away
                t = some(8, 15); wrong = R.random() < .3
                if wrong: self.web_in(t, p, home[p], ok=False)
                self.web_in(t + S(8), p, home[p])
            t = day + H(R.randint(8, 14)) + S(R.randint(0, 3500)); self.web_in(t, "hugo", home["hugo"], "publickey")
            t += S(R.randint(40, 200)); self.jump(t, "hugo", R.randint(300, 2400), R.randint(9000, 70000), R.randint(20000, 300000)); self.sudo(t + S(70), "hugo", R.choice(["/usr/bin/apt-get upgrade", "/usr/bin/less /var/log/auth.log", "/usr/local/sbin/station restart tasks"]))
            self.add("logs-auth.log", t, f"{z(t + S(400))} logs sshd[{R.randint(700, 9000)}]: Accepted publickey for hugo from {WEB} port {R.randint(32000, 60000)} ssh2: hugo@meridian")
        for p in programs:
            t = day + at[p] + S(R.randint(0, 59)); self.jump(t, p, R.randint(8, 50), R.randint(20000, 900000), R.randint(20000, 900000)); self.sudo(t + S(3), p, f"/usr/bin/cp /srv/files/{p}.csv /home/{p}/", "unknown")
        # what files does alone. Its cron looks at its own clock
        t = day + H(3) - M(ahead) + S(1); self.cron(t, "/opt/meridian/nightly.sh"); self.flow(t + S(20), "files", "logs", 22, R.randint(400, 700), R.randint(700_000_000, 760_000_000), R.randint(40000, 60000))
        self.add("logs-auth.log", t + S(20), f"{z(t + S(20))} logs sshd[{R.randint(700, 9000)}]: Accepted publickey for copies from {FILES} port {R.randint(32000, 60000)} ssh2: root@files")
        for h in range(24): self.cron(day + H(h) + M(17) - M(ahead) + S(1), "run-parts /etc/cron.hourly")
        for m in ("web", "files"): self.flow(day + S(2 if m == "web" else 3), m, "logs", 5514, 86000, R.randint(900_000, 2_000_000), 0)
        for _ in range(R.randint(9, 15)): self.flow(some(7, 22), "web", bank, 443, R.randint(1, 3), R.randint(900, 1500), R.randint(600, 900))
        self.flow(day + H(5) + S(R.randint(0, 900)), "files", updates, 443, R.randint(20, 90), R.randint(9000, 20000), R.randint(8_000_000, 90_000_000))
        if day.weekday() == 3: self.flow(day + H(15) + S(R.randint(0, 3000)), "files", printers, 443, R.randint(900, 1500), R.randint(1_900_000_000, 2_200_000_000), R.randint(200_000, 400_000))
        if day.weekday() == 0: self.add("logs-disk.log", day + H(6), f"{z(day + H(6) + S(R.randint(1, 50)))} logs disk: {R.randint(31, 58)} % full, no errors")
    def write(self, folder, silent=None, since=None, end=None):
        for name, rows in self.r.items():
            keep = [x for t, x in sorted(rows, key=lambda r: r[0]) if (end is None or t < end) and not (name == silent and t > since)]
            save(f"{folder}/{name}", (["day hour from to port seconds sent received"] if name == "flows.log" else []) + keep)

# ---- act 1: a normal week, and one record that has stopped ----
oct18 = datetime(2027, 10, 18); w = Week(oct18, 7)
silent = R.choice(["web-access.log", "web-auth.log", "files-cron.log", "logs-auth.log"])
w.write("1-before/records", silent, oct18 + D(R.choice([2, 3])) + H(R.randint(9, 20)) + M(R.randint(1, 59)))
save("1-before/inventory.csv", ["file,machine,what it has,how often",
 "web-access.log,web,the visits to the website,all day", "web-auth.log,web,who logs in by SSH and who fails,every hour",
 "files-auth.log,files,who logs in by SSH and what they do with sudo,every night", "files-cron.log,files,the scheduled tasks that start,every hour",
 "logs-auth.log,logs,who logs in by SSH,every night", "logs-disk.log,logs,how full the disk is,on Mondays",
 "flows.log,logs,the conversations between the machines and with the outside,all day"])
save("1-before/README.txt", f"""MERIDIAN, maps and compasses. The week from Monday 18 to Sunday 24 October 2027.

  inventory.csv   the seven records, and how often each one writes something
  records/        the seven files, as they are on logs
  rules/          two days of programs, and the rules of detection

THE CLOCKS
  web and logs    UTC. The Z at the end says it. flows.log is written by logs, so it is UTC too
  files           nobody knows. Somebody set it by hand, years ago

WHO TALKS TO WHOM
  web to files    port 22: three programs, maps, photos and stock, once each night. And Hugo, by day
  web, files      send their records to logs, port 5514, all day
  files to logs   port 22: the copy of the night
  files to {updates}, port 443: the updates
  files to {printers}, port 443: the printers. On Thursdays, the drawings of the maps
  web to {bank}, port 443: the bank""".split("\n"))

# ---- act 1: the rules ----
t0 = datetime(2027, 10, 20)
def P(host, user, parent, program, command): return dict(time=z(t0 + S(R.randint(0, 86000))), host=host, user=user, parent=parent, program=program, command=command)
def usual():
    r = [P("web", "www", "/usr/bin/java", "/bin/sh", "sh -c /opt/shop/small-photos.sh") for _ in range(R.randint(30, 50))]
    r += [P("web", "www", "/usr/bin/java", "/usr/bin/convert", f"convert map-{R.randint(1, 900)}.png small.png") for _ in range(30)]
    for _ in range(160): r.append(P(R.choice(["web", "files"]), R.choice(["hugo", "elena"]), "/bin/bash", *R.choice([("/usr/bin/ls", "ls -la /srv/files"), ("/usr/bin/less", "less /srv/files/README"), ("/usr/bin/grep", "grep ERROR app.log")])))
    for _ in range(24): r.append(P("files", "root", "/usr/sbin/cron", "/bin/sh", "sh -c 'run-parts /etc/cron.hourly'"))
    r += [P("files", "root", "/opt/meridian/nightly.sh", "/usr/bin/tar", f"tar -czf /srv/copies/{f}.tgz /srv/files/{f}") for f in sorted(folders)]
    r += [P("files", "elena", "/bin/bash", "/usr/bin/tar", R.choice(["tar -czf notes.tgz /home/elena/notes", "tar -tzf notes.tgz"])) for _ in range(6)]
    return r
def rows(name, r): r.sort(key=lambda x: x["time"]); save(f"1-before/rules/{name}", [json.dumps(dict(id=i, **x)) for i, x in enumerate(r)])
rows("normal-process.jsonl", usual())
play = [P("web", "www", "/usr/bin/java", "/bin/sh", c) for c in R.sample(["sh -c id", "sh -c 'uname -a'", "sh -c 'ls /home'", "sh -c 'cat /etc/passwd'"], R.randint(2, 3))]
play += [P("web", "www", "/usr/bin/java", "/bin/sh", "sh -c '/opt/shop/small-photos.sh; id'")]
play += [P("files", "root", "/usr/bin/sudo", "/usr/bin/tar", f"tar -czf /tmp/x.tgz /srv/files/{R.choice(folders)}"), P("files", "root", "/bin/bash", "/usr/bin/tar", f"tar -czf /tmp/y.tgz /srv/files/{R.choice(folders)}")]
rows("attack-process.jsonl", usual() + play)
save("1-before/rules/shell.yml", """title: The website starts a shell
logsource:
  category: process
detection:
  selection:
    parent|endswith: '/java'
    program|endswith:
      - '/sh'
      - '/bash'
  condition: selection
level: high""".split("\n"))

# ---- act 2: from Monday 8 to Thursday 18 November ----
nov8 = datetime(2027, 11, 8); seen = datetime(2027, 11, 18, 8, 12); w = Week(nov8, 11)
d = R.choice([1, 2])
first = nov8 + D(d) + H(R.randint(2, 3)) + S(R.randint(300, 3300))                # the first time, quiet
cross = nov8 + D(d + 2) + at[middle] + M(ahead) + S(R.randint(5, 50))             # two nights later, from web to files. With the clock of files, it looks like the middle program
second = cross - M(R.randint(4, 9)) - S(R.randint(0, 50))
how = R.choice("ABC")
if how == "A":
    n = R.randint(14, 40)
    for k in range(n): w.web_in(first - S(21 * (n - k) + R.randint(0, 9)), broken, evil, ok=False)
    w.visit(first - M(31), evil, "GET", "/", 200); w.visit(first - M(30), evil, "GET", "/contact", 200)
elif how == "B":
    n = R.randint(60, 140); t = first - M(9) - S(6 * n)
    w.visit(t - S(40), evil, "GET", "/login", 200)
    for k in range(n): w.visit(t + S(6 * k + R.randint(0, 4)), evil, "POST", "/login", 401, 612)
    w.visit(t + S(6 * n), evil, "POST", "/login", 302, 0)
else:
    t = first - M(R.randint(14, 25)); f = R.choice(["/old/shop-2024.zip", "/old/settings.bak", "/old/deploy.txt"])
    for k, page in enumerate(["/backup.zip", "/site.zip", "/old/", f]): w.visit(t + S(11 * k), evil, "GET", page, 200 if page == f else 403 if page == "/old/" else 404, R.randint(2100, 9900) if page == f else 153)
# somebody else tries passwords on the website for hours, and gets nothing
t = nov8 + D(d) + S(R.randint(100, 3000))
for k in range(R.randint(180, 260)): w.visit(t + S(17 * k + R.randint(0, 9)), hammer, "POST", "/login", 401, 612)
w.web_in(first, broken, evil); w.web_in(second, broken, evil)
secs = R.randint(2300, 3400); w.jump(cross, used, secs, R.randint(300_000, 700_000), R.randint(100_000, 300_000))
o = R.randint(0, 40); step = lambda m, c: w.sudo(cross + M(m) + S(o), used, c)
step(1, "/usr/bin/ls /srv/files"); step(3, f"/usr/bin/ls /srv/files/{looked}"); step(5, f"/usr/bin/mkdir {nest}"); step(6, f"/usr/bin/tar -czf {nest}/a.tgz /srv/files/{left}")
step(14, f"/usr/sbin/useradd -m -G sudo {ghost}"); step(17, "/usr/bin/nano /home/hugo/.ssh/authorized_keys"); step(21, f"/usr/bin/cp /home/{used}/{prog} {nest}/{prog}"); step(23, f"/usr/bin/nano /etc/cron.d/{task}")
t = cross + M(24)                                                                 # from then on, every ten minutes of its own clock
t = t - M((local(t).minute) % 10) + M(10) - S(t.second) + S(1); begins = t
while t < seen + H(2): w.cron(t, f"flock -n {nest}/lock {nest}/{prog}"); t += M(10)
total = 0
for k in range(R.randint(3, 5)):                                                  # what leaves, one piece each night
    n = R.randint(61_000_000, 188_000_000); total += n
    w.flow(begins + D(k) + (M(R.randint(3, 25)) if k == 0 else M(R.randint(-50, 70))) + S(R.randint(0, 50)), "files", drop, 443, R.randint(300, 900), n, R.randint(20000, 60000))
# two innocents: Hugo on Saturday night, and the one who is away
sat = nov8 + D(5) + H(22) + S(R.randint(600, 3000)); w.web_in(sat, "hugo", home["hugo"], "publickey"); w.jump(sat + S(90), "hugo", R.randint(3500, 5000), R.randint(100_000, 300_000), R.randint(300_000, 700_000))
w.sudo(sat + M(6), "hugo", "/usr/sbin/useradd -m pablo"); w.sudo(sat + M(15), "hugo", "/usr/bin/tar -czf /home/hugo/drawings.tgz /srv/files/drawings"); w.sudo(sat + M(31), "hugo", "/usr/bin/nano /home/pablo/.ssh/authorized_keys")
for k in (3, 4, 5): w.web_in(nov8 + D(k) + H(23) + S(R.randint(0, 3000)), traveller, hotel)
w.write("2-case", end=seen)
save("2-case/calendar.txt", f"""What the people of Meridian were doing, from Monday 8 to Thursday 18 November 2027.

  every Thursday   the drawings go to the printers, at three in the afternoon
  11 to 14         {traveller} is at the fair of Turin. Sends the orders to web at night, from the hotel
  Saturday 13      Hugo works at night, from home: an account for Pablo, who starts on Monday
  the others       at their desks, by day""".split("\n"))
save("2-case/README.txt", """On Thursday 18 November 2027, at 08:12 UTC, a customer of Meridian calls Iris, the director.
A stranger has written to him, and knows his name, his address and what he likes.

These are the seven records, from Monday 8 until that call. The inventory of act 1 says what each one has.
The clock of files is still wrong, and by the same number of minutes. Nobody has dared to touch it.
Who talks to whom is in ../1-before/README.txt, and what people were doing, in calendar.txt.""".split("\n"))

# ---- act 3: a week of alerts for the playbook ----
mon = datetime(2027, 11, 29); A = []; strangers = [ip("203.0.113") for _ in range(4)]; cloud = [f"100.65.{R.randint(1, 250)}.{k}" for k in R.sample(range(2, 250), 24)]
def alert(t, address, sent):
    a = dict(time=z(t), rule="new destination", machine=R.choice(["web", "files"]), address=address, sent=sent)
    if address is None: del a["address"]
    A.append(a)
for k, a in enumerate(strangers):
    t = mon + D([0, 1, 4, 5][k]) + H(R.randint(1, 4)) + M(R.randint(0, 59))
    for j in range(3): alert(t + H(8 * j), a, R.randint(1_000_000, 90_000_000))
alert(mon + D(3) + H(15) + M(R.randint(1, 50)), printers, 2_000_000_000 + R.randint(1, 90_000_000)); alert(mon + D(2) + H(5) + M(R.randint(1, 50)), updates, R.randint(9000, 20000)); alert(mon + D(1) + H(12) + M(R.randint(1, 50)), bank, R.randint(900, 1500))
t = mon + D(2) + H(10) + M(R.randint(0, 40))
for k, a in enumerate(cloud): alert(t + S(20 * k + R.randint(0, 9)), a, R.randint(2000, 9000))
alert(mon + D(3) + H(2) + M(R.randint(1, 50)), None, R.randint(1000, 9000))
A.sort(key=lambda a: a["time"]); save("3-answer/alerts.jsonl", [json.dumps(a) for a in A])
save("3-answer/.truth.json", [json.dumps(dict(strangers=strangers, cloud=cloud))])
save("3-answer/ours.csv", ["address,who", f"{printers},the printers: the drawings of the maps", f"{bank},the bank", f"{updates},the updates", f"{LOGS},logs"])
save("3-answer/playbook.py", '''# What the machine does when web or files calls an address for the first time.
# alert["machine"], alert["address"], alert["sent"]: who called, whom, and how many bytes went out
def answer(alert, do):
    do.wake("A new destination")'''.split("\n"))
save("3-answer/handover.txt", f"""The case of act 2, in short. For whoever has started the machine again since then.

  first time on web      {s(first)} UTC, as {broken}, from {evil}
  from web to files      {s(cross)} UTC, with the key of {used}
  what they packed       /srv/files/{left}
  what left              {total} bytes, to {drop}
  what else they did     look at the lines of sudo of {used}, in ../2-case/files-auth.log""".split("\n"))
save(".machine", [f"{used} {ghost} {task} {nest} {prog} {left} {printers} {updates}"])
hours = int((seen - first).total_seconds() // 3600)
print(f"silent={silent}\nclock={ahead}\nsince={s(first)}\nhow={how}\nsecond={used}\nmuch={total}\ntime={hours}")
