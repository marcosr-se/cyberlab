import os, random, sys
from datetime import datetime, timedelta
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
R = random.SystemRandom()
sec = lambda n: timedelta(seconds=n)
utc0 = datetime(2026, 12, 22, 17, 0)
hour = timedelta(hours=1)
hexa = lambda n: "%0*x" % (n, R.getrandbits(4 * n))

users = ["mia", "leo", "sara", "tom", "nina", "omar"]; R.shuffle(users)
account, helper = users[0], users[1]
pool = R.sample(range(2, 250), 40)
attacker, loud = f"203.0.113.{pool.pop()}", f"198.51.100.{pool.pop()}"
office = {u: f"10.20.0.{pool.pop()}" for u in users}
entry = datetime(2026, 12, 22, 23, R.randint(10, 50), R.randint(0, 59))      # UTC. In local time it is already the 23rd
newuser = R.choice(["support", "backup", "printer", "monitor"]) + str(R.randint(2, 9))
persist = f"/var/tmp/.{R.choice(['cache', 'fonts', 'session'])}/{R.choice(['sync', 'update', 'clean', 'refresh'])}.sh"
zipname = f"/old/{R.choice(['site', 'shop', 'intranet'])}-{R.randint(2019, 2024)}.zip"

auth = []
def a(t, text): auth.append((t, f"{(t + hour).strftime('%b %d %H:%M:%S')} lantern {text}"))
def fail(t, u, ip): a(t, f"sshd[{R.randint(1000, 30000)}]: Failed password for {u} from {ip} port {R.randint(30000, 60000)} ssh2")
def good(t, u, ip): a(t, f"sshd[{R.randint(1000, 30000)}]: Accepted password for {u} from {ip} port {R.randint(30000, 60000)} ssh2")
def sudo(t, u, cmd): a(t, f"sudo: {u} : TTY=pts/0 ; PWD=/home/{u} ; USER=root ; COMMAND={cmd}")
for i in range(420): fail(utc0 + sec(3600 + i * 25), R.choice(["root", "admin", "test", "oracle", "guest"]), loud)
for i in range(R.randint(28, 45)): fail(entry - sec(20 + i * 6), account, attacker)
good(entry, account, attacker)
for u in users:
    t = utc0 + sec(R.randint(0, 5000))
    if R.random() < .5: fail(t - sec(9), u, office[u])
    good(t, u, office[u])
sudo(utc0 + sec(2500), helper, "/usr/bin/apt update"); sudo(utc0 + sec(2600), helper, "/usr/sbin/service nginx reload")
sudo(entry + sec(95), account, "/usr/bin/id")
sudo(entry + sec(180), account, f"/usr/sbin/useradd -m -s /bin/bash {newuser}")
a(entry + sec(180), f"useradd[{R.randint(1000, 30000)}]: new user: name={newuser}, UID=1009, GID=1009, home=/home/{newuser}, shell=/bin/bash")
sudo(entry + sec(200), account, f"/usr/sbin/usermod -aG sudo {newuser}")
sudo(entry + sec(420), account, "/usr/bin/crontab -e")
good(entry + sec(1500), newuser, attacker)
open("auth.log", "w").write("\n".join(x for _, x in sorted(auth)) + "\n")

web = []
def w(t, ip, page, code, size): web.append((t, f"{t.strftime('%Y-%m-%dT%H:%M:%SZ')} {ip} GET {page} {code} {size}"))
visitors = [f"192.0.2.{pool.pop()}" for _ in range(12)]
for _ in range(900): w(utc0 + sec(R.randint(0, 36000)), R.choice(visitors), R.choice(["/", "/products", "/contact", "/team", "/img/logo.png", "/news"]), 200, R.randint(500, 9000))
for _ in range(25): w(utc0 + sec(R.randint(0, 36000)), R.choice(visitors), R.choice(["/prodcts", "/favicon.ico"]), 404, 210)
t = entry - sec(2400)
w(t, attacker, "/", 200, 4210); w(t + sec(7), attacker, "/team", 200, 3120)
for i, p in enumerate(["/admin", "/backup", "/old", "/test", "/backup.zip", "/db.sql", "/.git/config", "/site.zip"]): w(t + sec(30 + i), attacker, p, 404, 210)
w(t + sec(41), attacker, zipname, 200, R.randint(3_000_000, 9_000_000))
open("access.log", "w").write("\n".join(x for _, x in sorted(web)) + "\n")

cron = []
def c(t, u, cmd): cron.append((t, f"{(t + hour).strftime('%b %d %H:%M:%S')} lantern CRON[{R.randint(1000, 30000)}]: ({u}) CMD ({cmd})"))
for i in range(11):
    c(utc0.replace(minute=17, second=1) + i * hour, "root", "cd / && run-parts --report /etc/cron.hourly")
    c(utc0.replace(minute=30, second=1) + i * hour, "www-data", "/usr/local/bin/rotate-photos.sh")
start = (entry + sec(420)).replace(second=1)
start += timedelta(minutes=10 - start.minute % 10)
for i in range(24): c(start + timedelta(minutes=10 * i), "root", persist)   # "sudo crontab -e" changes the list of root
open("cron.log", "w").write("\n".join(x for _, x in sorted(cron)) + "\n")
open("README.txt", "w").write("Records of the server 'lantern', night of 22 to 23 December 2026.\n\n"
  "auth.log    logins and use of sudo      LOCAL time (Madrid, UTC+1)\ncron.log    scheduled tasks             LOCAL time (Madrid, UTC+1)\n"
  "access.log  visits to the website       UTC\n\nThe website has had the names of the team on /team for years.\n")
for k, v in dict(address=attacker, account=account, utc=entry.strftime("%H:%M:%S"), file=zipname, newuser=newuser, persist=persist).items(): print(f"{k}={v}")
