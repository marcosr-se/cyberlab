cd /home/student/memory || exit 1
s=/home/student/memory/case.yar
[ -f $s ] || { echo "I cannot find ~/memory/case.yar."; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; mkdir "$T/bad" "$T/good" "$T/dump"
vol -o "$T/dump" -f memory.raw windows.malware.malfind --dump > /dev/null 2>&1 || { echo "memory.raw is not as it was. Stop the machine and start it."; exit 1; }
# new brothers with the same marks, and new clean programs with only one of them
python3 - "$T" <<'P'
import glob, os, re, sys
T = sys.argv[1]; texts = lambda f: {x.decode().rstrip("\0") for x in re.findall(rb"[\x20-\x7e]{10,}", open(f, "rb").read())}
a, b = (texts(f"files/{n}.bin") for n in ("one", "two")); normal = set.intersection(*(texts(f) for f in glob.glob("clean/*"))); marks = sorted((a & b) - normal)
def put(name, *t): open(f"{T}/{name}", "wb").write(b"MZ\x90\0" + os.urandom(300) + b"".join(b"\0" + x.encode() + b"\0" + bytes(9) for x in t) + os.urandom(300))
rest = sorted(normal)
put("bad/one", *rest, "https://192.0.2.77/other", *marks, "build 9.9.111 release"); put("bad/two", *marks[::-1], "https://new.example/x", *rest)
for i, m in enumerate(marks): put(f"good/g{i}", *rest, m, "build 4.4.444 release")
put("good/plain", *rest, "https://lantern.example/in"); put("good/words", "How to clean a lamp", "tray", "Ticket", "idle")
P
for f in "$T"/dump/*; do if head -c 2 "$f" | grep -q MZ; then mv "$f" "$T/bad/region"; else mv "$f" "$T/good/"; fi; done
chmod -R a+rX "$T"
run() { setpriv --reuid student --regid student --init-groups timeout 20 yara $s "$1"; }
o=$(run "$T/bad" 2>&1); grep -q "error" <<< "$o" && { echo "YARA does not understand the rule:"; grep error <<< "$o" | head -3; exit 1; }
f=$(run files 2>/dev/null)
for x in one two; do grep -q "files/$x.bin" <<< "$f" || { echo "It does not find files/$x.bin, one of the two programs of the disk."; exit 1; }; done
grep -q "bad/region" <<< "$o" || { echo "It finds the two files, and not the program that was only in the memory. Save that one with --dump, and look at what the three have in common."; exit 1; }
c=$(run clean 2>/dev/null); [ -z "$c" ] || { echo "It marks a good program: $(head -1 <<< "$c" | sed 's/.*clean/clean/'). Which of your texts does it have?"; exit 1; }
for x in one two; do grep -q "bad/$x" <<< "$o" || { echo "I have made a new brother of the family, with another server and another version, and your rule does not find it. Do not use what changes."; exit 1; }; done
c=$(run "$T/good" 2>/dev/null); [ -z "$c" ] || { echo "It also marks new clean programs, which have only one of the texts by chance, or normal texts of any program. Ask for more than one."; exit 1; }
echo "It finds the two files, the one that was only in the memory and its new brothers, and no good program."
