"""Two things for the room: a small capture, for Zeek to read, and the notes that Zeek took in one whole day at Lantern.
The notes are written here, with the columns and the shape of Zeek 7.0. The case is invented."""
import os, string, sys
sys.path.insert(0, "/lab"); sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); sys.dont_write_bytecode = True
import netpcap as n
from netpcap import R, WINDOWS, LINUX
out = sys.argv[1]; os.makedirs(out + "/live", exist_ok=True); os.makedirs(out + "/day", exist_ok=True); os.chdir(out)

# --- a small capture ---------------------------------------------------------------------------------------------
SHOP = "10.20.0.10"; pcs = [f"10.20.0.{x}" for x in R.sample(range(20, 240), 4)]
for i, p in enumerate(pcs): n.system[p] = WINDOWS if i % 2 else LINUX
sites = {f"{w}.example": f"192.0.2.{x}" for w, x in zip(["news", "weather", "recipes", "maps"], R.sample(range(2, 250), 4))}
for pc in pcs:
    for i in range(6):
        t, s = R.uniform(0, 3300), R.choice(list(sites)); n.dns(t, pc, s, sites[s])
        (n.quic if i == 5 else n.tls)(t + .02, pc, sites[s], s, R.randint(300, 3000), R.randint(3000, 40000))
def web(t, who, page, cut=None):
    b = b"<html>" + b"lamp " * R.randint(50, 500) + b"</html>"
    n.talk(t, who, SHOP, 80, [("c", f"GET {page} HTTP/1.1\r\nHost: shop.lantern.example\r\nUser-Agent: Mozilla/5.0\r\n\r\n".encode()), ("s", f"HTTP/1.1 200 OK\r\nContent-Type: text/html\r\nContent-Length: {len(b)}\r\nConnection: close\r\n\r\n".encode() + b)], cut)
for _ in range(12): web(R.uniform(0, 3300), f"198.51.100.{R.randint(2, 9)}", R.choice(["/", "/lamps", "/contact"]))
web(1700, "198.51.100.77", "/shop/admin/orders.csv", cut=[24, 8])
n.tls(900, pcs[1], "203.0.113.8", None, 500, 900, program="old", cert=n.certificate("box.example", "."), alpn=())
n.quic(2000, pcs[2], "203.0.113.20", "films.example", 1_200_000, 9000, gap=.1)
n.save("live/hour.pcap")
with open("live/long.zeek", "w") as f: f.write("""event connection_state_remove(c: connection)
	{
	if ( c$duration > 1min )
		print fmt("%s talked with %s for %s", c$id$orig_h, c$id$resp_h, c$duration);
	}
""")

# --- the notes of a whole day ------------------------------------------------------------------------------------
DAY = 1797984000          # 23 December 2026, 00:00 UTC
letters = string.ascii_letters + string.digits
uid = lambda c="C": c + "".join(R.choice(letters) for _ in range(R.choice([16, 17])))
logs = {k: [] for k in ("conn", "dns", "ssl", "x509", "http", "files", "notice", "weird")}
T = lambda t: f"{DAY + t:.6f}"
def put(log, t, *values): logs[log].append((t, [T(t)] + ["-" if v is None else v if isinstance(v, str) else f"{v:.6f}" if isinstance(v, float) else str(v) for v in values]))
inside = lambda a: "T" if a.startswith("10.20.") else "F"
def conn(t, a, b, port, proto="tcp", service=None, dur=.2, up=500, down=3000, state="SF", history=None, sp=None):
    u, sp = uid(), sp or R.randint(32768, 60999)
    if state in ("S0", "REJ"): dur, up, down = (None, None, None) if state == "S0" else (.0004, 0, 0)
    head = 28 if proto == "udp" else 40; pu, pd = max(1, (up or 0) // 1400 + (1 if proto == "udp" else 4)), max(1, (down or 0) // 1400 + (1 if proto == "udp" else 3))
    if state == "S0": pd = 0
    history = history or {"S0": "S", "REJ": "Sr"}.get(state) or ("Dd" if proto == "udp" else "ShADadFf")
    # the line is written when the conversation ends
    logs["conn"].append((t + (dur or 0), [T(t), u, a, str(sp), b, str(port), proto, service or "-", f"{dur:.6f}" if dur is not None else "-", "-" if up is None else str(up), "-" if down is None else str(down),
        state, inside(a), inside(b), "0", history, str(pu), str((up or 0) + pu * head), str(pd), str((down or 0) + pd * head), "-"]))
    return u, a, sp, b, port
def ask(t, who, name, address=None, kind=("1", "A"), answer=None, code=("0", "NOERROR")):
    rtt = R.uniform(.001, .04); i = conn(t, who, DNS, 53, "udp", "dns", rtt, 20 + len(name), 60 + len(answer or ""))
    put("dns", t, *i, "udp", R.getrandbits(16), rtt, name, "1", "C_INTERNET", *kind, *code, "F", "F", "T", "T", "0", answer or address, "300.000000" if answer or address else None, "F")
def tls(t, who, address, name, dur, up, down, cert=None, port=443):
    i = conn(t, who, address, port, "tcp", "ssl", dur, up, down)
    if not cert: put("ssl", t + .02, *i, "TLSv13", "TLS_AES_128_GCM_SHA256", "x25519", name, "F", None, None, "T", "CsiI", None, None, None, None); return i
    put("ssl", t + .02, *i, "TLSv12", "TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256", "secp256r1", name, "F", None, None, "T", "CsxknGIi", cert["print"], "(empty)", "T" if name else None, cert["status"])
    f = uid("F"); put("files", t + .02, f, *i, "SSL", 0, "X509,SHA256,SHA1,MD5", "application/x-x509-user-cert", None, 0.0, inside(address), "F", cert["size"], None, 0, 0, "F", None, cert["md5"], cert["sha1"], cert["print"], None, None, None)
    put("x509", t + .02, cert["print"], 3, cert["serial"], cert["subject"], cert["issuer"], float(DAY - 86400 * cert["age"]), float(DAY + 86400 * 300), "rsaEncryption", "sha256WithRSAEncryption", "rsa", 2048, "65537", None, cert["name"], None, None, None, "T" if cert["subject"] == cert["issuer"] else "F", None, "T", "F")
    if cert["status"] != "ok" and t - cert.get("told", -3600) >= 3600:      # Zeek tells it once, and then is quiet about it for an hour
        cert["told"] = t
        put("notice", t + .02, *i, f, None, None, "tcp", "SSL::Invalid_Server_Cert", f"SSL certificate validation failed with ({cert['status']})", cert["subject"], who, address, port, None, None, "Notice::ACTION_LOG", "(empty)", 3600.0, None, None, None, None, None)
    return i
hexa = lambda k: os.urandom(k).hex()
def certificate(subject, issuer, name, status, age): return dict(print=hexa(32), md5=hexa(16), sha1=hexa(20), serial=hexa(8).upper(), subject=subject, issuer=issuer, name=name, status=status, size=R.randint(780, 1500), age=age)

DNS, SHOPIN, FILES, PRINTER, OLD = "10.20.0.2", "10.20.0.10", "10.20.0.11", "10.20.0.12", "10.20.0.13"
pool = R.sample(range(20, 240), 32); pcs = [f"10.20.0.{x}" for x in pool]
sick, sender, sleeper, asker, host, caller = pcs[:6]
three = {f"{net}.{x}" for net in ("192.0.2", "198.51.100", "203.0.113") for x in range(2, 250)}
free = R.sample(sorted(three), len(three)); place = lambda: free.pop()
word = lambda a, b: R.choice(a) + R.choice(b) + str(R.randint(10, 99))
sites = {f"{w}.example": place() for w in ["news", "weather", "recipes", "maps", "bank", "travel", "shoes", "school", "films", "library", "tickets", "garden"]}
work = lambda: R.triangular(7.5, 19, 10.5) * 3600
def visit(t, pc, name, address, *rest, **more): ask(t, pc, name, address); return tls(t + .05, pc, address, name, *rest, **more)
for pc in pcs:
    for _ in range(R.randint(35, 60)):
        s = R.choice(list(sites)); visit(work(), pc, s, sites[s], R.uniform(.3, 180), R.randint(600, 90_000), R.randint(4000, 900_000))
    for _ in range(R.randint(2, 5)):
        t = work(); u, size = R.choice(["/", "/holidays", "/menu", "/phones"]), R.randint(900, 9000); i = conn(t, pc, SHOPIN, 80, "tcp", "http", .02, 310, size + 200); f = uid("F")
        put("http", t + .001, *i, 1, "GET", "intranet.lantern.example", u, None, "1.1", "Mozilla/5.0", None, 0, size, 200, "OK", None, None, "(empty)", None, None, None, None, None, None, f, None, "text/html")
        put("files", t + .002, f, *i, "HTTP", 0, "SHA256,SHA1,MD5", "text/html", None, .001, "T", "F", size, size, 0, 0, "F", None, hexa(16), hexa(20), hexa(32), None, None, None)
    if R.random() < .8: conn(R.uniform(8, 9) * 3600, pc, FILES, 445, "tcp", "gssapi,ntlm,smb", R.uniform(2, 6.9) * 3600, R.randint(100_000, 30_000_000), R.randint(1_000_000, 90_000_000))
bank = certificate("CN=bank.example,O=Bank of Example", "CN=Example Trust CA,O=Example Trust", "bank.example", "ok", 60)
for _ in range(14): visit(work(), R.choice(pcs), "bank.example", sites["bank.example"], 4.0, 2000, 20000, cert=bank)

# what every computer does by itself, as regular as a clock
clock, updates, mail = place(), place(), place()
for pc in pcs:
    t = R.uniform(0, 1024)
    while t < 86400: conn(t + R.uniform(-1, 1), pc, clock, 123, "udp", "ntp", R.uniform(.01, .04), 48, 48, sp=123); t += 1024
    t = R.uniform(5, 3600)
    while t < 86400: visit(t + R.uniform(-2, 2), pc, "updates.example", updates, .4, 700, 1900); t += 3600
    t = R.uniform(8, 8.5) * 3600
    while t < 18 * 3600: tls(t + R.uniform(-4, 4), pc, mail, "mail.example", .3, 900, 1500); t += 600

# the printer: a certificate signed by itself, and nothing bad in it
paper = certificate("CN=printer-2,O=Printers", "CN=printer-2,O=Printers", None, "self signed certificate", 900)
for t in sorted(work() for _ in range(60)): tls(t, R.choice(pcs), PRINTER, None, 1.5, R.randint(20_000, 900_000), 2000, cert=paper)
for _ in range(25): conn(work(), R.choice(pcs), OLD, 9100, state="S0")                          # the printer that was taken away
for _ in range(9): conn(work(), pcs[9], pcs[10], 445, state="REJ")                              # a folder that is not shared any more

# 1. somebody answers at a door that is not on the list
door = R.choice([8080, 5900, 3389, 8000, 2222])
for _ in range(R.randint(14, 22)): conn(work(), R.choice([pcs[11], pcs[12], pcs[13]]), host, door, "tcp", None, R.uniform(2, 400), R.randint(500, 9000), R.randint(3000, 400_000))
for _ in range(5): conn(work(), pcs[14], pcs[15], door, state="REJ")
with open("day/servers.txt", "w") as f: f.write(f"# the servers of the office, 30 November 2026. Ada\n{DNS} 53 names\n{SHOPIN} 80 intranet\n{FILES} 445 shared folders\n{PRINTER} 443 printer\n")

# 2. the longest conversation, with a certificate that signs itself
own = word(["node", "edge", "relay"], ["-a", "-b", "-c"]); mine = certificate(f"CN={own},O=Default Company", f"CN={own},O=Default Company", None, "self signed certificate", 9)
tls(R.uniform(7.2, 7.9) * 3600, sleeper, place(), None, R.uniform(9.2, 10.8) * 3600, R.randint(2_000_000, 6_000_000), R.randint(1_000_000, 3_000_000), cert=mine)

# 3. a lot goes out, and never much at a time. Next to it, two honest big ones
away, name = place(), word(["silver", "amber", "paper"], ["parcel", "ferry", "bridge"]) + ".example"
for _ in range(R.randint(170, 210)): visit(work(), sender, name, away, R.uniform(2, 30), R.randint(2_000_000, 3_400_000), R.randint(900, 4000))
visit(2 * 3600 + 14, FILES, "backup.example", place(), 2900.0, R.randint(1_700_000_000, 2_000_000_000), 90_000)
visit(11 * 3600 + 40, caller, "meet.example", place(), 3500.0, R.randint(150_000_000, 210_000_000), 390_000_000)
conn(9.5 * 3600, pcs[7], FILES, 445, "tcp", "gssapi,ntlm,smb", 2600.0, R.randint(800_000_000, 900_000_000), 2_000_000)

# 4. names that are too long: an antivirus, that asks for hashes, and somebody else
for pc in pcs:
    for _ in range(R.randint(3, 8)): ask(work(), pc, f"{hexa(16)}.lookup.antivirus.example", "127.0.0.2")
tunnel = "".join(R.choice("bcdfghjklmnprstvz") for _ in range(6)) + ".example"
t = R.uniform(9, 12) * 3600
for i in range(R.randint(130, 180)):
    ask(t, asker, f"{hexa(R.randint(18, 28))}.{tunnel}", kind=("16", "TXT"), answer=f"TXT {R.choice([4, 4, 4, 24])} " + hexa(2)); t += R.expovariate(1 / 40)

# 5. the heartbeat: not as regular as a clock
beat, called = place(), word(["cdn", "static", "assets"], ["-eu", "-one", "-fast"]) + ".example"; every = R.choice([840, 900, 960, 1080]); t = R.uniform(0, 600)
while t < 86400: tls(t, sick, beat, called, R.uniform(.2, .5), R.randint(410, 470), R.randint(180, 240)); t += every * R.uniform(.89, 1.11)

put("weird", 30000.2, *(["-", "198.51.100.77", 0, SHOPIN, 0]), "excessively_small_fragment", None, "F", "zeek", None)
for _ in range(20): put("weird", work(), *(["-", R.choice(pcs), 0, R.choice(list(sites.values())), 0]), R.choice(["bad_TCP_checksum", "data_before_established", "possible_split_routing"]), None, "F", "zeek", None)

ID = "uid id.orig_h id.orig_p id.resp_h id.resp_p"; IDT = "string addr port addr port"
SHAPE = {
    "conn": (f"ts {ID} proto service duration orig_bytes resp_bytes conn_state local_orig local_resp missed_bytes history orig_pkts orig_ip_bytes resp_pkts resp_ip_bytes tunnel_parents",
             f"time {IDT} enum string interval count count string bool bool count string count count count count set[string]"),
    "dns": (f"ts {ID} proto trans_id rtt query qclass qclass_name qtype qtype_name rcode rcode_name AA TC RD RA Z answers TTLs rejected",
            f"time {IDT} enum count interval string count string count string count string bool bool bool bool count vector[string] vector[interval] bool"),
    "ssl": (f"ts {ID} version cipher curve server_name resumed last_alert next_protocol established ssl_history cert_chain_fps client_cert_chain_fps sni_matches_cert validation_status",
            f"time {IDT} string string string string bool string string bool string vector[string] vector[string] bool string"),
    "x509": ("ts fingerprint certificate.version certificate.serial certificate.subject certificate.issuer certificate.not_valid_before certificate.not_valid_after certificate.key_alg certificate.sig_alg certificate.key_type certificate.key_length certificate.exponent certificate.curve san.dns san.uri san.email san.ip basic_constraints.ca basic_constraints.path_len host_cert client_cert",
             "time string count string string string time time string string string count string string vector[string] vector[string] vector[string] vector[addr] bool count bool bool"),
    "http": (f"ts {ID} trans_depth method host uri referrer version user_agent origin request_body_len response_body_len status_code status_msg info_code info_msg tags username password proxied orig_fuids orig_filenames orig_mime_types resp_fuids resp_filenames resp_mime_types",
             f"time {IDT} count string string string string string string string count count count string count string set[enum] string string set[string] vector[string] vector[string] vector[string] vector[string] vector[string] vector[string]"),
    "files": (f"ts fuid {ID} source depth analyzers mime_type filename duration local_orig is_orig seen_bytes total_bytes missing_bytes overflow_bytes timedout parent_fuid md5 sha1 sha256 extracted extracted_cutoff extracted_size",
              f"time string {IDT} string count set[string] string string interval bool bool count count count count bool string string string string string bool count"),
    "notice": (f"ts {ID} fuid file_mime_type file_desc proto note msg sub src dst p n peer_descr actions email_dest suppress_for remote_location.country_code remote_location.region remote_location.city remote_location.latitude remote_location.longitude",
               f"time {IDT} string string string enum enum string string addr addr port count string set[enum] set[string] interval string string string double double"),
    "weird": (f"ts {ID} name addl notice peer source", f"time {IDT} string string bool string string")}
for log, rows in logs.items():
    fields, types = (x.split() for x in SHAPE[log])
    with open(f"day/{log}.log", "w") as f:
        f.write("#separator \\x09\n#set_separator\t,\n#empty_field\t(empty)\n#unset_field\t-\n#path\t%s\n#open\t2026-12-23-00-00-00\n#fields\t%s\n#types\t%s\n" % (log, "\t".join(fields), "\t".join(types)))
        for _, r in sorted(rows, key=lambda r: r[0]):
            assert len(r) == len(fields), (log, len(r), len(fields), r)
            f.write("\t".join(r) + "\n")
        f.write("#close\t2026-12-24-00-00-00\n")

with open("beacon.py", "w") as f: f.write('''import sys

calls = {}                                  # (computer, place, port) -> its times
who = {}                                    # place -> the computers that go there
for line in sys.stdin:
    ts, computer, place, port = line.split()
    key = (computer, place, port)
    calls[key] = calls.get(key, []) + [float(ts)]
    if computer not in who.get(place, []):
        who[place] = who.get(place, []) + [computer]

for key in calls:
    computer, place, port = key
    times = sorted(calls[key])
    if len(times) < 10:                     # too few to say anything
        continue
    gaps = []                               # the seconds between one call and the next
    for i in range(1, len(times)):
        gaps = gaps + [times[i] - times[i - 1]]
    average = sum(gaps) / len(gaps)
    if max(gaps) - min(gaps) < 30:
        print(computer, place, port, "calls:", len(times), "every", round(average), "seconds")
''')
for k, v in dict(server=host, long=sleeper, cert=own, out=sender, dns=tunnel, beat=beat).items(): print(f"{k}={v}")
