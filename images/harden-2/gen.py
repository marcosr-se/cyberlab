#!/usr/bin/env python3
"""Invents the case. gen.py LOG MACHINES PROFILE  ->  writes them and prints the answers."""
import calendar, os, random, sys, time
log, machines, profile = sys.argv[1:4]
R = random.Random()
UID = dict(root=0, www=1000, vera=1001, nina=1002, leo=1003, tom=1004, mia=1005, ada=1006, payroll=990, build=991)
UNSET = 4294967295
people = ["nina", "leo", "tom", "mia"]
R.shuffle(people)
who, refused, victim = people[0], people[1], R.choice(people)
via = R.choice(["vera", "root", "payroll"])
tty = "pts%d" % R.randint(4, 9)
S, H = "/srv/people/salaries.csv", "/srv/people/holidays.csv"
events = []

def at(day, h, m):
    return calendar.timegm((2027, 6, day, h, m, R.randint(0, 59))) + R.randint(1, 999) / 1000

def event(when, auid, uid, tty, exe, args, path, key="people", ok=True, write=False, ses=None):
    a = UNSET if auid is None else UID[auid]
    events.append((when, a, UID[uid], tty, exe, args, path, key, ok, write, UNSET if auid is None else ses or R.randint(20, 90)))

for h in range(0, 24, 2):
    event(at(30, h, 5), None, "payroll", "(none)", "/usr/bin/python3.11", ["python3", "/opt/payroll/service.py"], S)
event(at(30, 2, 0), "root", "root", "(none)", "/usr/bin/tar", ["tar", "-c", "-z", "-f", "/srv/copies/people.tgz", "/srv/people"], S)
event(at(30, 2, 0) + 1, "root", "root", "(none)", "/usr/bin/tar", ["tar", "-c", "-z", "-f", "/srv/copies/people.tgz", "/srv/people"], H)
for h in sorted(R.sample(range(9, 17), 4)):
    event(at(30, h, R.randint(10, 59)), "vera", "vera", "pts0", "/usr/bin/nano", ["nano", "salaries.csv"], S, write=R.random() < .5)
for n, p in enumerate(people + ["ada"]):
    for _ in range(R.randint(1, 3)):
        event(at(30, R.randint(9, 18), R.randint(0, 59)), p, p, "pts%d" % (n % 3 + 1), "/usr/bin/less", ["less", H], H)
event(at(30, R.randint(9, 18), 20), refused, refused, "pts2", "/usr/bin/cat", ["cat", S], S, ok=False)
event(at(30, 11, 30), "ada", "root", "pts1", "/usr/bin/nano", ["nano", "/etc/sudoers.d/backup"], "/etc/sudoers.d/backup", key="sudoers", write=True)
event(at(30, R.randint(19, 21), R.randint(1, 59)), who, via, tty, R.choice(["/usr/bin/cat", "/usr/bin/less", "/usr/bin/cp"]), None, S)

# What AppArmor stopped, or only wrote down
folder = "/srv/labels/" + R.choice(["fonts", "logos", "symbols", "borders"])
files = R.sample(["glass", "fragile", "lantern", "north", "small", "plain", "round"], 3)
secret = R.choice(["/etc/shadow", "/root/.bash_history", "/home/ada/.ssh/id_ed25519", "/srv/people/salaries.csv", "/home/vera/.bash_history"])
denied = []
for n, f in enumerate(files + files[:2]):
    denied.append((at(30, R.randint(9, 17), 10 + n * 9), "%s/%s.svg" % (folder, f), UID["www"]))
owner = 1006 if "/ada/" in secret else 1001 if "vera" in secret or "people" in secret else 0
denied.append((at(30, R.randint(10, 18), 50), secret, owner))

def record(kind, when, serial, text):
    return "type=%s msg=audit(%.3f:%d): %s\n" % (kind, when, serial, text)

lines, serial = [], R.randint(2100, 4800)
flow = [(e[0], "file", e) for e in events] + [(d[0], "deny", d) for d in denied]
for when, kind, e in sorted(flow, key=lambda x: x[0]):
    serial += R.randint(1, 9)
    pid = R.randint(2000, 29000)
    if kind == "deny":
        lines.append(record("AVC", when, serial, 'apparmor="DENIED" operation="open" profile="labels" name="%s" pid=%d comm="labels" requested_mask="r" denied_mask="r" fsuid=0 ouid=%d' % (e[1], pid, e[2])))
        continue
    _, auid, uid, term, exe, args, path, key, ok, write, ses = e
    name = os.path.basename(exe)
    args = args or ([name, path, "/tmp/s"] if name == "cp" else [name, path])
    comm = "python3" if name.startswith("python") else name
    ids = " ".join("%s=%d" % (k, uid) for k in ("uid", "gid", "euid", "suid", "fsuid", "egid", "sgid", "fsgid"))
    lines.append(record("SYSCALL", when, serial,
        'arch=c000003e syscall=257 success=%s exit=%d a0=ffffff9c a1=%x a2=%x a3=%x items=1 ppid=%d pid=%d auid=%d %s tty=%s ses=%d comm="%s" exe="%s" subj=unconfined key="%s"'
        % ("yes" if ok else "no", 3 if ok else -13, R.randint(0x7ffc00000000, 0x7fffffffffff), 0x241 if write else 0, 0x1b6 if write else 0,
           pid - R.randint(1, 90), pid, auid, ids, term, ses, comm, exe, key)))
    lines.append(record("CWD", when, serial, 'cwd="%s"' % ("/srv/people" if args[-1] == "salaries.csv" else "/")))
    owner = "ouid=1001 ogid=990 mode=0100640" if path == S else "ouid=1001 ogid=1001 mode=0100644" if path == H else "ouid=0 ogid=0 mode=0100440"
    o, g, m = owner.split()
    lines.append(record("PATH", when, serial, 'item=0 name="%s" inode=%d dev=08:01 %s %s %s rdev=00:00 nametype=NORMAL cap_fp=0 cap_fi=0 cap_fe=0 cap_fver=0 cap_frootid=0'
        % (args[-1] if args[-1] == "salaries.csv" else path, 393300 + len(path), m, o, g)))
    lines.append(record("PROCTITLE", when, serial, "proctitle=" + "\0".join(args).encode().hex().upper()))
open(log, "w").writelines(lines)

with open(profile, "w") as f:
    f.write("""include <tunables/global>

profile labels /usr/local/bin/labels {
  include <abstractions/base>

  /usr/local/bin/labels   r,
  /srv/orders/*.csv       r,
  /srv/labels/out/**      rw,
}
""")

# What needrestart -b says on five machines
os.makedirs(machines, exist_ok=True)
new = R.randint(46, 49)
names = ["intranet", "shop", "payroll", "files", "door"]
R.shuffle(names)
old, never = names[0], names[1]
SVC = ["ssh.service", "cron.service", "nginx.service", "postfix.service", "polkit.service", "rsyslog.service"]
for n in names:
    cur = new - R.randint(2, 6) if n == old else new - R.randint(7, 12) if n == never else new
    exp = new if n == old else cur
    svc = R.sample(SVC, R.randint(0, 1) if n == old else R.randint(1, 3))
    with open("%s/%s.txt" % (machines, n), "w") as f:
        f.write("NEEDRESTART-VER: 3.6\nNEEDRESTART-KCUR: 6.1.0-%d-amd64\nNEEDRESTART-KEXP: 6.1.0-%d-amd64\nNEEDRESTART-KSTA: %d\n" % (cur, exp, 3 if n == old else 1))
        f.writelines("NEEDRESTART-SVC: %s\n" % s for s in sorted(svc))
with open(machines + "/README", "w") as f:
    f.write("The kernel of Debian has a serious flaw (an invented one).\nIt is repaired in the package 6.1.0-%d and in the later ones.\n" % new)

for k, v in dict(who=who, through="%s %s" % (via, tty), denied=secret, old=old, folder=folder, victim=victim,
                 group=R.choice(["docker", "disk", "lxd"]), library=R.choice(["/opt/scales/lib", "/opt/cutter/lib", "/opt/printer/lib"]),
                 how=R.choice(["open", "tom"])).items():
    print("%s=%s" % (k, v))
