import os, random, sys
sys.path.insert(0, "/lab"); sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import netpcap as n
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
R = random.SystemRandom()
SERVER = "10.20.0.10"; pool = R.sample(range(20, 240), 14)
people = [f"192.0.2.{pool.pop()}" for _ in range(6)]; office = f"10.20.0.{pool.pop()}"; scout = f"203.0.113.{pool.pop()}"; curious = f"198.51.100.{pool.pop()}"
page = lambda k: b"<html>" + b"lamp " * k + b"</html>"
def visit(t, who, uri, agent="Mozilla/5.0", status="200 OK"):
    b = page(R.randint(20, 400))
    n.talk(t, who, SERVER, 80, f"GET {uri} HTTP/1.1\r\nHost: shop.lantern.example\r\nUser-Agent: {agent}\r\n\r\n".encode(),
           f"HTTP/1.1 {status}\r\nContent-Type: text/html\r\nContent-Length: {len(b)}\r\nConnection: close\r\n\r\n".encode() + b)
for _ in range(60): visit(R.uniform(0, 900), R.choice(people), R.choice(["/", "/lamps", "/batteries", "/contact", "/blog/administration-of-a-shop"]))
for _ in range(8): visit(R.uniform(0, 900), office, "/admin/orders")
for i, u in enumerate(["/", "/old", "/test", "/cgi-bin/", "/backup", "/phpinfo.php"]): visit(400 + i, scout, u, "Mozilla/5.00 (Nikto/2.5.0)", "404 Not Found")
for i, u in enumerate(["/admin", "/admin/login", "/admin/users"]): visit(600 + 9 * i, curious, u, status="403 Forbidden")
n.save("morning.pcap")
for i in range(9): n.talk(100 + 20 * i, curious, SERVER, 443, b"\x17\x03\x03" + os.urandom(300), b"\x17\x03\x03" + os.urandom(900))
n.save("encrypted.pcap")
open("example.rules", "w").write('alert http $EXTERNAL_NET any -> $HOME_NET any (msg:"A web scanner is visiting us"; http.user_agent; content:"nikto"; nocase; sid:1000001; rev:1;)\n')
print(f"scout={scout}")
