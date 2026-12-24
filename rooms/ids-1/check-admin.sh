r=/root/ids/admin.rules
[ -s $r ] || { echo "I cannot find ~/ids/admin.rules."; exit 1; }
d=$(mktemp -d)
python3 - "$d" <<'P'
import sys; sys.path.insert(0, "/lab"); sys.dont_write_bytecode = True
import netpcap as n
def visit(t, who, uri, agent="Mozilla/5.0"): n.talk(t, who, "10.20.0.10", 80, f"GET {uri} HTTP/1.1\r\nHost: shop.lantern.example\r\nUser-Agent: {agent}\r\n\r\n".encode(), b"HTTP/1.1 200 OK\r\nContent-Type: text/html\r\nContent-Length: 2\r\nConnection: close\r\n\r\nok")
for i, u in enumerate(["/", "/lamps", "/blog/administration-of-a-shop", "/help?topic=/admin", "/contact"]): visit(10 + i, "192.0.2.61", u)
for i, u in enumerate(["/admin", "/admin/orders", "/admin/users"]): visit(30 + i, "10.20.0.88", u)
n.save(sys.argv[1] + "/normal.pcap")
visit(10, "192.0.2.61", "/lamps"); visit(20, "198.51.100.7", "/admin"); visit(30, "203.0.113.90", "/admin/login?next=/", "curl/8.0"); visit(40, "10.20.0.88", "/admin")
n.save(sys.argv[1] + "/attack.pcap")
P
out=$(ids-try $r "$d/attack.pcap") || { echo "$out"; exit 1; }
for a in 198.51.100.7 203.0.113.90; do grep -q "$a" <<< "$out" || { echo "Somebody outside asked for /admin, and the rule did not see it ($a)."; exit 1; }; done
grep -qE '192\.0\.2\.61|10\.20\.0\.88' <<< "$out" && { echo "It warns about somebody who should not set it off:"; echo "$out" | grep -E '192\.0\.2\.61|10\.20\.0\.88' | head -3; exit 1; }
out=$(ids-try $r "$d/normal.pcap"); [ "$out" = "No alerts." ] || { echo "In a capture with only normal visits, it warns:"; echo "$out" | head -3; exit 1; }
echo "It sees the two visitors from outside, and leaves the office and the blog alone."
