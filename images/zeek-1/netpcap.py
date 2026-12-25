"""Writes captures by hand, packet by packet, with real headers: IP pieces, TCP options, TLS hellos and the first packet of QUIC."""
import hashlib, hmac, os, random, struct, subprocess
R = random.SystemRandom(); packets = []
START = 1798012800        # 23 December 2026, 08:00 UTC
ip4 = lambda a: bytes(map(int, a.split(".")))
def total(data):
    if len(data) % 2: data += b"\0"
    s = sum(struct.unpack(f"!{len(data) // 2}H", data))
    while s >> 16: s = (s & 0xffff) + (s >> 16)
    return ~s & 0xffff
def mac(a): return b"\x02\x00" + ip4(a) if a.startswith("10.20.") else b"\x02\x00\x0a\x14\x00\x01"

# Two families of computers, as they come out of the box: TTL, window and options of the SYN.
WINDOWS = dict(ttl=128, window=64240, options=b"\x02\x04\x05\xb4\x01\x03\x03\x08\x01\x01\x04\x02")
LINUX = dict(ttl=64, window=64240, options=b"\x02\x04\x05\xb4\x04\x02\x08\x0a%s\0\0\0\0\x01\x03\x03\x07")
system = {}               # address -> what it shows in our capture
def shows(a): return system.setdefault(a, dict(LINUX, ttl=64 - R.randint(6, 18)) if not a.startswith("10.20.") else LINUX)

def ip(t, src, dst, proto, data, cut=None, ttl=None):
    """cut: the sizes of the pieces. The last size is used until the end."""
    ident, at, n = R.randint(1, 65000), 0, 0; cut = cut or [1480]
    while True:
        size = cut[min(n, len(cut) - 1)]; piece = data[at:at + size]; more = at + size < len(data)
        flags = (0x2000 if more else 0) | at // 8 if more or at else (0 if proto == 1 else 0x4000)
        head = struct.pack("!BBHHHBBH4s4s", 0x45, 0, 20 + len(piece), ident, flags, ttl or shows(src)["ttl"], proto, 0, ip4(src), ip4(dst))
        head = head[:10] + struct.pack("!H", total(head)) + head[12:]
        packets.append((t + n * 1e-5, mac(dst) + mac(src) + b"\x08\x00" + head + piece))
        at += size; n += 1
        if not more: return
def tcp(t, src, sp, dst, dp, seq, ack, flags, data=b"", cut=None, window=None):
    options = b""
    if flags & 2:
        options = shows(src)["options"]
        if b"%s" in options: options = options.replace(b"%s", os.urandom(4))
    h = struct.pack("!HHLLBBHHH", sp, dp, seq & 0xffffffff, ack & 0xffffffff, (20 + len(options)) // 4 << 4, flags, window or (shows(src)["window"] if flags & 2 else 501), 0, 0)
    pseudo = ip4(src) + ip4(dst) + struct.pack("!BBH", 0, 6, len(h) + len(options) + len(data))
    ip(t, src, dst, 6, h[:16] + struct.pack("!H", total(pseudo + h + options + data)) + h[18:] + options + data, cut)
def udp(t, src, sp, dst, dp, data):
    h = struct.pack("!HHHH", sp, dp, 8 + len(data), 0)
    pseudo = ip4(src) + ip4(dst) + struct.pack("!BBH", 0, 17, len(h) + len(data))
    ip(t, src, dst, 17, h[:6] + struct.pack("!H", total(pseudo + h + data)) + data)
def ping(t, src, dst, data, number, answer=True):
    for kind, a, b, d in ((8, src, dst, 0), (0, dst, src, .02))[:2 if answer else 1]:
        m = struct.pack("!BBHHH", kind, 0, 0, 7, number) + data
        ip(t + d, a, b, 1, m[:2] + struct.pack("!H", total(m)) + m[4:])

def talk(t, c, s, port, turns, cut=None, wait=.004, sp=None):
    """A whole TCP conversation. turns: [("c", bytes), ("s", bytes) …]. cut: the first request goes in pieces."""
    sp, a, b, d = sp or R.randint(32000, 60000), R.getrandbits(31), R.getrandbits(31), wait
    tcp(t, c, sp, s, port, a, 0, 2); tcp(t + d, s, port, c, sp, b, a + 1, 18); tcp(t + 2 * d, c, sp, s, port, a + 1, b + 1, 16)
    a += 1; b += 1; t += 3 * d
    for who, data in turns:
        t += d
        for i in range(0, len(data), 1400):
            piece = data[i:i + 1400]; t += d / 4
            if who == "c": tcp(t, c, sp, s, port, a, b, 24, piece, cut); cut = None; a += len(piece)
            else: tcp(t, s, port, c, sp, b, a, 24, piece); b += len(piece)
            if i // 1400 % 2 or i + 1400 >= len(data):
                if who == "c": tcp(t + d / 8, s, port, c, sp, b, a, 16)
                else: tcp(t + d / 8, c, sp, s, port, a, b, 16)
    tcp(t + d, c, sp, s, port, a, b, 17); tcp(t + 2 * d, s, port, c, sp, b, a + 1, 17); tcp(t + 3 * d, c, sp, s, port, a + 1, b + 1, 16)

DNS = "10.20.0.2"
name = lambda n: b"".join(bytes([len(p)]) + p.encode() for p in n.split(".")) + b"\0"
def dns(t, c, n, address=None, kind=1, texts=()):
    i, sp = R.getrandbits(16), R.randint(32000, 60000); q = name(n) + struct.pack("!HH", kind, 1)
    udp(t, c, sp, DNS, 53, struct.pack("!HHHHHH", i, 0x0100, 1, 0, 0, 0) + q)
    answers = [b"\xc0\x0c" + struct.pack("!HHLH", 1, 1, 300, 4) + ip4(address)] if address else [b"\xc0\x0c" + struct.pack("!HHLH", 16, 1, 300, len(x) + 1) + bytes([len(x)]) + x for x in texts]
    udp(t + .002, DNS, 53, c, sp, struct.pack("!HHHHHH", i, 0x8180 if answers else 0x8183, 1, len(answers), 0, 0) + q + b"".join(answers))

# --- TLS ---------------------------------------------------------------------
vec = lambda n, b: len(b).to_bytes(n, "big") + b
def ext(kind, body): return struct.pack("!H", kind) + vec(2, body)
PROGRAMS = {  # what each program offers, and in which order: this is what JA3 and JA4 look at
    "browser": ([0x1301, 0x1303, 0x1302, 0xc02b, 0xc02f, 0xcca9, 0xcca8, 0xc02c, 0xc030, 0xc013, 0xc014], [0x001d, 0x0017, 0x0018]),
    "updater": ([0x1302, 0x1303, 0x1301, 0xc030, 0xc02f], [0x001d, 0x0017]),
    "old": ([0xc030, 0xc02f, 0x009d, 0x009c, 0x0035, 0x002f], [0x0017])}
def client_hello(sni, program="browser", alpn=("h2", "http/1.1"), old=False, quic=b""):
    ciphers, groups = PROGRAMS[program]
    if quic: ciphers = ciphers[:3]
    e = ext(0, vec(2, b"\0" + vec(2, sni.encode()))) if sni else b""
    e += ext(10, vec(2, b"".join(struct.pack("!H", g) for g in groups))) + ext(11, b"\x01\x00") + ext(13, vec(2, bytes.fromhex("0403080404010503080505010806 0601".replace(" ", ""))))
    if alpn: e += ext(16, vec(2, b"".join(vec(1, a.encode()) for a in alpn)))
    if not old: e += ext(43, vec(1, b"\x03\x04" + (b"" if quic else b"\x03\x03"))) + ext(45, b"\x01\x01") + ext(51, vec(2, b"\x00\x1d" + vec(2, os.urandom(32))))
    if quic: e += ext(0x39, quic)
    b = b"\x03\x03" + os.urandom(32) + vec(1, b"" if quic else os.urandom(32)) + vec(2, b"".join(struct.pack("!H", c) for c in ciphers)) + b"\x01\x00" + vec(2, e)
    return b"\x01" + vec(3, b)
def server_hello(old=False):
    e = ext(0xff01, b"\0") if old else ext(43, b"\x03\x04") + ext(51, b"\x00\x1d" + vec(2, os.urandom(32)))
    return b"\x02" + vec(3, b"\x03\x03" + os.urandom(32) + vec(1, os.urandom(32)) + struct.pack("!H", 0xc02f if old else 0x1301) + b"\0" + vec(2, e))
record = lambda kind, b, v=b"\x03\x03": bytes([kind]) + v + vec(2, b)
def sealed(n): return b"".join(record(23, os.urandom(min(16000, n - i))) for i in range(0, n, 16000))
CCS = record(20, b"\x01")
def tls(t, c, s, sni, up, down, program="browser", cert=None, alpn=("h2", "http/1.1"), wait=.004):
    """TLS 1.3, or TLS 1.2 when there is a certificate to show: only there does it travel in the open."""
    hello = record(22, client_hello(sni, program, alpn, old=cert is not None), b"\x03\x01")
    if cert: turns = [("c", hello), ("s", record(22, server_hello(True) + b"\x0b" + vec(3, vec(3, vec(3, cert))) + b"\x0e\0\0\0")),
                      ("c", record(22, b"\x10" + vec(3, vec(1, b"\x04" + os.urandom(64)))) + CCS + record(22, os.urandom(40))), ("s", CCS + record(22, os.urandom(40)))]
    else: turns = [("c", hello), ("s", record(22, server_hello()) + CCS + sealed(2400)), ("c", CCS + sealed(70))]
    talk(t, c, s, 443, turns + [("c", sealed(up)), ("s", sealed(down))], wait=wait)
def certificate(site, folder, issuer=None):
    """A real certificate, made by openssl. Only its shape matters here: nobody trusts the one who signs."""
    c = os.path.join(folder, "c.cnf")
    with open(c, "w") as f: f.write(f"[req]\ndistinguished_name=d\nprompt=no\nx509_extensions=e\n[d]\nO=Lab of Lantern\nCN={site}\n[e]\nsubjectAltName=DNS:{site}\n")
    b = subprocess.run(["openssl", "req", "-x509", "-newkey", "rsa:2048", "-nodes", "-keyout", os.devnull, "-config", c, "-days", "300", "-outform", "DER"], check=True, capture_output=True).stdout
    os.remove(c); return b

# --- QUIC: the first packet is encrypted with a key that anybody can work out (RFC 9001, section 5.2) ------------
def expand(secret, label, n):
    info = struct.pack("!H", n) + vec(1, b"tls13 " + label) + b"\0"; return hmac.new(secret, info + b"\x01", hashlib.sha256).digest()[:n]
def ecb(key, blocks): return subprocess.run(["openssl", "enc", "-aes-128-ecb", "-nopad", "-K", key.hex()], input=blocks, check=True, capture_output=True).stdout
def gcm(key, iv, plain, aad):
    n = (len(plain) + 15) // 16
    out = ecb(key, bytes(16) + b"".join(iv + (i + 1).to_bytes(4, "big") for i in range(n + 1)))
    h, first, stream = int.from_bytes(out[:16], "big"), out[16:32], out[32:]
    c = bytes(a ^ b for a, b in zip(plain, stream)); y = 0
    pad = lambda x: x + bytes(-len(x) % 16)
    m = pad(aad) + pad(c) + struct.pack("!QQ", len(aad) * 8, len(c) * 8)
    for i in range(0, len(m), 16):
        x, z, v = y ^ int.from_bytes(m[i:i + 16], "big"), 0, h
        for k in range(127, -1, -1):
            if x >> k & 1: z ^= v
            v = v >> 1 ^ (0xe1 << 120 if v & 1 else 0)
        y = z
    return c + bytes(a ^ b for a, b in zip(y.to_bytes(16, "big"), first))
varint = lambda n: struct.pack("!H", 0x4000 | n)
def initial(who, first, dcid, scid, message):
    secret = expand(hmac.new(bytes.fromhex("38762cf7f55934b34d179ae6a4c80cadccbb7f0a"), first, hashlib.sha256).digest(), who, 32)
    key, iv, hp = expand(secret, b"quic key", 16), expand(secret, b"quic iv", 12), expand(secret, b"quic hp", 16)
    head = b"\xc3\0\0\0\x01" + vec(1, dcid) + vec(1, scid) + b"\0"; number = b"\0\0\0\0"
    plain = b"\x06\0" + varint(len(message)) + message; plain += bytes(1200 - len(head) - 2 - 4 - 16 - len(plain))
    head += varint(4 + len(plain) + 16)
    body = gcm(key, iv, plain, head + number); mask = ecb(hp, body[:16])
    return bytes([head[0] ^ mask[0] & 15]) + head[1:] + bytes(a ^ b for a, b in zip(number, mask[1:5])) + body
def quic(t, c, s, sni, up, down, gap=.002):
    sp, dcid, mine, theirs = R.randint(49152, 65000), os.urandom(8), os.urandom(8), os.urandom(8)
    udp(t, c, sp, s, 443, initial(b"client in", dcid, dcid, mine, client_hello(sni, alpn=("h3",), quic=b"\x0f" + vec(1, mine))))
    udp(t + .02, s, 443, c, sp, initial(b"server in", dcid, mine, theirs, server_hello()))
    udp(t + .021, s, 443, c, sp, b"\xe1\0\0\0\x01" + vec(1, mine) + vec(1, theirs) + varint(1100) + os.urandom(1100))
    t += .04
    short = lambda who, n: bytes([0x40 | R.getrandbits(5)]) + who + os.urandom(n)
    for i in range(0, up, 1200):
        t += gap; udp(t, c, sp, s, 443, short(theirs, min(1200, up - i)))
        if i // 1200 % 8 == 7: udp(t + .001, s, 443, c, sp, short(mine, 30))
    for i in range(0, down, 1200):
        t += gap; udp(t, s, 443, c, sp, short(mine, min(1200, down - i)))
        if i // 1200 % 8 == 7: udp(t + .001, c, sp, s, 443, short(theirs, 30))

def save(file):
    packets.sort(key=lambda p: p[0])
    with open(file, "wb") as f:
        f.write(struct.pack("<LHHLLLL", 0xa1b2c3d4, 2, 4, 0, 0, 65535, 1))
        for t, p in packets: f.write(struct.pack("<LLLL", START + int(t), int(t % 1 * 1e6), len(p), len(p)) + p)
    packets.clear()
