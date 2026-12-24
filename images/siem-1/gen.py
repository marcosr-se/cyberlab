"""Invents the last 24 hours of a small company. Writes the records for Loki and prints the answers."""
import json, random, sys, time
R = random.SystemRandom()
now = int(time.time()); start = now - 23 * 3600 - 1800
streams = {}
def add(t, job, host, line): streams.setdefault((job, host), []).append([str(int(t * 1e9) + R.randint(0, 999999)), line])
rnd = lambda: R.uniform(start, now - 60)
users = ["mia", "leo", "sara", "tom", "nina", "omar"]; R.shuffle(users)
pool = R.sample(range(100, 250), 20)
office = {u: f"10.20.0.{pool.pop()}" for u in users}
hosts = ["web-1", "web-2", "files-1", "mail-1"]
gadget = R.choice(["coffee-machine", "door-bell", "fish-tank", "parking"]) + "-" + str(R.randint(2, 9))
broken = R.choice(["/cart", "/search", "/invoice", "/contact"])
for _ in range(4000): add(rnd(), "web", R.choice(["web-1", "web-2"]), f"method=GET page={R.choice(['/', '/products', '/team', '/news', '/cart', '/search', '/invoice', '/contact'])} status=200 ip=192.0.2.{R.randint(100, 250)}")
for _ in range(70): add(rnd(), "web", R.choice(["web-1", "web-2"]), f"method=GET page={broken} status=500 ip=192.0.2.{R.randint(100, 250)}")
for _ in range(120): add(rnd(), "web", R.choice(["web-1", "web-2"]), f"method=GET page=/favicon.ico status=404 ip=192.0.2.{R.randint(100, 250)}")
for _ in range(160): u = R.choice(users); add(rnd(), "auth", R.choice(hosts), f"event=login-ok user={u} ip={office[u]}")
for _ in range(45): u = R.choice(users); add(rnd(), "auth", R.choice(hosts), f"event=login-fail user={u} ip={office[u]}")
locked = users[0]; add(rnd(), "auth", "mail-1", f"event=account-locked user={locked} ip={office[locked]}")
for _ in range(60): add(rnd(), gadget, "kitchen", f"event=status state=ok temperature={R.randint(18, 26)}")
# a printer with an old password: one failure every ten minutes, all day long
printer = f"10.20.0.{pool.pop()}"; t = start
while t < now - 60: add(t, "auth", "files-1", f"event=login-fail user=printer ip={printer}"); t += 600 + R.uniform(-30, 30)
# and the attack: many failures in four minutes
attacker = f"203.0.113.{pool.pop()}"; host = R.choice(["files-1", "web-1", "web-2"]); t0 = R.uniform(start + 6 * 3600, now - 5 * 3600); n = R.randint(70, 95)
for i in range(n): add(t0 + i * 240 / n, "auth", host, f"event=login-fail user=admin ip={attacker}")
json.dump([{"stream": {"job": j, "host": h}, "values": sorted(v)} for (j, h), v in streams.items()], open(sys.argv[1], "w"))
print(f"gadget={gadget}\nlocked={locked}\nbroken={broken}\nattacker={attacker}\nhost={host}\nprinter={printer}\nwhen={int(t0)}")
