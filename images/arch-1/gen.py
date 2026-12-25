import os, random, sys
from datetime import datetime, timedelta
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
R = random.SystemRandom()
def save(name, lines): open(name, "w").write("\n".join(lines) + "\n")
mac = lambda: "02:" + ":".join(f"{R.randint(0, 255):02x}" for _ in range(5))
net = {"office": 10, "servers": 20, "dmz": 30, "cameras": 40, "guests": 50}
D = [("website", "dmz", "443 22", "the shop, for everybody"), ("orders-db", "servers", "5432 22", "the database of the orders"), ("panel", "servers", "443 22", "the panel and the shared files"),
 ("names", "servers", "53 22", "the server of names"), ("recorder", "servers", "443 22", "keeps what the cameras see"), ("salaries", "servers", "443 22", "the program of the salaries")]
D += [(f"camera-{i}", "cameras", "554 80", "a camera") for i in range(1, R.randint(4, 7))]
pcs = ["pc-ada"] + [f"pc-{n}" for n in R.sample("tom leo nina mia vera sara hugo lena paul".split(), R.randint(5, 8))]
D += [(p, "office", "445", "a computer of the office") for p in pcs] + [("printer", "office", "9100 80", "the printer")]
D += [(f"visitor-{i}", "guests", "", "the phone of a visitor") for i in (1, 2)]
last = {z: 9 for z in net}; rows = []; ip = {}; hw = {}
for name, z, doors, what in D: last[z] += R.randint(1, 6); ip[name] = f"10.13.{net[z]}.{last[z]}"; hw[name] = mac(); rows.append(f"{name},{z},{ip[name]},{hw[name]},{doors},{what}")
save("devices.csv", ["name,zone,address,mac,doors,what"] + rows)
save("rules.txt", ["# allow or deny, FROM, TO, PORT. The first line that fits decides.", "allow any any any"])
save("needs.csv", ["who,to,port,what for", "internet,dmz,443,the customers buy in the shop", "dmz,servers,5432,the shop writes the orders", "office,servers,443,the panel and the files", "office,servers,53,the names", "pc-ada,servers,22,Ada looks after the machines",
 "servers,cameras,554,the recorder asks the cameras for the picture", "office,internet,443,everybody works on the internet", "servers,internet,443,the updates", "guests,internet,443,the visitors look at their mail"])
flat = sum(len(d[2].split()) for d in D if d[0] != "camera-1")

# The same machines, looked at by their two addresses
S = [d for d in D if d[1] in ("servers", "dmz")]; odd = R.choice([d[0] for d in S if d[1] == "servers"]); shut = {d[0]: [p for p in d[2].split() if p != "22"] for d in S}
save("open4.txt", sorted(f"{d[0]} {p}" for d in S for p in shut[d[0]])); save("open6.txt", sorted([f"{d[0]} {p}" for d in S for p in shut[d[0]]] + [f"{odd} 22"]))

# Who has which address, in the office. In the middle of the morning, one machine begins to say that it is the way out
gate, gmac = "10.13.10.1", mac(); liar = R.choice([p for p in pcs if p != "pc-ada"]); t0 = datetime(2027, 9, 13, 8); L = []
for k in range(0, 9 * 60, 12):
    n = R.choice(pcs + ["printer"]); L.append((t0 + timedelta(minutes=k, seconds=R.randint(0, 50)), ip[n], hw[n]))
    if k % 60 == 0: L.append((t0 + timedelta(minutes=k + 5), gate, gmac))
b = R.randint(150, 260)
for k in range(24): L.append((t0 + timedelta(minutes=b, seconds=2 * k), gate, hw[liar]))
save("arp.log", [f"{t:%H:%M:%S} {a} is at {m}" for t, a, m in sorted(L)])

# The Wi-Fi that is heard from the meeting room
ours = [mac(), mac()]; false = mac(); W = [("Lantern", ours[0], "WPA3-Enterprise", -48), ("Lantern", ours[1], "WPA3-Enterprise", -61), ("Lantern-guests", mac(), "WPA3-Personal", -50), ("Lantern", false, "open", -39), ("Cafe Porto", mac(), "WPA2-Personal", -77), ("printer-setup", mac(), "open", -80)]
R.shuffle(W); save("wifi.csv", ["name,mac,protection,strength"] + [f"{a},{b},{c},{d}" for a, b, c, d in W]); save("our-wifi.txt", ["The aerials that we have put up:", f"meeting room  {ours[0]}", f"warehouse     {ours[1]}"])
print(f"flat={flat}\nsix={odd}\nliar={liar}\ntwin={false}")
