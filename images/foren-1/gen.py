import io, os, random, sys, time, zipfile
from datetime import datetime, timedelta
case, files = sys.argv[1], sys.argv[2]; os.makedirs(case, exist_ok=True)
R = random.SystemRandom()
def put(name, data, when):
    p = os.path.join(files, name); open(p, "wb").write(data); os.utime(p, (when.timestamp(),) * 2)
day = lambda d: datetime(2026, 12, d, R.randint(8, 20), R.randint(0, 59))

# Files of the USB stick
jpg = lambda: b"\xff\xd8\xff\xe0\x00\x10JFIF\x00\x01\x01\x00\x00\x01\x00\x01\x00\x00" + os.urandom(R.randint(9000, 40000)) + b"\xff\xd9"
photos = [f"photo-{n}.jpg" for n in R.sample(range(10, 99), 6)]; disguise = photos[0]
d = R.randint(8, 18)
for p in photos[1:]: put(p, jpg(), day(R.choice([x for x in range(2, 20) if x != d])))
z = io.BytesIO()
with zipfile.ZipFile(z, "w") as f: f.writestr("customers.csv", "name,city\n" + "\n".join(f"customer {i},{R.choice(['Madrid', 'Vigo', 'Leon', 'Cadiz'])}" for i in range(400)))
put(disguise, z.getvalue(), day(d))
put("notes.txt", b"Buy batteries for the lamp.\nCall the dentist.\n", day(4))
put("shopping.txt", b"Milk, bread, oranges.\n", day(3))

# Who has had the copy, and which hash each person wrote down
good = "%064x" % R.getrandbits(256); changed = "%064x" % R.getrandbits(256)
people = ["Mia", "Leo", "Sara", "Tom", "Nina", "Omar"]; R.shuffle(people); people = people[:5]
k = R.randint(1, 3); t = datetime(2026, 12, 21, 9, 0)
lines = ["Laptop of the reception. Copy: laptop.img", "", "when (UTC)        received by  sha256 on arrival"]
for i, p in enumerate(people):
    lines.append(f"{t:%Y-%m-%d %H:%M}  {p:<11}  {good if i <= k else changed}"); t += timedelta(hours=R.randint(3, 9), minutes=R.randint(0, 59))
open(os.path.join(case, "custody.txt"), "w").write("\n".join(lines) + "\n")

# A small piece of memory: noise, with the texts of the programs that were open
site = f"http://{R.choice(['quiet', 'paper', 'amber', 'hollow'])}{R.choice(['river', 'garden', 'station', 'bridge'])}{R.randint(10, 99)}.example/collect"
texts = [b"/usr/lib/firefox/firefox", b"https://weather.example/madrid", b"https://portal.lantern.example/holidays", b"LANG=en_GB.UTF-8",
         b"PATH=/usr/local/bin:/usr/bin:/bin", b"/home/reception/.cache/helper --quiet --every 60", b"POST " + site.encode(), b"User-Agent: helper/1.0", b"cups-browsed", b"/usr/bin/gnome-shell"]
def noise(size):
    # By pure chance, noise can write one of the words that the student looks for
    while True:
        n = os.urandom(size)
        if b"POST" not in n and b"http" not in n: return n
mem = bytearray()
for x in texts: mem += noise(R.randint(60_000, 200_000)) + b"\0" + x + b"\0"
open(os.path.join(case, "memory.raw"), "wb").write(bytes(mem) + noise(90_000))
for a, b in dict(tampered=people[k], disguise=disguise, when=f"2026-12-{d:02d}", memory=site).items(): print(f"{a}={b}")
