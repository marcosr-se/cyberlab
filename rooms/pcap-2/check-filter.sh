cd /home/student/bytes || exit 1
[ -s filter.txt ] || { echo "filter.txt is empty: without a filter, the recorder keeps everything and the disk is full in a night."; exit 1; }
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
python3 - "$d" <<'P'
import struct, sys
ip4 = lambda a: bytes(map(int, a.split(".")))
def total(data):
    data += b"\0" * (len(data) % 2); s = sum(struct.unpack(f"!{len(data) // 2}H", data))
    while s >> 16: s = (s & 0xffff) + (s >> 16)
    return ~s & 0xffff
def packet(name, proto, data, place=0, src="10.20.0.77", dst="198.51.100.9"):
    h = struct.pack("!BBHHHBBH4s4s", 0x45, 0, 20 + len(data), 4321, place, 64, proto, 0, ip4(src), ip4(dst)); h = h[:10] + struct.pack("!H", total(h)) + h[12:]
    p = b"\x02\0\0\0\0\x01\x02\0\0\0\0\x02\x08\x00" + h + data
    with open(f"{sys.argv[1]}/{name}.pcap", "wb") as f: f.write(struct.pack("<LHHLLLL", 0xa1b2c3d4, 2, 4, 0, 0, 65535, 1) + struct.pack("<LLLL", 1798012800, 0, len(p), len(p)) + p)
tcp = lambda a, b: struct.pack("!HHLLBBHHH", a, b, 1, 1, 0x50, 24, 500, 0, 0) + b"x" * 40
udp = lambda a, b, n=40: struct.pack("!HHHH", a, b, 8 + n, 0) + b"x" * n
packet("yes-web80", 6, tcp(40000, 80)); packet("yes-web443", 6, tcp(443, 40000)); packet("yes-quic", 17, udp(50000, 443)); packet("yes-quicback", 17, udp(443, 50000))
packet("yes-dns", 17, udp(40000, 53)); packet("yes-dnsback", 17, udp(53, 40000)); packet("yes-dnstcp", 6, tcp(40000, 53)); packet("yes-icmp", 1, b"\x08\0\0\0\0\x01\0\x01" + b"y" * 40); packet("yes-icmp3", 1, b"\x03\x01\0\0\0\0\0\0" + b"y" * 40)
packet("yes-piece", 17, b"z" * 400, 0x2000 | 185); packet("yes-last", 17, b"z" * 400, 370); packet("yes-small", 6, b"/adm" * 2, 3)
packet("no-backup", 6, tcp(40000, 873), 0x4000); packet("no-backupback", 6, tcp(873, 40000), 0x4000); packet("no-printer", 6, tcp(40000, 9100), 0x4000)
packet("no-other", 6, tcp(40000, 445), 0x4000); packet("no-udp", 17, udp(40000, 514), 0x4000)
P
out=$(tcpdump -n -r "$d/yes-dns.pcap" -F filter.txt 2>&1 >/dev/null) || { echo "tcpdump does not understand filter.txt:"; grep -v '^reading' <<< "$out" | head -3; exit 1; }
says() { case $1 in
  *yes-web*) echo "It loses the ordinary web, TCP 80 and 443. That worked before.";;
  *yes-quic*) echo "It still loses the web that goes over UDP 443 (QUIC).";;
  *yes-dnstcp*) echo "It loses the DNS when it goes over TCP.";;
  *yes-dns*) echo "It loses the questions or the answers of the DNS. That worked before.";;
  *yes-icmp*) echo "It loses ICMP: the pings that carry words would go out again, unseen.";;
  *yes-*) echo "It loses the pieces that are not the first one. They have no ports: you need the place of the piece.";;
  *no-backup*) echo "It keeps the backups (port 873), and tonight the disk is full.";;
  *no-printer*) echo "It keeps what goes to the printers (port 9100), and tonight the disk is full.";;
  *) echo "It keeps things that are not in the table. Say what you want to keep, and nothing else.";;
esac; }
for f in "$d"/yes-web* "$d"/yes-q* "$d"/yes-dns* "$d"/yes-icmp* "$d"/yes-[pls]* "$d"/no-*; do
  n=$(tcpdump -n -r "$f" -F filter.txt 2>/dev/null </dev/null | grep -c .)
  case $f in *yes-*) [ "$n" -ge 1 ];; *) [ "$n" -eq 0 ];; esac || { says "$f"; exit 1; }
done
echo "The web, the DNS, the pings and every piece are kept, and the disk will last."
