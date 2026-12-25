"""One hour of the network of Lantern, recorded at the router: what each packet says in its headers, and what is hidden in some of them."""
import os, sys
sys.path.insert(0, "/lab"); sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); sys.dont_write_bytecode = True
import netpcap as n
from netpcap import R, WINDOWS, LINUX
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
secret = os.environ.get("SECRET", "FLAG{rehearsal}")
SHOP = "10.20.0.10"
pool = R.sample(range(20, 240), 60); word = lambda a, b: R.choice(a) + R.choice(b) + str(R.randint(10, 99))
outside = lambda net: f"{net}.{pool.pop()}"
pcs = [outside("10.20.0") for _ in range(7)]; leaker, whisperer, shy, tester = pcs[:4]
for i, p in enumerate(pcs): n.system[p] = WINDOWS if i % 3 else LINUX

# one packet, to be read byte by byte
crossed = R.randint(6, 19); base = R.choice([WINDOWS, LINUX]); first = outside("198.51.100")
n.system[first] = dict(base, ttl=base["ttl"] - crossed)
n.tcp(5, first, R.randint(32000, 60000), SHOP, 443, R.getrandbits(32), 0, 2); n.save("one.pcap")

# an ordinary hour
sites = {f"{w}.example": outside("192.0.2") for w in ["news", "weather", "recipes", "music", "travel", "mail", "maps", "films"]}
for pc in pcs:
    for _ in range(R.randint(7, 11)):
        t, s = R.uniform(0, 3400), R.choice(list(sites)); n.dns(t, pc, s, sites[s])
        if R.random() < .35: n.quic(t + .02, pc, sites[s], s, R.randint(900, 4000), R.randint(5000, 60000))
        else: n.tls(t + .02, pc, sites[s], s, R.randint(300, 3000), R.randint(3000, 50000))
updates = outside("192.0.2")
for i, pc in enumerate(pcs): n.dns(300 + 60 * i, pc, "updates.example", updates); n.tls(300.02 + 60 * i, pc, updates, "updates.example", 600, 4000, program="updater", alpn=())
n.dns(900, pcs[5], "films.example", sites["films.example"]); n.tls(900.02, pcs[5], sites["films.example"], "films.example", 900, 1_300_000)     # a lot comes in: a film
old = {s: n.certificate(s, ".") for s in ("bank.example", "tickets.example")}
for i in range(5):
    s = R.choice(list(old)); a = sites.setdefault(s, outside("192.0.2")); t = R.uniform(0, 3400); pc = R.choice(pcs[4:])
    n.dns(t, pc, s, a); n.tls(t + .02, pc, a, s, 500, 6000, program="old", cert=old[s], alpn=())
visitors = [outside("192.0.2") for _ in range(6)]
def web(t, who, page, cut=None, status="200 OK"):
    body = b"<html>" + b"lamp " * R.randint(50, 500) + b"</html>"
    n.talk(t, who, SHOP, 80, [("c", f"GET {page} HTTP/1.1\r\nHost: shop.lantern.example\r\nUser-Agent: Mozilla/5.0\r\n\r\n".encode()),
        ("s", f"HTTP/1.1 {status}\r\nContent-Type: text/html\r\nContent-Length: {len(body)}\r\nConnection: close\r\n\r\n".encode() + body)], cut)
for _ in range(45): web(R.uniform(0, 3400), R.choice(visitors), R.choice(["/", "/lamps", "/batteries", "/contact", "/blog/how-to-choose"]))
for pc in pcs[4:]:                                                    # long answers of the DNS: honest pieces
    n.dns(R.uniform(0, 3400), pc, "keys.example", kind=16, texts=[os.urandom(100).hex().encode() for _ in range(11)])
LINUX_PING = lambda size: os.urandom(8) + bytes(8) + bytes(i % 256 for i in range(16, size))
for i in range(40): n.ping(80 * i + 3, pcs[6], SHOP, LINUX_PING(56), i + 1)
for i in range(12): n.ping(2000 + i, tester, sites["news.example"], LINUX_PING(1400), i + 1)    # big and boring: Ada measures the line

# knocks on the door: one with SYN, as everybody does it, and one that never sends any
def scan(t, who, flags, ports, opens):
    sp, ack = R.randint(40000, 60000), 0 if flags != 16 else 1
    for i, p in enumerate(ports):
        s = R.getrandbits(32); n.tcp(t + i * .02, who, sp, SHOP, p, s, 0, flags, window=1024)
        if flags == 2 and p in opens: n.tcp(t + i * .02 + .001, SHOP, p, who, sp, R.getrandbits(32), s + 1, 18); n.tcp(t + i * .02 + .03, who, sp, SHOP, p, s + 1, 0, 4)
        elif p not in opens: n.tcp(t + i * .02 + .001, SHOP, p, who, sp, 0, s + 1, 20)
noisy, silent = outside("198.51.100"), outside("203.0.113")
scan(1200, noisy, 2, R.sample([p for p in range(1, 1000) if p not in (80, 443)], 60) + [80, 443], (80, 443))
hidden = R.choice([8443, 9000, 5432, 6379, 8080, 3306]); ports = R.sample([p for p in range(1, 9999) if p not in (80, 443, hidden)], 38) + [hidden]; R.shuffle(ports)
scan(1500, silent, R.choice([0x00, 0x01, 0x29]), ports, (hidden,))

# a request cut so that no piece has the whole word
page = "/" + R.choice(["shop", "back", "site", "main"]) + "/admin/" + R.choice(["export", "orders", "prices"]) + f"-{R.randint(1000, 9999)}.csv"
cutter = outside("203.0.113"); n.system[cutter] = dict(WINDOWS, ttl=128 - R.randint(6, 18))
web(2200, cutter, page, cut=[24, 8])

# words inside the pings
text = f"Copy of the customers of Lantern, part 1. Tom, Lisbon. Rosa, Porto. Ivan, Madrid. Nadia, Turin. {secret} That is all for today, until tomorrow at the same time. ".encode()
far = outside("203.0.113"); text += b" " * (-len(text) % 48)
for i in range(0, len(text), 48): n.ping(2600 + i / 4, whisperer, far, text[i:i + 48], i // 48 + 1)

# a hello with no name in it, and a certificate that says it
quiet = word(["cloud", "drive", "store"], ["box", "vault", "shelf"]) + ".example"; quiet_ip = outside("203.0.113"); c = n.certificate(quiet, ".")
for i in range(3): n.tls(1000 + 700 * i, shy, quiet_ip, None, R.randint(8000, 20000), 900, program="old", cert=c, alpn=())

# the biggest thing that goes out does not use TCP
away = word(["paper", "amber", "silver"], ["parcel", "ferry", "bridge"]) + ".example"; away_ip = outside("203.0.113")
n.dns(3000, leaker, away, away_ip); n.quic(3000.02, leaker, away_ip, away, R.randint(2_000_000, 2_600_000), 9000, gap=.05)
n.save("office.pcap")
with open("filter.txt", "w") as f: f.write("tcp port 80 or tcp port 443 or udp port 53\n")
for k, v in dict(hops=crossed, scan=silent, open=hidden, page=page, cert=quiet, quic=away).items(): print(f"{k}={v}")
