"""Invents the reports of the scanners of Wick, a small company that Lantern has bought. Prints the answers."""
import os, random, sys
R = random.SystemRandom(); D = sys.argv[1]
def save(name, lines):
    p = os.path.join(D, name); os.makedirs(os.path.dirname(p), exist_ok=True); open(p, "w").write("\n".join(lines) + "\n")

# The machines: name → the doors that nmap sees
doors = {"web": {80: "http Apache httpd 2.4.62 ((Debian))", 443: "ssl/http Apache httpd 2.4.62 ((Debian))"}, "files": {22: "ssh OpenSSH 9.2p1 Debian", 445: "microsoft-ds"},
 "mail": {25: "smtp Postfix smtpd", 993: "ssl/imap Dovecot imapd"}, "orders": {22: "ssh OpenSSH 9.2p1 Debian", 5432: "postgresql PostgreSQL DB 15"}, "print": {631: "ipp CUPS 2.4", 9100: "jetdirect?"},
 "copies": {22: "ssh OpenSSH 9.2p1 Debian", 873: "rsync"}, "labels": {80: "http lighttpd 1.4.69"}, "old-shop": {80: "http Apache httpd 2.2.22 ((Debian))", 21: "ftp vsftpd 2.3.5"}}
new = R.choice(["camera", "tv", "nas"]); doors[new] = {80: "http", 554: "rtsp"} if new != "nas" else {80: "http", 445: "microsoft-ds"}
ip = {n: f"10.20.5.{x}" for n, x in zip(doors, R.sample(range(10, 240), len(doors)))}
gone = "old-shop"; key = lambda n: int(ip[n].split(".")[3])
july, october = sorted((n for n in doors if n != new), key=key), sorted((n for n in doors if n != gone), key=key)
def angry(names): return ["IP,Ping,Hostname,Ports"] + [f"{ip[n]},{R.randint(1, 9)} ms,{'[n/a]' if n == new else n + '.wick.example'},{' '.join(map(str, sorted(doors[n])))}" for n in names]
save("maps/angry-july.csv", angry(july)); save("maps/angry-october.csv", angry(october))

# masscan asks all the doors, and nmap only the usual ones
hidden = R.choice([6379, 11211, 27017]); where = R.choice(["orders", "files", "copies"])
found = [(ip[n], p) for n in october for p in doors[n]] + [(ip[where], hidden)]; R.shuffle(found)
save("maps/masscan-october.txt", [f"Discovered open port {p}/tcp on {i}" for i, p in found])
text = []
for n in october:
    text += [f"Nmap scan report for {'' if n == new else n + '.wick.example ('}{ip[n]}{'' if n == new else ')'}", "Host is up (0.0011s latency).", f"Not shown: {1000 - len(doors[n])} closed tcp ports (reset)", "PORT      STATE SERVICE VERSION"]
    text += [f"{str(p) + '/tcp':<9} open  {s}" for p, s in sorted(doors[n].items())] + [""]
save("maps/nmap-october.txt", text)

# Nessus: one machine was looked at without an account, and its list is short for that
servers = ["web", "files", "orders", "copies", "mail"]; sure, blind = R.sample(["web", "files", "orders", "mail"], 2); rows = []
flaws = [(9.8, "Critical", "Debian: library for images", "Update the package"), (7.5, "High", "Debian: kernel update missing", "Update and restart"), (7.8, "High", "Debian: sudo update missing", "Update the package"), (5.3, "Medium", "Debian: curl update missing", "Update the package"), (6.5, "Medium", "SMB signing not required", "Require it")]
for n in servers:
    rows.append([19506, "None", "-", ip[n], 0, "Nessus Scan Information", "-", f"Credentialed checks : {'no' if n == blind else 'yes'}"])
    if n != blind:
        for j in [0] * (n == sure) + R.sample([1, 2, 3], R.randint(2, 3)): c, r, t, s = flaws[j]; rows.append([90000 + j, r, c, ip[n], 0, t, s, "the installed version is older than the repaired one"])
    else: rows.append([22964, "None", "-", ip[n], min(doors[n]), "Service Detection", "-", "a service answers here"])
R.shuffle(rows)
save("nessus.csv", ["Plugin ID,Risk,CVSS,Host,Port,Name,Solution,Plugin Output"] + [",".join(map(str, r)) for r in rows])

# OpenVAS: three lines with 9.8. One is a guess (of the machine without an account), one is about a machine that is not there any more
guess = blind
V = [(ip[sure], "general", 9.8, 97, "VendorFix", "image library older than the repaired version"), (ip[guess], "general", 9.8, 30, "VendorFix", "remote access: version read from a banner"), (ip[gone], "80", 9.8, 97, "VendorFix", "Apache older than the repaired version"),
 (ip["copies"], "873", 7.5, 98, "Mitigation", "rsync shares a folder without a password"), (ip["mail"], "25", 5.0, 99, "Mitigation", "mail server accepts TLS 1.0"), (ip["print"], "631", 6.4, 80, "WillNotFix", "printing service without support"), (ip["labels"], "80", 2.6, 80, "Workaround", "TCP timestamps")]
R.shuffle(V); save("openvas.csv", ["IP,Port,CVSS,QoD,Solution Type,Name"] + [",".join(map(str, v)) for v in V])

# The website answers 200 to everything. Four findings, and only one has something behind it
home = ["<!doctype html>", "<title>Wick, candles by hand</title>", "<h1>Welcome to Wick</h1>"]
things = {"/.git/config": ("git-config", "medium", ["[core]", "\trepositoryformatversion = 0", "[remote \"origin\"]", "\turl = https://git.wick.example/shop.git"]), "/.env": ("generic-env", "high", ["APP_NAME=wick", "DB_USER=shop", "DB_PASSWORD=(taken out of this copy)"]),
 "/phpinfo.php": ("phpinfo-files", "low", ["<title>PHP 8.2.20 - phpinfo()</title>", "<h1 class=\"p\">PHP Version 8.2.20</h1>"]), "/server-status": ("apache-server-status", "low", ["<title>Apache Status</title>", "<h1>Apache Server Status for shop.wick.example</h1>"])}
paths = list(things); R.shuffle(paths); real = R.randrange(4)
save("web/nuclei.txt", [f"[{things[p][0]}] [http] [{things[p][1]}] https://shop.wick.example{p}" for p in paths])
save("web/nikto.txt", ["- Nikto v2.5.0", "+ Target Hostname:    shop.wick.example", "+ Server: Apache/2.4.62 (Debian)", "+ /: The anti-clickjacking X-Frame-Options header is not present."] + [f"+ {p}: This might be interesting." for p in ["/admin/", "/test/", "/old/", "/backup/", "/db/"] + paths] + ["+ 8102 requests: 0 error(s) and 10 item(s) reported on remote host"])
def answer(path, body): return [f"> GET {path}", "", "HTTP/1.1 200 OK", "Server: Apache/2.4.62 (Debian)", "Content-Type: " + ("text/html" if body[0][0] == "<" else "text/plain"), ""] + body
save("web/answers/0.txt", answer("/nobody-has-this-page-4471", home))
for i, p in enumerate(paths): save(f"web/answers/{i + 1}.txt", answer(p, things[p][2] if i == real else home))

# ZAP: the same alert on many pages is one repair
pages = ["/", "/candles", "/cart", "/login", "/search?q=x", "/contact", "/news", "/orders"]
alerts = [("High", "Medium", "Cross Site Scripting (Reflected)"), ("Medium", "High", "Content Security Policy (CSP) Header Not Set"), ("Medium", "Medium", "Missing Anti-clickjacking Header"), ("Medium", "Low", "Absence of Anti-CSRF Tokens"), ("Low", "Medium", "Cookie No HttpOnly Flag"), ("Low", "High", "Server Leaks Version Information"), ("Informational", "Low", "Modern Web Application")]
chosen = alerts[:3] + R.sample(alerts[3:], R.randint(1, 4)); Z = []
for r, c, a in chosen: Z += [f"{r},{c},{a},{p}" for p in (["/search?q=x"] if r == "High" else R.sample(pages, R.randint(4, 7) if "Header" in a else R.randint(1, 3)))]
R.shuffle(Z); save("web/zap.csv", ["Risk,Confidence,Alert,URL"] + Z)

# The graph of Maltego: two false shops, and the one thing that both have
a, b = "wick-candles.example", "lantern-sale.example"; who = R.choice(["m.keller", "shopping99", "paul.w"]) + "@post.example"; ips = [f"203.0.113.{x}" for x in R.sample(range(5, 200), 2)]; ns = ["ns1.cheap-names.example", "ns1.other-names.example"]
serial = f"{R.randrange(16**8):08x}"; kind = R.choice(["mail", "serial"]); both = who if kind == "mail" else serial
E = [(a, "DNS name to address", ips[0]), (b, "DNS name to address", ips[1]), (a, "domain to name server", ns[0]), (b, "domain to name server", ns[1]), (a, "domain to registrar", "Cheap Names"), (b, "domain to registrar", "Other Names"),
 (a, "domain to email", who if kind == "mail" else "a.one@post.example"), (b, "domain to email", who if kind == "mail" else "b.two@post.example"), (a, "website to certificate", serial if kind == "serial" else f"{R.randrange(16**8):08x}"), (b, "website to certificate", serial if kind == "serial" else f"{R.randrange(16**8):08x}")]
R.shuffle(E); save("people/graph.csv", ["from,transform,to"] + [",".join(e) for e in E])
save("people/recon-hosts.txt", ["[recon-ng][wick] > show hosts", "", "  rowid  host                    ip_address     module"] + [f"  {i:<6} {n + '.wick.example':<23} {R.choice(['198.51.100.7', '198.51.100.8'])}   certificate_transparency" for i, n in enumerate(["shop", "mail", "old-shop", "test"], 1)])
print(f"stranger={ip[new]}\nmissed={hidden}\nblind={ip[blind]}\nsure={ip[sure]}\nreal={real + 1}\ntickets={len(chosen)}\njoins={both}")
