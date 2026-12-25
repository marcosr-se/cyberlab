import os, random, sys
from datetime import date, datetime, timedelta
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
R = random.SystemRandom(); today = date(2027, 10, 4); night = today - timedelta(days=R.randint(9, 20))
def save(name, text): os.makedirs(os.path.dirname(name) or ".", exist_ok=True); open(name, "w").write(text if text.endswith("\n") else text + "\n")

# The pieces of WordPress itself, twice: as they came, and as they are now
core = {"wp-includes/version.php": "<?php\n$wp_version = '6.8.1';\n", "wp-login.php": "<?php\n// The page where people log in\nrequire 'wp-load.php';\n", "wp-load.php": "<?php\n// Reads the settings and starts everything\nrequire 'wp-config.php';\n", "index.php": "<?php\n// The first page\nrequire 'wp-load.php';\n"}
for n in ("functions", "user", "post", "media", "query", "cache", "http", "feed", "comment", "template"): core[f"wp-includes/{n}.php"] = f"<?php\n// {n}: a piece of WordPress. In this room it does nothing.\nfunction lab_{n}() {{ return true; }}\n"
changed = R.choice(["wp-login.php", "wp-includes/user.php", "wp-includes/functions.php", "wp-load.php"])
for f, t in core.items():
    save("clean/" + f, t); save("site/" + f, t + ("// ---- a line that is not in the original. In a real case, here there is a program of somebody else ----\n" if f == changed else ""))

# The extensions
names = R.sample(["lamp-gallery", "easy-contact", "cookie-notice-bar", "shop-window", "map-of-shops", "price-table", "photo-slider", "letter-box"], 7)
v = lambda: (R.randint(1, 5), R.randint(0, 9), R.randint(0, 9)); s = lambda x: ".".join(map(str, x)); rows = []; on = names[:5]; plugins = {}
def notice(p, mine, fixed, how, used): rows.append(f"{p},{fixed},{how},{used}")
for i, p in enumerate(names):
    mine = v(); plugins[p] = mine; up = (mine[0], mine[1] + 1, 0)
    if i == 0: first = p; notice(p, mine, s(up), "high", "yes")          # the one to repair today
    if i == 1: notice(p, mine, s(up), "critical", "no")                    # worse on paper, and nobody uses it yet
    if i == 2: notice(p, mine, s(mine), "critical", "yes")                 # already repaired: the version is the good one
    if i == 3: orphan = p; notice(p, mine, "none", "medium", "no")         # nobody looks after it any more
    if i == 5: notice(p, mine, s(up), "critical", "yes")                   # switched off, and its files are still there
    nice = p.replace("-", " ").title()
    save(f"site/wp-content/plugins/{p}/{p}.php", f"<?php\n/*\nPlugin Name: {nice}\nVersion: {s(mine)}\nAuthor: somebody on the internet\n*/\n")
    save(f"site/wp-content/plugins/{p}/readme.txt", f"=== {nice} ===\nLast change: {today - timedelta(days=R.randint(1500, 2000) if i == 3 else R.randint(10, 200))}\n")
R.shuffle(rows); save("notices.csv", "extension,repaired in,seriousness,already used by attackers\n" + "\n".join(rows)); save("switched-on.txt", "\n".join(sorted(on)))

# What people have uploaded, and something that is not a photo
for m in ("2027/07", "2027/08", "2027/09"):
    for k in range(R.randint(5, 9)): save(f"site/wp-content/uploads/{m}/lamp-{R.randint(100, 999)}.jpg", "a photo of a lamp")
stray = f"site/wp-content/uploads/2027/{R.choice(['07', '08', '09'])}/{R.choice(['thumb-cache', 'img-small', 'lamp-old', 'banner-2'])}.php"
save(stray, "<?php\n// This file belongs to the lab. In a real case, here there is a program with which somebody comes back whenever they want.\n")

people = [("ada", "administrator"), ("vera", "editor"), ("nina", "editor"), ("tom", "author"), ("mia", "author")]; admin = R.choice(["wp-support", "backup-user", "site-helper", "admin2"])
U = [(p, r, date(2024, R.randint(1, 12), R.randint(1, 28))) for p, r in people] + [(admin, "administrator", night)]; R.shuffle(U)
save("users.csv", "user,role,created\n" + "\n".join(f"{a},{b},{c}" for a, b, c in U)); save("who-writes.txt", "The people who write on the blog: Ada looks after it. Vera and Nina correct. Tom and Mia write.")

save("site/wp-config.php", "<?php\ndefine( 'DB_NAME', 'blog' );\ndefine( 'DB_USER', 'blog' );\ndefine( 'DB_PASSWORD', 'an-invented-one' );\ndefine( 'WP_DEBUG', true );\n\n// Write new lines above this one\nrequire_once ABSPATH . 'wp-settings.php';\n"); os.chmod("site/wp-config.php", 0o644)
steps = ["Look at the shop window, the contact page and the login of the test site.", "Copy the files and the database, and open that copy to see that it is good.", "Update the real site, at a quiet hour.", "Update the test site, which is a twin of the real one.", "Look at the real site, and at its error log, for ten minutes."]
want = [1, 3, 0, 2, 4]; L = list("ABCDE")
while True:
    R.shuffle(L)
    if [L[i] for i in want] != sorted(L): break
save("steps.txt", "\n".join(f"{l}. {t}" for l, t in sorted(zip(L, steps))))
print(f"first={first}\nchanged={changed}\nstray={os.path.basename(stray)}\nadmin={admin}\norder={''.join(L[i] for i in want)}")
