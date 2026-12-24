run() { if [ "$(id -u)" = 0 ]; then setpriv --reuid student --regid student --init-groups env HOME=/home/student "$@"; else "$@"; fi; }
run python3 - <<'P'
import json, os, re, subprocess
os.chdir("/home/student/shop")
tree = subprocess.run(["mini-mvn", "tree"], stdout=subprocess.PIPE, universal_newlines=True).stdout
c = "/srv/central" if os.path.isdir("/srv/central") else os.path.expanduser("~/.central")
index, flaws = json.load(open(c + "/index.json")), {f["library"]: f for f in json.load(open(c + "/advisories.json"))}
number = lambda v: [int(x) for x in v.split(".")]
pom = open("pom.xml").read(); src = open("src/Shop.java").read()
pom = re.sub(r"    <dependency>\s*<groupId>[^<]*</groupId>\s*<artifactId>(comons-lang3|logback-clasic|commons-codecs|mokito-core|httpclients5)</artifactId>.*?</dependency>\n", "", pom, flags=re.S)
def good(name, version, seen=()):
    if name in flaws and number(version) < number(flaws[name]["repaired_in"]): return False
    return all(good(n, v) for n, v in index[name]["versions"][version]["brings"])
def update(m):
    name, version = m[1], m[2]
    if version.startswith("["): version = "1.1.0"
    if not good(name, version): version = next(v for v in sorted(index[name]["versions"], key=number) if number(v) > number(version) and good(name, v))
    return m[0].replace(">" + m[2] + "<", ">" + version + "<")
old = dict(re.findall(r"<artifactId>([^<]*)</artifactId>\s*<version>([^<]*)</version>", pom))
pom = re.sub(r"<artifactId>([^<]*)</artifactId>\s*<version>([^<]*)</version>", lambda m: m[0] if m[1] == "shop" else update(m), pom)
new = dict(re.findall(r"<artifactId>([^<]*)</artifactId>\s*<version>([^<]*)</version>", pom))
for end, call in (("-web", "Page.show("), ("-pdf", "Pdf.write("), ("-mail", "Mail.send(")):
    for n in new:
        if n.endswith(end) and new[n].split(".")[0] != old[n].split(".")[0]: src = src.replace(call, call + '"The shop", ')
open("pom.xml", "w").write(pom); open("src/Shop.java", "w").write(src)
P
cd /home/student/shop && run bash -c 'rm "$(cd libs && sha256sum -c --ignore-missing ../published.sha256 2>/dev/null | grep FAILED | cut -d: -f1 | sed s,^,libs/,)"; mini-mvn build'
