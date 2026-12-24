"""Writes a capture file by hand: an ordinary morning in an office, and one computer that is not well."""
import base64, hashlib, os, random, struct, sys
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
secret = os.environ.get("SECRET", "FLAG{rehearsal}")
R = random.SystemRandom(); packets = []
START = 1798012800        # 23 December 2026, 08:00 UTC
ip4 = lambda a: bytes(map(int, a.split(".")))
def total(data):
    if len(data) % 2: data += b"\0"
    s = sum(struct.unpack(f"!{len(data) // 2}H", data))
    while s >> 16: s = (s & 0xffff) + (s >> 16)
    return ~s & 0xffff
def mac(a): return b"\x02\x00" + ip4(a) if a.startswith("10.20.") else b"\x02\x00\x0a\x14\x00\x01"
def ip(t, src, dst, proto, data):
    head = struct.pack("!BBHHHBBH4s4s", 0x45, 0, 20 + len(data), R.randint(1, 65000), 0x4000, 64, proto, 0, ip4(src), ip4(dst))
    head = head[:10] + struct.pack("!H", total(head)) + head[12:]
    packets.append((t, mac(dst) + mac(src) + b"\x08\x00" + head + data))
def tcp(t, src, sp, dst, dp, seq, ack, flags, data=b""):
    h = struct.pack("!HHLLBBHHH", sp, dp, seq & 0xffffffff, ack & 0xffffffff, 0x50, flags, 64000, 0, 0)
    pseudo = ip4(src) + ip4(dst) + struct.pack("!BBH", 0, 6, len(h) + len(data))
    ip(t, src, dst, 6, h[:16] + struct.pack("!H", total(pseudo + h + data)) + h[18:] + data)
def udp(t, src, sp, dst, dp, data):
    h = struct.pack("!HHHH", sp, dp, 8 + len(data), 0)
    pseudo = ip4(src) + ip4(dst) + struct.pack("!BBH", 0, 17, len(h) + len(data))
    ip(t, src, dst, 17, h[:6] + struct.pack("!H", total(pseudo + h + data)) + data)
def talk(t, c, s, port, ask, answer):
    """A whole TCP conversation: hello, request, response, goodbye."""
    sp, a, b = R.randint(32000, 60000), R.getrandbits(31), R.getrandbits(31); d = 0.004
    tcp(t, c, sp, s, port, a, 0, 2); tcp(t + d, s, port, c, sp, b, a + 1, 18); tcp(t + 2 * d, c, sp, s, port, a + 1, b + 1, 16)
    a += 1; b += 1; t += 3 * d
    for who, data in (("c", ask), ("s", answer)):
        for i in range(0, len(data), 1400):
            piece = data[i:i + 1400]; t += d / 4
            if who == "c": tcp(t, c, sp, s, port, a, b, 24, piece); a += len(piece); tcp(t + d / 8, s, port, c, sp, b, a, 16)
            else: tcp(t, s, port, c, sp, b, a, 24, piece); b += len(piece); tcp(t + d / 8, c, sp, s, port, a, b, 16)
    tcp(t + d, c, sp, s, port, a, b, 17); tcp(t + 2 * d, s, port, c, sp, b, a + 1, 17); tcp(t + 3 * d, c, sp, s, port, a + 1, b + 1, 16)
DNS = "10.20.0.2"
def dns(t, c, name, address=None):
    i, sp = R.getrandbits(16), R.randint(32000, 60000)
    q = b"".join(bytes([len(p)]) + p.encode() for p in name.split(".")) + b"\0" + struct.pack("!HH", 1, 1)
    udp(t, c, sp, DNS, 53, struct.pack("!HHHHHH", i, 0x0100, 1, 0, 0, 0) + q)
    if address: udp(t + .002, DNS, 53, c, sp, struct.pack("!HHHHHH", i, 0x8180, 1, 1, 0, 0) + q + b"\xc0\x0c" + struct.pack("!HHLH", 1, 1, 300, 4) + ip4(address))
    else: udp(t + .002, DNS, 53, c, sp, struct.pack("!HHHHHH", i, 0x8183, 1, 0, 0, 0) + q)
def http(t, c, host, address, page, body, method="GET", extra="", kind="text/html", data=b"", status="200 OK"):
    dns(t, c, host, address)
    ask = f"{method} {page} HTTP/1.1\r\nHost: {host}\r\nUser-Agent: Mozilla/5.0\r\n{extra}" + (f"Content-Length: {len(data)}\r\n" if data else "") + "\r\n"
    talk(t + .01, c, address, 80, ask.encode() + data, f"HTTP/1.1 {status}\r\nContent-Type: {kind}\r\nContent-Length: {len(body)}\r\nConnection: close\r\n\r\n".encode() + body)

pool = R.sample(range(20, 240), 12)
pcs = [f"10.20.0.{pool.pop()}" for _ in range(6)]; victim = pcs[0]
server, printer = f"10.20.0.{pool.pop()}", f"10.20.0.{pool.pop()}"
sites = {f"{w}.example": f"192.0.2.{R.randint(2, 250)}" for w in ["news", "weather", "recipes", "music", "travel"]}
page = lambda n: b"<html><p>" + b"hello " * n + b"</p></html>"
for pc in pcs:
    for _ in range(R.randint(14, 22)):
        h = R.choice(list(sites)); http(R.uniform(0, 3000), pc, h, sites[h], R.choice(["/", "/today", "/list", "/photo"]), page(R.randint(100, 3000)))
for _ in range(20): http(R.uniform(0, 3000), R.choice(pcs[1:]), "intranet.lantern.example", printer, "/menu", page(60))
# a colleague downloads something normal, bigger than the bad one
http(700, pcs[1], "files.lantern.example", printer, "/manual-printer.pdf", b"%PDF-1.4 " + os.urandom(90_000), kind="application/pdf")

bad = R.choice(["amber", "hollow", "paper"]) + R.choice(["river", "garden", "bridge"]) + str(R.randint(10, 99)) + ".example"
bad_ip = f"203.0.113.{R.randint(2, 250)}"
file = R.choice(["invoice", "delivery", "holidays"]) + f"-{R.randint(1000, 9999)}.exe"
body = b"This is a harmless text file made for a lesson. " + os.urandom(6000)
http(1200, victim, bad, bad_ip, "/" + file, body, kind="application/octet-stream")
port = R.choice([8000, 8080, 8081, 8888])
ports = R.sample([p for p in range(1, 9000) if p != port], 180) + [port]; R.shuffle(ports)
for i, p in enumerate(ports):
    t, sp, a = 1500 + i * .01, R.randint(32000, 60000), R.getrandbits(31)
    tcp(t, victim, sp, server, p, a, 0, 2)
    if p == port: tcp(t + .001, server, p, victim, sp, 77, a + 1, 18); tcp(t + .002, victim, sp, server, p, a + 1, 78, 4)
    else: tcp(t + .001, server, p, victim, sp, 0, a + 1, 20)
password = R.choice(["Summer", "Winter", "Lantern", "Madrid"]) + str(R.randint(2020, 2026)) + "!"
talkto = lambda t, pw, status, b: talk(t, victim, server, port, f"GET /customers HTTP/1.1\r\nHost: {server}:{port}\r\nAuthorization: Basic {base64.b64encode(('admin:' + pw).encode()).decode()}\r\n\r\n".encode(),
    f"HTTP/1.1 {status}\r\nContent-Type: text/plain\r\nContent-Length: {len(b)}\r\n\r\n".encode() + b)
for i, w in enumerate(R.sample(["admin", "123456", "lantern", "letmein", "qwerty"], 4)): talkto(1600 + 3 * i, w, "401 Unauthorized", b"no\n")
talkto(1615, password, "200 OK", b"name,city\n" + b"customer,Madrid\n" * 900)
tunnel = "".join(R.choice("bcdfghjklmnprstvz") for _ in range(6)) + ".example"
text = f"customers of Lantern, part 1 of 1. {secret} end of the list.".encode().hex()
for i in range(0, len(text), 30): dns(1800 + i, victim, f"{text[i:i + 30]}.{tunnel}")

packets.sort(key=lambda p: p[0])
with open("capture.pcap", "wb") as f:
    f.write(struct.pack("<LHHLLLL", 0xa1b2c3d4, 2, 4, 0, 0, 65535, 1))
    for t, p in packets: f.write(struct.pack("<LLLL", START + int(t), int(t % 1 * 1e6), len(p), len(p)) + p)
for k, v in dict(victim=victim, file=file, hash=hashlib.sha256(body).hexdigest(), scanned=server, open=port, password=password, domain=tunnel).items(): print(f"{k}={v}")
