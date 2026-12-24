# As the student. There is no Docker here, so this reads the Dockerfile and follows it line by line, with a small imitation of its files.
cd /home/student/shop 2>/dev/null || { echo "I cannot find the folder ~/shop."; exit 1; }
[ -f Dockerfile ] || { echo "I cannot find ~/shop/Dockerfile."; exit 1; }
python3 - <<'P'
import copy, fnmatch, json, os, posixpath, re, shlex, sys
def stop(text): print(text); sys.exit(1)
short = lambda s: " ".join(s.split())[:70]

# ---- the images of the company ----
IMAGES, last = {}, None
for line in open("images.txt"):
    if re.match(r"\S+:\S+$", line): last = line.strip()
    elif "sha256:" in line: IMAGES[last] = line.split()[0]
def what(tag): return ("25" if "25" in tag or "latest" in tag else "21" if "21" in tag else None, "jdk" in tag or "latest" in tag)

# ---- the file, as a list of instructions ----
KNOWN = "FROM RUN CMD LABEL EXPOSE ENV ADD COPY ENTRYPOINT VOLUME USER WORKDIR ARG STOPSIGNAL HEALTHCHECK SHELL MAINTAINER ONBUILD".split()
lines, steps, i = open("Dockerfile").read().replace("\r", "").split("\n"), [], 0
while i < len(lines):
    text = lines[i].strip(); i += 1
    if not text or text.startswith("#"): continue
    while text.endswith("\\") and i < len(lines):
        more = lines[i].strip(); i += 1
        if not more.startswith("#"): text = text[:-1].rstrip() + " " + more
    here = re.search(r"<<-?\s*[\"']?(\w+)[\"']?", text)
    if here:
        body = []
        while i < len(lines) and lines[i].strip() != here.group(1): body.append(lines[i].strip()); i += 1
        i += 1; text = text.replace(here.group(0), "").strip() + " " + "\n".join(body)
    word, rest = (text.split(None, 1) + [""])[:2]
    if word.upper() not in KNOWN: stop(f"Docker does not know the instruction «{word}», in the line: {short(text)}")
    if not rest.strip(): stop(f"The instruction {word} has nothing after it.")
    steps.append((word.upper(), rest.strip(), short(text)))
if not any(s[0] == "FROM" for s in steps): stop("There is no FROM: the image has nothing to start from.")

def flags(rest):
    found = []
    while rest.startswith("--"):
        f, _, rest = rest.partition(" "); found.append(f); rest = rest.lstrip()
    return found, rest
def words(text):
    if text.startswith("["):
        try: return [str(w) for w in json.loads(text)]
        except ValueError: stop(f"This list needs double quotes and commas: {short(text)}")
    try: return shlex.split(text)
    except ValueError: stop(f"A quote is not closed: {short(text)}")

# ---- the folder of the build, as the computer that makes the image has it ----
ignored = [l.strip().strip("/") for l in open(".dockerignore") if l.strip() and not l.startswith("#")] if os.path.exists(".dockerignore") else []
def out(p): return any(fnmatch.fnmatch(p, g) or fnmatch.fnmatch(p.split("/")[0], g) or p.startswith(g + "/") for g in ignored if not g.startswith("!"))
CONTEXT = {}
for folder, _, names in os.walk("."):
    for n in names: CONTEXT[posixpath.normpath(posixpath.join(folder, n))] = "script" if n == "get-prices.sh" else "source" if n == "App.java" else "file"
CONTEXT["supplier.key"] = "key"
CONTEXT = {p: k for p, k in CONTEXT.items() if not out(p)}

class Stage:
    def __init__(s, name): s.name, s.java, s.compiler, s.fs, s.user, s.cwd, s.users, s.packages, s.cmd, s.entry, s.leak, s.env, s.where = name, None, False, {"/": ("0", "dir"), "/tmp": ("*", "dir")}, "0", "/", {"root": "0", "nobody": "65534", "www-data": "33"}, {}, None, None, None, {}, None
    def path(s, p, cwd=None): return posixpath.normpath(posixpath.join(cwd or s.cwd, p))
    def folder(s, p, owner):
        if p not in s.fs: s.folder(posixpath.dirname(p), owner); s.fs[p] = (owner, "dir")
    def may(s, p):
        """Can the user of this moment write p?"""
        while p not in s.fs: p = posixpath.dirname(p)
        if s.fs[p][1] != "dir": p = posixpath.dirname(p) if s.fs[p][0] != s.user else p
        return s.user == "0" or s.fs.get(p, ("0",))[0] in (s.user, "*")
    def put(s, p, kind, line, owner=None):
        if owner is None and not s.may(p): stop(f"The user {s.user_name()} cannot write {p}: that folder belongs to root. Do the work first, and change to the user after it. The line: {line}")
        s.folder(posixpath.dirname(p), owner or s.user); s.fs[p] = (owner or s.user, kind)
    def user_name(s): return next((n for n, u in s.users.items() if u == s.user), s.user)
    def id(s, name, line):
        name = name.split(":")[0]
        if name.isdigit(): return str(int(name))
        if name not in s.users: stop(f"unable to find user {name}: there is no user with that name in the image. Create it before, with RUN useradd. The line: {line}")
        return s.users[name]
    def under(s, p): return {q: v for q, v in s.fs.items() if q == p or q.startswith(p.rstrip("/") + "/")}

VALUE = {"-u", "--uid", "-g", "--gid", "-G", "--groups", "-d", "--home", "--home-dir", "-s", "--shell", "-c", "--comment", "--gecos", "--ingroup", "-b", "--base-dir", "-k", "-e", "-h"}
def command(st, text, cwd, line, secrets):
    """Follows one command of a RUN. The ones that it does not know change nothing."""
    target = re.search(r"(?<![0-9&])>>?\s*([^\s|;&]+)|\btee\s+(?:-a\s+)?([^\s|;&]+)", text)
    if target: text = text[:target.start()].rstrip().rstrip("|").rstrip(); target = st.path((target.group(1) or target.group(2)).strip("\"'"), cwd)
    if target and target.startswith("/dev/"): target = None
    try: w = shlex.split(text)
    except ValueError: stop(f"A quote is not closed in: {line}")
    while w and (re.match(r"\w+=", w[0]) or w[0] in ("sudo", "exec", "sh", "bash", "/bin/sh", "/bin/bash", "time") and len(w) > 1 and not w[1].startswith("-")): w = w[1:]
    if not w: return cwd
    name, args = posixpath.basename(w[0]), w[1:]
    plain, skip = [], False
    for a in args:
        if skip: skip = False
        elif a in VALUE and name in ("useradd", "adduser"): skip = True
        elif not a.startswith("-"): plain.append(a)
    kind = lambda p: secrets.get(p) or st.fs.get(p, (None, None))[1]
    def expand(a): p = st.path(a, cwd); return [q for q in st.fs if fnmatch.fnmatch(q, p)] if "*" in a else [p]
    root = lambda: st.user == "0" or stop(f"Only root can do «{name}», and this line comes after USER {st.user_name()}: {line}")
    if name == "cd": return st.path(plain[0] if plain else "/root", cwd)
    if name == "mkdir":
        for a in plain:
            p = st.path(a, cwd)
            if not st.may(p): stop(f"The user {st.user_name()} cannot make the folder {p}. The line: {line}")
            st.folder(p, st.user)
    elif name == "get-prices.sh":
        script = st.path(w[0], cwd)
        if st.fs.get(script, ("", ""))[1] != "script": stop(f"get-prices.sh is not in {posixpath.dirname(script)} at this moment. Copy it before. The line: {line}")
        if not plain: stop("get-prices.sh needs the name of the file with the key, after its own name.")
        key = st.path(plain[0], cwd)
        if kind(key) != "key": stop(f"get-prices.sh looks for the key in {key}, and at that moment it is not there. A secret arrives in /run/secrets/, with its id as the name.")
        if not target: stop("get-prices.sh prints the prices, and nobody keeps them. They go to prices.csv, with >")
        st.put(target, "prices", line); return cwd
    elif name == "javac":
        if not st.compiler: stop(f"There is no compiler in the image of this stage, and this line needs it: {line}")
        found = [p for a in plain for p in expand(a) if kind(p) == "source"]
        if not found: stop(f"javac does not find App.java. Is src copied before this line? The line: {line}")
        to = st.path(args[args.index("-d") + 1], cwd) if "-d" in args[:-1] else posixpath.dirname(found[0])
        st.put(to + "/App.class", "class" + st.java, line)
    elif name == "rm":
        for a in plain:
            for p in expand(a):
                if p in st.fs and not st.may(posixpath.dirname(p)): stop(f"The user {st.user_name()} cannot delete {p}. The line: {line}")
                for q in st.under(p): del st.fs[q]
    elif name in ("cp", "mv", "install") and len(plain) > 1:
        to = st.path(plain[-1], cwd)
        for a in plain[:-1]:
            for p in expand(a):
                for q, (o, k) in ({p: ("0", "key")} if p in secrets else st.under(p)).items():
                    base = posixpath.join(to, posixpath.basename(p)) if st.fs.get(to, ("", ""))[1] == "dir" else to
                    new = base + q[len(p):]
                    if k == "dir": st.folder(new, st.user)
                    else: st.put(new, k, line)
                    if name == "mv" and q in st.fs: del st.fs[q]
    elif name == "chown":
        root()
        for a in plain[1:]:
            for p in expand(a):
                for q in (st.under(p) if any(x.startswith("-") and "R" in x or x == "--recursive" for x in args) else {p: 0} if p in st.fs else {}): st.fs[q] = (st.id(plain[0], line), st.fs[q][1])
    elif name in ("useradd", "adduser"):
        root()
        if plain and name == "adduser" and len(plain) > 1 and plain[0] in st.users: return cwd
        uid = next((re.split(r"[= ]", x, maxsplit=1)[1] for x in args if x.startswith("--uid=")), None) or next((args[n + 1] for n, x in enumerate(args[:-1]) if x in ("-u", "--uid")), str(1000 + len(st.users)))
        if plain: st.users[plain[0]] = uid; st.folder("/home", "0"); st.fs["/home/" + plain[0]] = (uid, "dir")
    elif name in ("apt-get", "apt") and plain:
        root()
        for p in plain[1:]:
            if plain[0] == "install":
                st.packages[p] = line
                java = re.match(r"openjdk-(\d+)-(jre|jdk)", p)
                if java: st.java, st.compiler, st.where = java.group(1), java.group(2) == "jdk", p
            elif plain[0] in ("remove", "purge") and p in st.packages:
                if st.packages[p] == line: del st.packages[p]
    if target: st.put(target, "key" if any(kind(st.path(a, cwd)) == "key" for a in plain) else "other", line)
    return cwd

def variables(text, values): return re.sub(r"\$\{(\w+)(?::?-([^}]*))?\}|\$(\w+)", lambda m: values.get(m.group(1) or m.group(3), m.group(2) if m.group(2) is not None else m.group(0)), text)
stages, st, outside = [], None, {}
SECRET = re.compile(r"key|secret|token|passw", re.I)
def base(ref, line):
    """An image of the store. It has to be one that does not move."""
    m = re.fullmatch(r"(?:registry\.lantern\.example/)([\w./-]+?)(?::([\w.-]+))?(?:@(sha256:\w+))?", ref)
    if not m: stop(f"{ref} is not an image of the store of Lantern. Its names start with registry.lantern.example/, and images.txt has them. The line: {line}")
    name, tag, digest = m.groups()
    if not digest: stop(f"Tomorrow this line can bring another image: the name «{tag or 'latest'}» can move. Add the digest that images.txt has for it, after an @. The line: {line}")
    mine = [t for t, d in IMAGES.items() if d == digest and t.split(":")[0] == name]
    if not mine: stop(f"images.txt has no {name} with that digest. Copy it complete, from sha256: to the last letter. The line: {line}")
    if tag and f"{name}:{tag}" not in mine: stop(f"The name says {name}:{tag}, but the digest is the one of {mine[-1]}. Docker obeys the digest. The line: {line}")
    return mine[-1]
for word, rest, line in steps:
    if word == "FROM":
        _, rest = flags(rest); w = variables(rest, outside).split()
        name = w[2] if len(w) == 3 and w[1].upper() == "AS" else None
        if len(w) not in (1, 3): stop(f"I do not understand this line: {line}")
        before = next((s for s in stages if s.name and s.name.lower() == w[0].lower()), None)
        if before: st = copy.deepcopy(before); st.name = name
        else:
            st = Stage(name); st.image = base(w[0], line); (st.java, st.compiler) = what(st.image)
            if st.java and st.java != "21": stop(f"{st.image} has Java {st.java}, and README.txt says that the shop is written for Java 21. The line: {line}")
        stages.append(st); continue
    if word == "ARG" and st is None:
        k, _, v = rest.partition("="); outside[k.strip()] = v.strip().strip("\"'"); continue
    if st is None: stop(f"The first instruction has to be FROM, and it is: {line}")
    if word in ("ARG", "ENV"):
        pairs = re.findall(r"(\w+)=(\"[^\"]*\"|'[^']*'|\S*)", rest) or [(rest.split()[0], " ".join(rest.split()[1:]))]
        for k, v in pairs:
            if SECRET.search(k): stop(f"What arrives with {word} stays written in the image, and anybody can read it there. The line: {line}")
            st.env[k] = v.strip("\"'") or outside.get(k, "")
        continue
    rest = variables(rest, st.env) if word != "RUN" else rest
    if word == "WORKDIR": st.cwd = st.path(rest.strip("\"'")); st.folder(st.cwd, st.user)
    elif word == "USER": st.user = st.id(rest.split()[0], line)
    elif word == "CMD": st.cmd = rest
    elif word == "ENTRYPOINT": st.entry = rest
    elif word in ("COPY", "ADD"):
        f, rest = flags(rest); w = words(rest)
        if len(w) < 2: stop(f"{word} needs what to copy, and where. The line: {line}")
        opt = dict(x[2:].partition("=")[::2] for x in f)
        owner = st.id(opt["chown"], line) if opt.get("chown") else "0"
        to = st.path(w[-1]); many = len(w) > 2 or w[-1].endswith("/") or w[-1] in (".", "./") or st.fs.get(to, ("", ""))[1] == "dir"
        if "from" in opt:
            source = next((s for n, s in enumerate(stages[:-1]) if opt["from"] in (s.name, str(n))), None)
            if source is None: stop(f"There is no stage with the name {opt['from']} before this line: {line}")
        for a in w[:-1]:
            if "from" in opt:
                p = posixpath.normpath(posixpath.join("/", a)); files = {q: k for q, (_, k) in source.fs.items() for r in ([q] if fnmatch.fnmatch(q, p) else [p]) if q == r or q.startswith(r.rstrip("/") + "/")}
                if "*" in p: found = [(q, posixpath.basename(q), k) for q, k in files.items()]; whole = False
                else: whole = files.get(p) == "dir"; found = [(q, q[len(p):].strip("/") if whole else posixpath.basename(q), k) for q, k in files.items() if q != p or not whole]
            else:
                p = posixpath.normpath(a.lstrip("/")); whole = any(q.startswith(p + "/") for q in CONTEXT) or p == "."
                found = [(q, q if p == "." else q[len(p) + 1:] if whole else posixpath.basename(q), k) for q, k in CONTEXT.items() if p == "." or q == p or q.startswith(p + "/") or ("*" in p and fnmatch.fnmatch(q, p))]
            if not found and not ("from" in opt and whole): stop(f"There is no {a} to copy" + (" in that stage." if "from" in opt else ". supplier.key is ignored, or the name is wrong." if a == "supplier.key" else ".") + f" The line: {line}")
            if whole or many: st.folder(to, owner)
            for _, rel, k in found:
                if k == "dir": st.folder(posixpath.join(to, rel), owner)
                else: st.put(posixpath.join(to, rel) if whole or many else to, k, line, owner)
    elif word == "RUN":
        f, rest = flags(rest); secrets = {}
        for x in f:
            opt = dict(p.partition("=")[::2] for p in x.partition("=")[2].split(","))
            if x.startswith("--mount") and opt.get("type") == "secret":
                name = opt.get("id") or posixpath.basename(opt.get("target", opt.get("dst", "")))
                if name != "supplier": stop(f"build.sh gives the secret with the id «supplier», and this line asks for «{name}»: {line}")
                if opt.get("env"): stop("get-prices.sh wants a file with the key. Take env= away, and the secret arrives as a file in /run/secrets/.")
                if st.user != "0" and not opt.get("uid") and not opt.get("mode"): stop(f"The file of a secret belongs to root, and here the user is {st.user_name()}, who cannot read it. Put this line before USER: {line}")
                secrets[posixpath.normpath(posixpath.join("/run/secrets", opt.get("target") or opt.get("dst") or opt.get("destination") or name))] = "key"
            elif x.startswith("--mount") and opt.get("type", "bind") == "bind" and "from" not in opt:
                src, to = posixpath.normpath(opt.get("source") or opt.get("src") or "."), st.path(opt.get("target") or opt.get("dst") or opt.get("destination") or "/")
                for q, k in CONTEXT.items():
                    if q == src or src == "." or q.startswith(src + "/"): secrets[to if q == src else posixpath.join(to, q if src == "." else q[len(src) + 1:])] = k
        text = " ".join(shlex.quote(w) for w in words(rest)) if rest.startswith("[") else rest
        cwd = st.cwd
        for part in re.split(r"&&|\|\||;|\n", text): cwd = command(st, part.strip(), cwd, line, secrets)
    if st.leak is None and any(k == "key" for _, k in st.fs.values()): st.leak = line

# ---- the last stage is the image. First: does the shop work? ----
if not st.java: stop("There is no Java in the last stage, and the shop cannot start.")
if st.fs.get("/app/prices.csv", ("", ""))[1] != "prices": stop("The shop reads /app/prices.csv, and in the last stage that file is not there" + (": it is in another stage. Bring it with COPY --from." if any(k == "prices" for s in stages[:-1] for _, k in s.fs.values()) else "."))
start = [w for x in (st.entry, st.cmd) if x for w in words(x)]
if start and start[0] in ("sh", "/bin/sh", "bash", "/bin/bash") and "-c" in start: start = shlex.split(start[-1])
if not start: stop("There is no CMD: the container does not know what to start.")
if posixpath.basename(start[0]) != "java" or start[-1] != "App": stop(f"The container starts «{' '.join(start)}», and it has to start the class App with java.")
places = next((start[n + 1] for n, w in enumerate(start[:-1]) if w in ("-cp", "-classpath", "--class-path")), ".").split(":")
if not any(st.fs.get(st.path(p) + "/App.class", ("", ""))[1].startswith("class") for p in places): stop(f"java looks for App.class in {st.path(places[0])}, and it is not there. Check the folder, and in which stage you compile.")
# and now, the flaws
if st.leak: stop(f"The shop works, but the key is still inside the image. This line makes a layer with it, and no later line can take it out: {st.leak}")
extra = [p for p in st.packages if p != st.where and p.split("=")[0] not in ("ca-certificates", "tzdata", "curl")]
if extra: stop(f"The shop works without {' and '.join(extra)}. " + "Whoever gets in will be glad to find that. " + f"Take the line away: deleting in another line leaves the files in their layer. The line: {st.packages[extra[0]]}")
if st.user == "0": stop("Everything is right, but the program still runs as root. Create a user, and change to it before CMD.")
print("The base cannot move, the key is in no layer, nothing is left over, and the program is not root." + (" You have left the compiler outside too." if not st.compiler else " One more idea: with a second stage, the compiler would not be in the image either."))
P
