"""Everything here is inert: text files that play the part of malicious programs. None of them does anything."""
import base64, os, random, struct, sys
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
R = random.SystemRandom()
name = lambda: R.choice(["quiet", "paper", "amber", "hollow", "silver"]) + R.choice(["river", "garden", "station", "bridge"]) + str(R.randint(10, 99)) + ".example"
server, config, mutex = name(), name(), "Global\\" + R.choice(["PaperBoat", "TinDrum", "GlassFrog"]) + str(R.randint(100, 999))

inner = f"# This is a harmless text for a lesson. It does nothing.\nSERVER=http://{server}/orders\nEVERY=300\nCOPY_TO=/home/shared/.fonts/nm-applett\n"
open("update.sh", "w").write("#!/bin/sh\n# System update - do not remove\nX=\"" + base64.b64encode(inner.encode()).decode() + "\"\n"
  "# The original program decoded X and ran it here. This line has been taken out.\necho \"Your system is up to date.\"\n")

key = R.randint(17, 120)
data = [b ^ key for b in f"server={config};every=60;user=backup".encode()]
open("invoice.py", "w").write(f"# Part of a program that somebody received as an invoice. The dangerous parts have been taken out.\nkey = {key}\nsettings = {data}\n\nprint(\"Loading your invoice...\")\n")

# Only the header of a Windows program, so that the command "file" recognises it. After it there is noise and texts: there is no code.
stub = b"!This program cannot be run in DOS mode.\r\r\n$"
header = b"MZ" + b"\0" * 58 + struct.pack("<L", 128) + stub.ljust(64, b"\0") + b"PE\0\0" + struct.pack("<HHLLLHH", 0x8664, 0, 0, 0, 0, 240, 0x22) \
  + struct.pack("<H", 0x20b) + b"\0" * 66 + struct.pack("<H", 2) + b"\0" * 170
usual = [b"KERNEL32.dll", b"CreateFileW", b"ReadFile", b"CreateMutexW", b"CloseHandle", b"USER32.dll", b"MessageBoxW", b"WINHTTP.dll", b"WinHttpOpen"]
texts = [b"PaperBoat loader 2.1", b"User-Agent: viewer/1.0", b"http://" + server.encode() + b"/orders", mutex.encode(), b"C:\\Users\\kai\\projects\\boat\\loader.pdb"]
open("viewer.bin", "wb").write(header + os.urandom(500) + b"\0" + b"\0".join(usual) + b"\0" + os.urandom(500) + b"\0" + b"\0".join(texts) + b"\0" + os.urandom(300))

# A family and its neighbours, to practise with rules
os.makedirs("family"); os.makedirs("clean")
word = lambda: "".join(R.choice("abcdefghijklmnop") for _ in range(R.randint(5, 11))).encode()
noise = lambda n: b"\0".join([word() for _ in range(n)]) + os.urandom(200)
for i in range(4):
    p = [b"PaperBoat loader " + f"{R.randint(1, 3)}.{R.randint(0, 9)}".encode(), b"COPY_TO=/home/shared/.fonts/", b"http://" + name().encode() + b"/orders"]; R.shuffle(p)
    open(f"family/sample-{i + 1}.bin", "wb").write(noise(20) + b"\0" + b"\0".join(p) + b"\0" + noise(20))
extra = [b"Paper boats: how to fold them", b"http://shop.example/orders", b"COPY_TO=/backup/photos", b"/home/shared/documents", b"boot loader 2.1", b"http://pizza.example/orders"]
for i in range(18): open(f"clean/file-{i + 1:02d}.bin", "wb").write(noise(20) + b"\0" + extra[i % 6] + b"\0" + noise(20))
print(f"server={server}\nconfig={config}\nmutex={mutex}")
