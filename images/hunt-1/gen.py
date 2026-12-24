import os, random, sys
from datetime import datetime, timedelta
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
R = random.SystemRandom()
pcs = [f"pc-{i:02d}" for i in range(1, 41)]
def save(name, lines): open(name, "w").write("\n".join(lines) + "\n")

# What starts by itself on each computer
everybody = ["/usr/bin/gnome-keyring-daemon,Debian", "/usr/lib/at-spi2/at-spi-bus-launcher,Debian", "/usr/bin/nm-applet,Debian", "/opt/lantern/agent,Lantern IT"]
some = [("/usr/bin/nextcloud,Nextcloud", 23), ("/opt/zoom/zoom,Zoom", 17), ("/usr/bin/redshift,Debian", 9), ("/opt/lantern/printer-helper,Lantern IT", 12)]
rows = [f"{pc},{p}" for pc in pcs for p in everybody]
for p, n in some: rows += [f"{pc},{p}" for pc in R.sample(pcs, n)]
sick, designer, tester = R.sample(pcs, 3)
rare = "/home/shared/." + R.choice(["fonts", "icons", "themes"]) + "/" + R.choice(["gnome-keyrlng", "nm-applett", "at-spl-bus", "keyring-daemom"])
rows += [f"{sick},{rare},unknown", f"{designer},/usr/bin/krita,Debian", f"{tester},/opt/lantern/agent-beta,Lantern IT"]
R.shuffle(rows)
save("startup.csv", ["computer,program,publisher"] + rows)

# Who talks to whom: one destination is called like a clock, the others like people
t0 = datetime(2026, 12, 22, 8, 0)
word = lambda: R.choice(["cloud", "static", "media", "assets", "metrics", "images"]) + "-" + "".join(R.choice("bcdfghjklmnp") for _ in range(4)) + ".example"
sites = ["news.example", "mail.lantern.example", "weather.example", "docs.lantern.example", "music.example"] + [word() for _ in range(6)]
beacon = word()
con = []
for s in sites:
    for pc in R.sample(pcs, 6):
        t = R.uniform(0, 3000)
        while t < 9 * 3600:
            con.append((t, pc, s, R.randint(400, 90000)))
            t += R.choice([R.uniform(1, 20), R.uniform(20, 400), R.uniform(400, 4000)])
t = R.uniform(0, 200)
while t < 9 * 3600:
    con.append((t, sick, beacon, R.randint(310, 330))); t += 300 + R.uniform(-6, 6)
save("connections.csv", ["time,computer,destination,bytes"] + [f"{(t0 + timedelta(seconds=t)).strftime('%Y-%m-%dT%H:%M:%SZ')},{a},{b},{c}" for t, a, b, c in sorted(con)])

save("attack.csv", ["id,tactic,name,description",
 "T1566,Initial Access,Phishing,Messages that try to make a person open something or give data",
 "T1110,Credential Access,Brute Force,Trying many passwords",
 "T1078,Initial Access,Valid Accounts,Using an account that really exists",
 "T1053,Persistence,Scheduled Task/Job,A task that the clock of the system starts",
 "T1547,Persistence,Boot or Logon Autostart Execution,A program that starts with the computer or with the session",
 "T1136,Persistence,Create Account,A new account to come back later",
 "T1036,Defense Evasion,Masquerading,A name or a place chosen to look like something normal",
 "T1070,Defense Evasion,Indicator Removal,Deleting records or other traces",
 "T1071,Command and Control,Application Layer Protocol,Hiding the orders in normal web traffic",
 "T1041,Exfiltration,Exfiltration Over C2 Channel,Taking the data out through the same way as the orders"])
print(f"rare={rare}\nbeacon={beacon}")
