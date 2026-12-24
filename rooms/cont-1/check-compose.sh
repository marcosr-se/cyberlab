# As the student: compose.yaml, read as Docker would read it. First what the shop needs, and then what it does not.
cd /home/student/shop 2>/dev/null || { echo "I cannot find the folder ~/shop."; exit 1; }
f=compose.yaml; [ -f $f ] || { echo "I cannot find ~/shop/compose.yaml."; exit 1; }
python3 - $f <<'P'
import posixpath, re, sys, yaml
def stop(text): print(text); sys.exit(1)
try: doc = yaml.safe_load(open(sys.argv[1]))
except yaml.YAMLError as e:
    m = getattr(e, "problem_mark", None)
    stop("compose.yaml is not good YAML" + (f". Look near line {m.line + 1}: the spaces at the beginning, and the space after each colon." if m else "."))
services = (doc or {}).get("services") if isinstance(doc, dict) else None
if not isinstance(services, dict): stop("compose.yaml has no services.")
for n in ("shop", "db"):
    if not isinstance(services.get(n), dict): stop(f"The service {n} is not in compose.yaml. Its name starts with two spaces, under services.")
shop, db = services["shop"], services["db"]
KNOWN = set("build image command entrypoint environment env_file ports expose volumes networks network_mode depends_on restart user working_dir privileged cap_add cap_drop security_opt read_only tmpfs mem_limit memswap_limit mem_reservation cpus pids_limit deploy init hostname container_name healthcheck labels logging secrets configs pid ipc uts userns_mode devices group_add ulimits stop_grace_period stop_signal extra_hosts dns shm_size platform pull_policy profiles sysctls cgroup cgroup_parent cpu_shares oom_score_adj tty stdin_open".split())
for n, s in services.items():
    for k in s or {}:
        if k not in KNOWN and not str(k).startswith("x-"): stop(f"Docker does not know «{k}», in {n}. Is it the name of another option, or is it in the wrong column?")
listed = lambda x: [] if x is None else x if isinstance(x, list) else [x]

# ---- ports and folders, in their short and long shapes ----
def ports(s):
    for p in listed(s.get("ports")):
        if isinstance(p, dict): yield str(p.get("host_ip", "")), str(p.get("published", "")), str(p.get("target"))
        else:
            piece = re.sub(r"/(tcp|udp)$", "", str(p)); head, _, target = piece.rpartition(":"); ip, _, out = head.rpartition(":")
            yield ip.strip("[]"), out, target
def volumes(s):
    """(from, to, only to read, kind)"""
    for v in listed(s.get("volumes")):
        if isinstance(v, dict): yield str(v.get("source", "")), str(v.get("target", "")), bool(v.get("read_only")), v.get("type", "volume")
        else:
            w = str(v).split(":"); a, b, opts = (w + ["", ""])[:3] if len(w) > 1 else ("", w[0], "")
            yield a, b, "ro" in opts.split(","), "bind" if a[:1] in "/.~" and a else "volume"
local = lambda ip: ip in ("127.0.0.1", "::1", "localhost")

# ---- first, the shop has to work ----
if not shop.get("build") and not shop.get("image"): stop("The service shop has lost its line «build: .»: there is no image to start.")
if not any(t == "8080" and o == "8080" and not local(ip) for ip, o, t in ports(shop)): stop("Nobody can visit the shop: its port 8080 has to be open to everybody.")
photos = [v for v in volumes(shop) if v[1].rstrip("/") == "/app/photos"]
if not photos or posixpath.normpath(photos[0][0]) != "photos": stop("The shop needs its photos: the folder ./photos, in /app/photos.")
if not db.get("image"): stop("The service db has lost its image.")
if not any(a == "orders" and b.startswith("/var/lib/postgresql") for a, b, _, _ in volumes(db)): stop("The database has lost its volume «orders». With the next start, there would be no orders.")
if "orders" not in (doc.get("volumes") or {}): stop("The volume «orders» has to be also at the end of the file, under volumes.")
nets = lambda s: set(s.get("networks") or ["default"])
if shop.get("network_mode") not in (None, "bridge") or db.get("network_mode") not in (None, "bridge"): stop("With that network_mode, there is no wall between the network of the container and another one. The two services only need the network that Compose makes for them.")
if not nets(shop) & nets(db): stop("The shop and the database are in different networks, and the shop needs it.")

# ---- what was given ----
if shop.get("privileged"): stop("The shop works, but it is still privileged: that takes down almost all the walls at the same time.")
for a, b, _, kind in volumes(shop):
    if "docker.sock" in a or "docker.sock" in b: stop("The shop still has the socket of Docker. Whoever can talk to it can start any container with anything inside: also with «read only».")
    if kind == "bind" and posixpath.normpath(a) != "photos": stop(f"The shop still has {a} of the computer inside. It only needs its photos.")
for k in ("pid", "ipc", "uts", "userns_mode"):
    if shop.get(k) == "host": stop(f"With «{k}: host», the shop sees that part of the computer, and not its own.")
if shop.get("devices"): stop("The shop does not need any device of the computer.")
if str(shop.get("user", "")).split(":")[0] in ("root", "0"): stop("In the Dockerfile the program is not root, and here the line «user» makes it root again.")
if not photos[0][2]: stop("What was given and nobody needed is out. But the shop only reads the photos, and it can still change them.")
for ip, o, t in ports(db):
    if not local(ip): stop(f"The shop is right, but the port {t} of the database is open to everybody. The shop finds the database by its name, without any port here.")

# ---- and the walls that were missing ----
if "ALL" not in [str(c).upper() for c in listed(shop.get("cap_drop"))]: stop("Nothing is given that is not needed. Now the walls: the shop still has the 14 powers that Docker gives to everybody, and it needs none.")
if shop.get("cap_add"): stop(f"The shop does not need any power back, and cap_add gives it {', '.join(map(str, listed(shop['cap_add'])))}. A port above 1024 needs none.")
if not any(re.fullmatch(r"no-new-privileges([:=]true)?", str(o).replace(" ", "")) for o in listed(shop.get("security_opt"))): stop("Almost. A program inside can still win powers with a file such as sudo: security_opt is missing, with no-new-privileges:true.")
if shop.get("read_only") is not True: stop("Almost. Whoever gets in can still write programs in the container: read_only is missing.")
if not any(str(t).split(":")[0].rstrip("/") == "/tmp" for t in listed(shop.get("tmpfs"))) and not any(b.rstrip("/") == "/tmp" and k != "bind" for _, b, _, k in volumes(shop)): stop("With read_only, the shop cannot write in any place, and it needs /tmp. Give it one in memory, with tmpfs.")
limits = ((shop.get("deploy") or {}).get("resources") or {}).get("limits") or {}
def size(x):
    m = re.fullmatch(r"(\d+(?:\.\d+)?)\s*([bkmg]?)b?", str(x).lower()); return float(m.group(1)) * {"": 1, "b": 1, "k": 2**10, "m": 2**20, "g": 2**30}[m.group(2)] if m else None
memory, pids = shop.get("mem_limit", limits.get("memory")), shop.get("pids_limit", limits.get("pids"))
if memory is None: stop("The last wall: the shop can still use all the memory of the computer. README.txt says how much it needs.")
if not size(memory): stop(f"«{memory}» is not a quantity of memory. Write it as 300m.")
if size(memory) < 300 * 2**20 * 0.95: stop(f"With {memory} of memory the shop falls: it needs 300 MB. A number without a letter is bytes.")
if size(memory) > 2 * 2**30: stop(f"{memory} is a limit that stops nothing. README.txt says how much it needs.")
if pids is None: stop("The last wall: the shop can still start processes without end. README.txt says how many it needs.")
if not str(pids).lstrip("-").isdigit() or not 50 <= int(pids) <= 1000: stop(f"{pids} is not a good limit for a shop that needs 50 processes.")
print("The shop has its port, its photos and its /tmp, and nothing else of the computer. The database only talks to the shop.")
P
