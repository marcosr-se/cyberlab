"""Invents the repository of the shop, commit by commit, and prints the answers. The shop, the people and the keys are not real."""
import os, random, subprocess, sys
from datetime import datetime, timedelta
out, keys_file = sys.argv[1:3]
R = random.SystemRandom()
SHOP, OTHER, EXAMPLE = ["qp_live_" + "".join(R.choice("bcdfgjkqrstvwxz23456789") for _ in range(24)) for _ in range(3)]

# ---- the program ----
def app(failed=False, *pages):
    routes = "".join(f'        web.get("/{path}", {method});\n' for path, method in pages)
    imports = "java.io.IOException java.nio.file.Files java.nio.file.Path java.util.Properties" + (" java.util.UUID" if failed else "")
    return "".join(f"import {i};\n" for i in imports.split()) + '''
/** The shop of Lantern Supplies. */
public class App {

    public static void main(String[] args) throws Exception {
        Web web = new Web();
        web.get("/", App::home);
''' + routes + '''        web.start(80);
    }

    static Web.Reply home(Web.Request request) {
        return Web.page("Lantern Supplies", "<p>We are open " + setting("shop.hours") + ".</p>");
    }

    /** One line of config/shop.properties. */
    static String setting(String name) {
        Properties all = new Properties();
        try (var file = Files.newBufferedReader(Path.of("config/shop.properties"))) {
            all.load(file);
        } catch (IOException e) {
            System.err.println("No settings: " + e.getMessage());
        }
        return all.getProperty(name, "");
    }
''' + ('''
    /** Looks for a name in a table of the folder data, and gives what is beside it. Or null, if it is not there. */
    static String find(String table, String name) throws IOException {
        for (String line : Files.readAllLines(Path.of("data", table + ".csv"))) {
            String[] part = line.split(";");
            if (part[0].equals(name)) return part[1];
        }
        return null;
    }

    /** The answer when a page has failed. The log gets everything, and the visitor never sees e.getMessage(). */
    static Web.Reply failed(Web.Request request, Exception e) {
        String reference = UUID.randomUUID().toString();
        System.err.println("reference " + reference + " " + request.path);
        e.printStackTrace();
        return Web.page(500, "Something has failed", "<p>It is our fault. If you write to us, give us this number: " + reference + "</p>");
    }
''' if failed else "") + "}\n"

GOOD = "catch (IOException e) {\n            return App.failed(request, e);\n"
def page(end, name, doc, method, table, field, missing, title):
    return f'''import java.io.IOException;

/** {doc} */
public class {name} {{

    static Web.Reply {method}(Web.Request request) {{
        try {{
            String found = App.find("{table}", request.query.get("{field}"));
            if (found == null) return Web.page(404, "{missing}", "<p>Look at the name again.</p>");
            return Web.page("{title}", "<p>" + Web.escape(found) + "</p>");
        }} {end}        }}
    }}
}}
'''
orders = lambda end: page(end, "Orders", "One order, by its number.", "order", "orders", "number", "No such order", "Your order")
stock = lambda end: page(end, "Stock", "How many are left of each thing.", "stock", "stock", "product", "We do not sell that", "How many are left")
returns = lambda end: page(end, "Returns", "How long does a customer have to give something back?", "returns", "returns", "product", "We do not sell that", "You can give it back")
def payments(key):
    return '''import java.io.IOException;
import java.net.URI;
import java.net.http.*;

/** Talks to Quaypay, the company that charges the cards. See docs/quaypay.md */
public class Payments {

''' + key + '''

    static Web.Reply pay(Web.Request request) {
        try {
            return Web.redirect(ask(Integer.parseInt(request.query.get("order"))));
        } catch (NumberFormatException e) {
            return Web.page(400, "That is not an order", "<p>Write its number, such as 1201.</p>");
        } catch (IOException | InterruptedException e) {
            System.err.println("Quaypay does not answer: " + e.getMessage());
            return App.failed(request, e);
        }
    }

    /** Quaypay gives us the address where the customer pays. */
    static String ask(int order) throws IOException, InterruptedException {
        HttpRequest question = HttpRequest.newBuilder(URI.create("https://api.quaypay.example/start"))
            .POST(HttpRequest.BodyPublishers.ofString("key=" + KEY + "&order=" + order)).build();
        return HttpClient.newHttpClient().send(question, HttpResponse.BodyHandlers.ofString()).body();
    }
}
'''
settings = lambda hours, extra="": f"shop.name=Lantern Supplies\nshop.hours={hours}\n{extra}"
readme = lambda more="": "# The shop of Lantern Supplies\n\nA small website in Java. The code is in `src`.\n" + more
order, stk, ret, pay = ("order", "Orders::order"), ("stock", "Stock::stock"), ("returns", "Returns::returns"), ("pay", "Payments::pay")

# Somebody wrote this in one of the three pages, and nobody saw it.
bad_file, bad_page, text = R.choice([("Orders.java", orders, "We cannot find your order now"), ("Stock.java", stock, "We cannot look at the stock now"),
                                     ("Returns.java", returns, "We cannot answer now")])
name = R.choice(["failure", "x", "ex", "wrong"])
BAD = f'catch (IOException {name}) {{\n            return Web.page(500, "{text}", "<p>Please send us this: " + {name}.getMessage() + "</p>");\n'

# The second key, in a small script of the team
tool, what, why, title = R.choice([("refunds", "refund", "Gives the money of one order back", "Give money back from the terminal"),
                                   ("receipts", "receipt", "Asks for the receipt of one order again", "Ask for a receipt again"),
                                   ("charges", "charge", "Says if one order is paid", "See from the terminal if an order is paid")])
script = f'''#!/bin/bash
# {why}. Use it like this: tools/{tool}.sh 1201
QUAYPAY_KEY={OTHER}
curl -s -d "key=$QUAYPAY_KEY&order=$1" https://api.quaypay.example/{what}
'''
guide = f'''# Quaypay

Quaypay charges the cards of our customers. We send it a key and the number of the order.

The key looks like this one. It is invented, and it opens nothing:

    QUAYPAY_KEY={EXAMPLE}

The real ones are in the panel of Quaypay.
'''
workflow = '''name: check
on: [push, pull_request]
permissions:
  contents: read
jobs:
  check:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          fetch-depth: 0
      - uses: lantern-tools/setup-scanners@v2
      - run: gitleaks git --redact
      - run: ./check.sh
'''
rule = '''rules:
  - id: error-in-page
    languages: [java]
    severity: ERROR
    message: The visitor would read the text of the exception. Use App.failed(request, e).
    pattern-either:
      - pattern: Web.page(..., e.getMessage())
      # Sara: this finds only one of the four bad examples.
      # Still missing: other names, a text around it, other places, and the stack trace.
'''
examples = '''// Examples for the rule error-in-page. The shop does not use this file.
class Examples {

    Web.Reply alone(Exception e) {
        // ruleid: error-in-page
        return Web.page(500, "Error", e.getMessage());
    }

    Web.Reply withTextAround(Exception wrong) {
        // ruleid: error-in-page
        return Web.page(500, "Error", "<p>It says: " + wrong.getMessage() + "</p>");
    }

    Web.Reply inTheTitle(IOException e) {
        // ruleid: error-in-page
        return Web.page(500, "Error: " + e.getMessage(), "<p>Try again.</p>");
    }

    Web.Reply stackTrace(Exception e) {
        StringWriter text = new StringWriter();
        // ruleid: error-in-page
        e.printStackTrace(new PrintWriter(text));
        return Web.page(500, "Error", text.toString());
    }

    Web.Reply inTheLog(Exception e) {
        // ok: error-in-page
        System.err.println("Problem: " + e.getMessage());
        // ok: error-in-page
        e.printStackTrace();
        // ok: error-in-page
        return Web.page(500, "Error", "<p>Write to us.</p>");
    }
}
'''

# ---- the history ----
sara, tom, nina, omar = [(n, n.split()[0].lower() + "@lantern.example") for n in ("Sara Vidal", "Tom Keller", "Nina Ferro", "Omar Haddad")]
key_from_file = '    static final String KEY = App.setting("quaypay.key");'
key_from_outside = '    // The server gives the key to the program when it starts.\n    static final String KEY = System.getenv("QUAYPAY_KEY");'
pages = {"Orders.java": orders, "Stock.java": stock, "Returns.java": returns}
shelf = lambda vanes: f"gauge;14\nvane;{vanes}\nbarometer;9\n"
start = "\n## Start it\n\nIt needs Java 17 and the class `Web`.\n"
history = [
    ("09-01", sara, "The first page of the shop", {"README.md": readme(), "src/App.java": app(), "config/shop.properties": settings("from 9 to 17")}),
    ("09-04", tom, "Look at an order", {"src/Orders.java": orders(GOOD), "data/orders.csv": "1201;Rain gauge\n1202;Wind vane\n1203;Barometer\n", "src/App.java": app(True, order)}),
    ("09-09", omar, "Say how to start it", {"README.md": readme(start)}),
    ("09-15", tom, "Show the stock", {"src/Stock.java": stock(GOOD), "data/stock.csv": shelf(6), "src/App.java": app(True, order, stk)}),
    ("09-23", nina, "How long to give something back", {"src/Returns.java": returns(GOOD), "data/returns.csv": "gauge;30 days\nvane;30 days\nbarometer;60 days\n", "src/App.java": app(True, order, stk, ret)}),
    ("10-02", omar, "Longer hours in autumn", {"config/shop.properties": settings("from 9 to 18")}),
    ("10-13", nina, "Notes about Quaypay", {"docs/quaypay.md": guide}),
    ("10-21", nina, "Take payments with Quaypay", {"src/Payments.java": payments(key_from_file), "src/App.java": app(True, order, stk, ret, pay),
        "config/shop.properties": settings("from 9 to 18", f"quaypay.key={SHOP}\n")}),
    ("+31", nina, "Take the key out of the settings", {"src/Payments.java": payments(key_from_outside), "config/shop.properties": settings("from 9 to 18")}),
    ("10-29", omar, "Fewer wind vanes", {"data/stock.csv": shelf(3)}),
    ("11-05", tom, title, {f"tools/{tool}.sh": script}),
    ("11-12", sara, "Check every change on the server", {".github/workflows/check.yml": workflow}),
    ("11-20", omar, "Hours of the winter", {"config/shop.properties": settings("from 10 to 18")}),
    ("12-03", tom, "Friendlier answers when something fails", {f"src/{bad_file}": pages[bad_file](BAD)}),
    ("12-10", omar, "Say who to ask", {"README.md": readme(start + "\n## Questions\n\nAsk Sara or Tom.\n")}),
    ("12-17", sara, "Begin a rule for the error pages (not finished)", {"rules/error-in-page.yml": rule, "rules/error-in-page.java": examples}),
    ("12-21", omar, "Hours of Christmas", {"config/shop.properties": settings("from 10 to 14")}),
]
os.makedirs(out); os.chdir(out)
env = dict(os.environ, GIT_CONFIG_GLOBAL="/dev/null", GIT_CONFIG_NOSYSTEM="1")
def git(*a, **more): subprocess.run(["git", *a], check=True, env=dict(env, **more), stdout=subprocess.DEVNULL)
git("init", "-q", "--template=", "-b", "main")   # without the examples that Git leaves in .git/hooks
git("config", "user.name", "Student"); git("config", "user.email", "student@lantern.example")
os.makedirs(".git/hooks", exist_ok=True)
made = []   # when each key was made, for the panel of Quaypay
for day, (who, mail), subject, files in history:
    if day[0] == "+": when += timedelta(minutes=int(day[1:]) + R.randint(0, 20), seconds=R.randint(0, 59))
    else: when = datetime.strptime("2026-" + day, "%Y-%m-%d") + timedelta(days=R.randint(0, 2), hours=R.randint(9, 16), minutes=R.randint(0, 59), seconds=R.randint(0, 59))
    for path, content in files.items():
        os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
        with open(path, "w") as f: f.write(content)
        if path.endswith(".sh"): os.chmod(path, 0o755)
    date = when.strftime("%Y-%m-%dT%H:%M:%S") + ("+0200" if when < datetime(2026, 10, 25, 3) else "+0100")
    if subject in ("Take payments with Quaypay", title): made.append(f"{when.day} {when:%B}")
    git("add", "-A")
    git("commit", "-q", "-m", subject, GIT_AUTHOR_NAME=who, GIT_AUTHOR_EMAIL=mail, GIT_AUTHOR_DATE=date,
        GIT_COMMITTER_NAME=who, GIT_COMMITTER_EMAIL=mail, GIT_COMMITTER_DATE=date)

with open(keys_file, "w") as f: f.write(f"shop;{SHOP};{made[0]}\n{tool};{OTHER};{made[1]}\n")
print(f"second=tools/{tool}.sh"); print(f"place={bad_file}")
