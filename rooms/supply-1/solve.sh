cd ~/shop
T=$(mktemp); mini-mvn tree > "$T"
echo "count=$(grep -cE '^\[INFO\] (\||   )' $T)"
bad=$(deps-check sbom/shop.json | grep -B 1 'known-exploited list: YES' | head -1 | awk '{print $2}')
# the last direct library above it
echo "parent=$(grep -B 50 ":$bad:" $T | grep -E '^\[INFO\] [+\\]-' | tail -1 | cut -d: -f2)"
for l in $(deps-check sbom/shop.json | grep '^LAB' | awk '{print $2}'); do
  m=$(deps-check sbom/shop.json | grep -A 2 " $l " | tail -1 | awk '{print $1}')
  grep -q "$m(" src/Shop.java && echo "used=$l"
done
# a name that is not in the list of the known ones, but would be with one letter more or less
python3 - "$T" <<'P'
import re, sys
known = [l.strip().split(":")[1] for l in open("popular.txt")]
def close(a, b): return any(a[:i] + a[i + 1:] == b for i in range(len(a))) or any(b[:i] + b[i + 1:] == a for i in range(len(b)))
for name in re.findall(r":([\w.-]+):jar:\d[\w.]*:compile", open(sys.argv[1]).read()):
    if name not in known and any(close(name, k) for k in known): print("impostor=" + name)
P
echo "changed=$(cd libs && sha256sum -c --ignore-missing ../published.sha256 2>/dev/null | grep FAILED | cut -d: -f1)"
cat > who-has.py <<'P'
import json

for name in ["shop", "warehouse", "newsletter", "payroll"]:
    sbom = json.load(open("sbom/" + name + ".json"))
    for library in sbom["components"]:
        if library["name"] == "walnut-zip":
            print(name, library["version"])
P
echo "who=$(python3 who-has.py | grep -E ' 1\.9\.[0-5]$' | cut -d' ' -f1)"
rm -f $T
echo "xz=b"
