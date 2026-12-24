"""Invents the program of the shop, its libraries and the folder where they are published, and prints the answers.
The libraries are tiny and harmless. The names of popular.txt are real libraries; everything else is invented.

  gen.py classes FOLDER     only compiles the libraries (when the image is built)
  gen.py FOLDER             the whole case"""
import glob, hashlib, json, os, random, shutil, subprocess, sys, tempfile, zipfile
R = random.SystemRandom()

# ---- the code of the libraries: first as it is now, then after a big change ----
def helper(package, name, extra=""): return f"package {package};\npublic class {name} {{ {extra} public static void ready() {{ }} }}\n"
def sender(package, name, method, word, version2, extra):
    args, title = ("String title, String text", "title + \": \" + ") if version2 else ("String text", "")
    return f'''package {package};
public class {name} {{ {extra}
    public static void {method}({args}) {{ {package}.inside.Helper.ready(); System.out.println("{word}: " + {title}text); }}
}}
'''
STRANGE = 'static { System.out.println("Hello from a jar that nobody has looked at."); }'
def sources(version2=False, changed=False):
    s = {f"example/{p}/{n}.java": sender("example." + p, n, m, w, version2, STRANGE if changed else "") for p, n, m, w in (("web", "Page", "show", "Page"), ("pdf", "Pdf", "write", "PDF"), ("mail", "Mail", "send", "Mail"))}
    s.update({f"example/{p}/inside/Helper.java": helper(f"example.{p}.inside", "Helper", STRANGE if changed else "") for p in ("web", "pdf", "mail")})
    s["example/json/Json.java"] = '''package example.json;
import java.util.*;
/** Reads one flat object: {"thing": "Rain gauge", "euros": 45} */
public class Json {
    public static Map<String, String> %s(String text) {
        Map<String, String> all = new LinkedHashMap<>();
        var found = java.util.regex.Pattern.compile("\\"([^\\"]*)\\"\\\\s*:\\\\s*(?:\\"([^\\"]*)\\"|([\\\\d.]+))").matcher(text);
        while (found.find()) all.put(found.group(1), found.group(2) != null ? found.group(2) : found.group(3));
        return all;
    }
}
''' % ("read" if version2 else "readAny")
    s["example/dates/Dates.java"] = '''package example.dates;
public class Dates {
    public static String day(String iso) { var d = java.time.LocalDate.parse(iso); return d.getDayOfMonth() + " " + d.getMonth().getDisplayName(java.time.format.TextStyle.FULL, java.util.Locale.ENGLISH); }
}
'''
    s["example/text/Text.java"] = 'package example.text;\npublic class Text { public static String join(java.util.List<String> all) { return String.join("; ", all); } }\n'
    return s
def compile_all(out):
    for kind, s in (("now", sources()), ("next", sources(version2=True)), ("changed", sources(changed=True))):
        src = tempfile.mkdtemp()
        for path, text in s.items():
            os.makedirs(os.path.dirname(f"{src}/{path}"), exist_ok=True)
            with open(f"{src}/{path}", "w") as f: f.write(text)
        env = {k: v for k, v in os.environ.items() if k != "JAVA_TOOL_OPTIONS"}
        os.makedirs(f"{out}/{kind}")
        subprocess.run(["javac", "--release", "17", "-d", f"{out}/{kind}", *glob.glob(src + "/**/*.java", recursive=True)], check=True, env=env)
        shutil.rmtree(src)
if sys.argv[1] == "classes": compile_all(sys.argv[2]); sys.exit()

out = os.path.abspath(sys.argv[1]); os.makedirs(out); CENTRAL = os.path.dirname(out) + "/.central"; os.makedirs(CENTRAL)
CLASSES = "/lab/classes"
if not os.path.isdir(CLASSES): CLASSES = tempfile.mkdtemp(); compile_all(CLASSES)

# ---- the libraries and their versions ----
word = {"web": R.choice(["harbor", "breeze", "anchor"]), "pdf": R.choice(["paperfold", "inkstone", "folio"]), "mail": R.choice(["postbird", "pigeon", "envelope"])}
lib = {k: f"{w}-{k}" for k, w in word.items()}
aid = {"web": word["web"] + "-http", "pdf": word["pdf"] + "-fonts", "mail": word["mail"] + "-address"}
json_, log, dates, text = R.choice(["quill", "pebble", "acorn"]) + "-json", R.choice(["slate", "cedar", "chalk"]) + "-log", R.choice(["tide", "moon"]) + "-dates", R.choice(["cord", "thread"]) + "-text"
parent, big, third = R.sample(["web", "pdf", "mail"], 3)      # brings the bad JSON; needs a big update; has nothing wrong
ver = {k: [R.randint(2, 5), R.randint(1, 8), 0] for k in lib}
v = lambda n: ".".join(map(str, n))
patch, major = (lambda n: [n[0], n[1], n[2] + 1]), (lambda n: [n[0] + 1, 0, 0])
json_now = [2, R.randint(2, 6), R.randint(1, 4)]; json_good, json_next = patch(json_now), major(json_now)
log_v, walnut = [1, R.randint(3, 8), R.randint(0, 3)], [1, 9, R.randint(7, 9)]
small = [("mime-list", [1, 4, 0]), ("colour-names", [0, 9, 2]), ("byte-pool", [3, 0, 1]), ("tiny-cache", [1, 1, 5])]
extra = {k: [] for k in lib}
for s in R.sample(small, R.randint(2, 4)): extra[R.choice(list(lib))].append(s)

central, jars = {}, {}
def publish(name, group, version, date, brings=(), news=(), package=None, kind="now"):
    version = v(version); central.setdefault(name, dict(group=group, versions={}))["versions"][version] = dict(date=date, brings=[[n, v(x)] for n, x in brings], news=list(news))
    jars[f"{name}-{version}.jar"] = (name, version, package, kind)
def jar(path, name, version, package, kind):
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as z:
        put = lambda n, data: z.writestr(zipfile.ZipInfo(n, (2026, 1, 1, 0, 0, 0)), data)
        put("META-INF/MANIFEST.MF", f"Manifest-Version: 1.0\nImplementation-Title: {name}\nImplementation-Version: {version}\n")
        for f in sorted(glob.glob(f"{CLASSES}/{kind}/{package}/*.class")) if package else []: put(os.path.relpath(f, f"{CLASSES}/{kind}"), open(f, "rb").read())
        if not package: put("README.txt", f"{name} {version}. An invented library of the lab, with nothing inside.\n")

ids = [f"LAB-2026-{n:04d}" for n in R.sample(range(100, 5000), 5)]
call = {"web": ("Page.show", "Page.fromAddress"), "pdf": ("Pdf.write", "Pdf.fromAddress"), "mail": ("Mail.send", "Mail.readInbox")}
for k, name in lib.items():
    group, now, inside = f"example.{k}", ver[k], f"example/{k}/inside"
    below = [(json_, json_now)] if k == parent else []
    more = extra[k] + ([(log, log_v)] if k == "web" else []) + ([("walnut-zip", walnut)] if k == "pdf" else [])
    publish(aid[k], group, now, "3 February 2026", below, package=inside)
    publish(name, group, now, "3 February 2026", [(aid[k], now)] + more, package=f"example/{k}")
    if k == parent:
        publish(aid[k], group, patch(now), "11 December 2026", [(json_, json_good)], package=inside)
        publish(name, group, patch(now), "11 December 2026", [(aid[k], patch(now))] + more, [f"Only one change: it brings {json_} {v(json_good)}, which repairs {ids[0]}."], package=f"example/{k}")
    if k != third:
        method = call[k][0]
        news = [f"{method} needs a title now: {method}(\"title\", \"text\")"] + ([f"Repairs {ids[1]}."] if k == big else [f"It brings {json_} {v(json_next)}, where Json.readAny does not exist any more. Now it is Json.read."])
        publish(aid[k], group, major(now), "2 October 2026", [(json_, json_next)] if k == parent else [], package=inside, kind="next")
        publish(name, group, major(now), "2 October 2026", [(aid[k], major(now))] + more, news, package=f"example/{k}", kind="next")
publish(json_, "example.json", json_now, "9 January 2026", package="example/json")
publish(json_, "example.json", json_good, "10 December 2026", news=[f"Repairs {ids[0]}."], package="example/json")
publish(json_, "example.json", json_next, "1 October 2026", news=["Json.readAny does not exist any more. Now it is Json.read."], package="example/json", kind="next")
publish(log, "example.log", log_v, "20 May 2025"); publish("walnut-zip", "example.zip", walnut, "8 June 2026")
for n, x in small: publish(n, "example.small", x, "14 April 2024")
dv = [1, R.randint(2, 6), 0]; dates_good = [1, dv[1] + 1, 0]
publish(dates, "example.dates", dv, "6 March 2025", package="example/dates")
publish(dates, "example.dates", dates_good, "17 November 2026", news=[f"Dates.moon, a new method. Nothing else has changed. Repairs {ids[2]}."], package="example/dates")
for x, d in (([1, 0, 0], "2 May 2024"), ([1, 1, 0], "30 September 2026"), ([1, 2, 0], "23 December 2026")): publish(text, "example.text", x, d, package="example/text")

# A famous name, and another one that is almost the same
real, group, fake, fake_group = R.choice([("commons-lang3", "org.apache.commons", "comons-lang3", "org.apache.comons"), ("logback-classic", "ch.qos.logback", "logback-clasic", "ch.qos.logbak"),
    ("commons-codec", "commons-codec", "commons-codecs", "commons-codecs"), ("mockito-core", "org.mockito", "mokito-core", "org.mokito"), ("httpclient5", "org.apache.httpcomponents.client5", "httpclients5", "org.apache.httpcomponent.client5")])
publish(fake, fake_group, [3, R.randint(1, 9), 0], "28 November 2026")
famous = R.choice([("commons-csv", "org.apache.commons"), ("gson", "com.google.code.gson"), ("junit-jupiter", "org.junit.jupiter")])
publish(famous[0], famous[1], [9, 0, 0], "1 July 2026")
popular = """ch.qos.logback:logback-classic com.fasterxml.jackson.core:jackson-databind com.google.code.gson:gson com.google.guava:guava com.h2database:h2
com.squareup.okhttp3:okhttp com.zaxxer:HikariCP commons-codec:commons-codec commons-io:commons-io io.netty:netty-all jakarta.servlet:jakarta.servlet-api joda-time:joda-time
org.apache.commons:commons-collections4 org.apache.commons:commons-csv org.apache.commons:commons-lang3 org.apache.commons:commons-text org.apache.httpcomponents.client5:httpclient5
org.apache.logging.log4j:log4j-core org.assertj:assertj-core org.hibernate.orm:hibernate-core org.jsoup:jsoup org.junit.jupiter:junit-jupiter org.mockito:mockito-core org.mybatis:mybatis
org.postgresql:postgresql org.projectlombok:lombok org.slf4j:slf4j-api org.springframework:spring-core org.springframework:spring-web org.yaml:snakeyaml""".split()

flaws = [dict(id=ids[0], library=json_, repaired_in=v(json_good), cvss="8.1", epss="0.610", exploited=True, text="Json.readAny builds whatever the text asks for. Who writes the text can run programs on the machine."),
         dict(id=ids[1], library=lib[big], repaired_in=v(major(ver[big])), cvss="9.8", epss="0.004", exploited=False, text=f"{call[big][1]} opens any address that it receives, also the ones of the machines inside."),
         dict(id=ids[2], library=dates, repaired_in=v(dates_good), cvss="5.3", epss="0.011", exploited=False, text="Dates.guess can take several minutes with a very long text.")]
# Old ones, already repaired in our versions. walnut-zip is not here: that news has just arrived, and the list does not have it yet.
noise = [dict(id=i, library=n, repaired_in=x, cvss="7.5", epss="0.030", exploited=False, text=t) for i, n, x, t in (
    (ids[3], log, "1.2.0", "A line of the log can be hidden."), (ids[4], "stone-cache", "2.0.0", "It can mix the pages of two visitors."))]

for file, what in jars.items(): jar(f"{CENTRAL}/{file}", *what)
with open(CENTRAL + "/index.json", "w") as f: json.dump(central, f)
with open(CENTRAL + "/advisories.json", "w") as f: json.dump(flaws + noise, f, indent=1)
with open(CENTRAL + "/published.sha256", "w") as f:
    for file in sorted(jars): f.write(f"{hashlib.sha256(open(CENTRAL + '/' + file, 'rb').read()).hexdigest()}  {file}\n")

# ---- the program ----
os.chdir(out)
for d in ("src", "data", "sbom"): os.makedirs(d)
top = [(f"example.{k}", lib[k], v(ver[k])) for k in lib] + [("example.dates", dates, v(dv)), ("example.text", text, "[1.0,)"), (famous[1], famous[0], "9.0.0"), (fake_group, fake, next(iter(central[fake]["versions"])))]
R.shuffle(top)
with open("pom.xml", "w") as f:
    f.write('<project xmlns="http://maven.apache.org/POM/4.0.0">\n  <modelVersion>4.0.0</modelVersion>\n  <groupId>example.lantern</groupId>\n  <artifactId>shop</artifactId>\n  <version>1.0</version>\n\n  <dependencies>\n')
    for g, a, x in top: f.write(f"    <dependency>\n      <groupId>{g}</groupId>\n      <artifactId>{a}</artifactId>\n      <version>{x}</version>\n    </dependency>\n")
    f.write("  </dependencies>\n</project>\n")
with open("src/Shop.java", "w") as f: f.write('''import example.dates.Dates;
import example.json.Json;
import example.mail.Mail;
import example.pdf.Pdf;
import example.text.Text;
import example.web.Page;
import java.nio.file.*;
import java.util.*;

/** Every evening it reads the orders of the website and tells the team. */
public class Shop {

    public static void main(String[] args) throws Exception {
        int total = 0;
        List<String> rows = new ArrayList<>();
        for (String order : Files.readAllLines(Path.of("data/orders.txt"))) {     // the visitors write these lines
            Map<String, String> field = Json.readAny(order);
            total += Integer.parseInt(field.get("euros"));
            rows.add(field.get("thing"));
        }
        System.out.println("Orders of " + Dates.day("2026-12-24"));
        Page.show(Text.join(rows));
        Pdf.write(total + " euros in total");
        Mail.send("the report is ready");
    }
}
''')
with open("data/orders.txt", "w") as f:
    for thing in R.sample(["Rain gauge", "Wind vane", "Barometer", "Thermometer", "Solar panel", "Battery pack"], 4): f.write(json.dumps(dict(thing=thing, euros=R.randint(20, 300))) + "\n")
with open("popular.txt", "w") as f: f.write("\n".join(popular) + "\n")
shutil.copyfile(CENTRAL + "/published.sha256", "published.sha256")
env = dict(os.environ, HOME=os.path.dirname(out))
tool = shutil.which("mini-mvn")
subprocess.run([sys.executable, tool, "build"], check=True, env=env, stdout=subprocess.DEVNULL)

# Somebody has put another file in the place of one jar
name, package = R.choice([(lib[third], f"example/{third}"), (aid[third], f"example/{third}/inside")])
changed = f"{name}-{v(ver[third])}.jar"
jar("libs/" + changed, name, v(ver[third]), package, "changed")

# ---- the SBOM of the other programs of the company ----
others = ["warehouse", "newsletter", "payroll"]; R.shuffle(others)
pool = [("stone-cache", "2.1.0"), ("mime-list", "1.4.0"), ("byte-pool", "3.0.1"), (log, v(log_v)), ("fern-sql", "7.2.4"), ("brick-forms", "4.0.0"), ("lamp-charts", "2.8.1"), ("river-queue", "5.5.0"), ("salt-hash", "1.0.7"), ("maple-xml", "3.3.0")]
zips = [("walnut-zip", f"1.9.{R.randint(2, 4)}"), ("walnut-zip", f"1.1{R.randint(0, 2)}.{R.randint(0, 3)}"), ("walnut-zip-tools", "1.8.0")]
for program, zip_ in zip(others, zips):
    parts = R.sample(pool, R.randint(6, 9)) + [zip_]; R.shuffle(parts)
    ref = lambda n, x: f"pkg:maven/example.{n.split('-')[-1]}/{n}@{x}"
    with open(f"sbom/{program}.json", "w") as f:
        json.dump(dict(bomFormat="CycloneDX", specVersion="1.6", version=1, metadata=dict(component=dict(type="application", group="example.lantern", name=program, version="1.0")),
            components=[dict(type="library", group=f"example.{n.split('-')[-1]}", name=n, version=x, purl=ref(n, x)) for n, x in parts]), f)

everything = json.load(open("sbom/shop.json"))["components"]
print(f"count={len(everything) - len(top)}"); print(f"parent={lib[parent]}"); print(f"used={json_}"); print(f"impostor={fake}"); print(f"changed={changed}"); print(f"who={others[0]}")
