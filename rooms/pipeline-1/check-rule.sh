r=/home/student/shop/rules; d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
[ -f $r/error-in-page.yml ] || { echo "I cannot find ~/shop/rules/error-in-page.yml."; exit 1; }
cat > "$d/Cases.java" <<'J'
class Cases {
    Web.Reply a(Exception other) {
        // BAD alone, with another name
        return Web.page(404, "Error", other.getMessage());
    }
    Web.Reply b(Exception e) {
        // BAD with text around, on two lines
        return Web.page("Error", "<p>This happened: "
            + e.getMessage() + "</p>");
    }
    Web.Reply c(Exception cause) {
        // BAD inside another method
        return Web.page(500, "Error", "<p>%s</p>".formatted(Web.escape(cause.getMessage())));
    }
    Web.Reply d(Exception e) {
        // BAD in the title
        return Web.page(500, "Failed: " + e.getMessage(), "");
    }
    Web.Reply e(Exception boom) {
        StringWriter page = new StringWriter();
        // BAD the stack trace, as text
        boom.printStackTrace(new PrintWriter(page));
        // ok a page without the exception
        return Web.page(500, "Error", "<p>Reference 1234</p>");
    }
    Web.Reply f(Exception e) {
        // ok the text goes to the log
        System.err.println("Problem 1234: " + e.getMessage());
        // ok the stack trace goes to the log
        e.printStackTrace();
        // ok the words are only a text
        return Web.page(500, "Error", "<p>We never show e.getMessage() here.</p>");
    }
    Web.Reply g(Exception e) {
        // ok the agreed way
        return App.failed(null, e);
    }
    Web.Reply h(Web.Request request) {
        // ok a normal page
        return Web.page("Hello", "<p>" + Web.escape(request.query.get("name")) + "</p>");
    }
}
J
semgrep scan --quiet --json --config $r/error-in-page.yml "$d/Cases.java" > "$d/out" 2> "$d/err" < /dev/null
code=$?
if [ $code != 0 ] || ! grep -q '"results"' "$d/out"; then
  echo "Semgrep cannot read your rule. Look at the spaces at the beginning of the lines, and at the symbols of each pattern."
  grep -hoE "in \"[^\"]*\", line [0-9]+|Invalid pattern[^\\]*" "$d/err" "$d/out" | sed "s|$r/||" | tail -1; exit 1
fi
python3 - "$d/out" "$d/Cases.java" <<'P' || exit 1
import json, sys
lines = open(sys.argv[2]).read().split("\n")
def case(n):                                   # the comment above that line
    while "// BAD" not in lines[n - 1] and "// ok" not in lines[n - 1]: n -= 1
    return lines[n - 1].split("// ")[1]
found = {case(r["start"]["line"]) for r in json.load(open(sys.argv[1]))["results"]}
cases = [l.split("// ")[1] for l in lines if "// BAD" in l or "// ok" in l]
for c in cases:
    if c.startswith("BAD") and c not in found: sys.exit(print("I tried it with other code. It does not find this one: " + c[4:] + ".") or 1)
for c in cases:
    if c.startswith("ok") and c in found: sys.exit(print("I tried it with other code. It warns about this one, and it is right: " + c[3:] + ".") or 1)
P
echo "It finds five new pages that say too much, and it stays quiet with the six good lines."
