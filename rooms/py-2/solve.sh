cd "$(mktemp -d)"
cat > sums.py <<'T'
import socket
s = socket.create_connection(("target", 4000), timeout=5)
f = s.makefile("rw")
print(f.readline())
for i in range(50):
    parts = f.readline().split()
    total = int(parts[0]) + int(parts[2])
    f.write(str(total) + "\n")
    f.flush()
print(f.readline())
T
echo "sums=$(python3 sums.py | grep -o 'FLAG{.*}')"
cat > ports.py <<'T'
import socket

def is_open(host, port):
    s = socket.socket()
    s.settimeout(1)
    result = s.connect_ex((host, port))
    s.close()
    return result == 0

for port in range(6000, 6201):
    if is_open("target", port):
        print(port)
T
echo "ports=$(python3 ports.py | paste -sd' ')"
cat > visits.py <<'T'
import urllib.request
text = urllib.request.urlopen("http://target/visits.txt").read().decode()
times = {}
for line in text.splitlines():
    ip, page, code = line.split()
    if code == "403":
        times[ip] = times.get(ip, 0) + 1
print(max(times, key=times.get))
T
echo "visitor=$(python3 visits.py)"
