#!/usr/bin/env python3
"""The small KQL engine of the room siem-2, for the tables of Microsoft 365. The words and their meaning are the
real ones. The records are CSV files with the real names of the columns, and here every column is a text."""
import csv, json, os, re, sys
from datetime import datetime, timezone

DATA = os.environ.get("SEARCH_DATA") or os.path.expanduser("~/office")
class Oops(Exception): pass

# ---- the records ----
def tables(): return [t for t in ("SigninLogs", "AuditLogs", "OfficeActivity") if os.path.exists(f"{DATA}/{t}.csv")]
def load(name):
    with open(f"{DATA}/{name}.csv", newline="") as f: rows = list(csv.DictReader(f))
    return list(rows[0]) if rows else [], rows

STEP = {"s": 1, "m": 60, "h": 3600, "d": 86400}
def floor(when, span):
    m = re.fullmatch(r"(\d+)([smhd])", span)
    if not m: raise Oops(f"I do not understand the time {span}. Write it like 1h, 15m or 1d.")
    n = int(m[1]) * STEP[m[2]]; t = seconds(when)
    return stamp(t - t % n), n
def seconds(when): return int(datetime.strptime(when, "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=timezone.utc).timestamp())
def stamp(t): return datetime.fromtimestamp(t, timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")

# ---- cutting a text without breaking what is inside quotes or brackets ----
def cut(text, sep):
    out, part, deep, quote = [], "", 0, ""
    i = 0
    while i < len(text):
        c = text[i]
        if quote: quote = "" if c == quote else quote
        elif c in "\"'": quote = c
        elif c in "([": deep += 1
        elif c in ")]": deep -= 1
        m = None if quote or deep or c in "\"'" else re.compile(sep, re.I).match(text, i)
        if m and m.end() > i: out.append(part); part = ""; i = m.end(); continue
        part += c; i += 1
    if quote: raise Oops("There is a quote that is never closed.")
    if deep: raise Oops("There is a bracket that is never closed, or one too many.")
    return [p.strip() for p in out + [part]]
unquote = lambda s: s[1:-1] if len(s) > 1 and s[0] in "\"'" and s[-1] == s[0] else s

# ---- conditions ----
TOKEN = re.compile(r"""\s*(?:("[^"]*"|'[^']*')|(\d+(?:\.\d+)?)(?![\w.])|(!?[A-Za-z_]\w*)|(==|!=|=~|!~|<=|>=|=|<|>|\(|\)|,))""")
term = lambda v, w: re.search(r"(?<![A-Za-z0-9])" + re.escape(str(w)) + r"(?![A-Za-z0-9])", str(v), re.I) is not None
low = lambda v: str(v).lower()
def order(a, b):
    if isinstance(a, (int, float)) != isinstance(b, (int, float)): raise Oops(f"I cannot compare a number with a text: {a} and {b}.")
    return (a > b) - (a < b)
def same(a, b):
    if isinstance(a, (int, float)) != isinstance(b, (int, float)): raise Oops('One of the two is a text and the other one a number. The columns of these tables are texts, so write the value in quotes: ResultType == "0"')
    return a == b
KQL = {"==": same, "!=": lambda a, b: not same(a, b), "=~": lambda a, b: low(a) == low(b), "!~": lambda a, b: low(a) != low(b),
       "has": term, "contains": lambda a, b: low(b) in low(a), "startswith": lambda a, b: low(a).startswith(low(b)), "endswith": lambda a, b: low(a).endswith(low(b))}
KQL.update({"<": lambda a, b: order(a, b) < 0, ">": lambda a, b: order(a, b) > 0, "<=": lambda a, b: order(a, b) <= 0, ">=": lambda a, b: order(a, b) >= 0})
for w in ("has", "contains", "startswith", "endswith"): KQL["!" + w] = lambda a, b, f=KQL[w]: not f(a, b)

def condition(text, columns, lang):
    """Turns a text such as Result == "failure" and Bytes > 10 into a function that says yes or no to a record."""
    ops = KQL
    if lang == "kql": text = re.sub(r"datetime\(([^)]*)\)", lambda m: '"' + moment(m[1]) + '"', text)
    tokens, i = [], 0
    while text[i:].strip():
        m = TOKEN.match(text, i)
        if not m: raise Oops(f"I do not understand this piece: {text[i:].strip()[:30]}")
        tokens.append(("text", m[1][1:-1]) if m[1] is not None else ("number", float(m[2]) if "." in m[2] else int(m[2])) if m[2] else ("word", m[3]) if m[3] else ("sign", m[4])); i = m.end()
    pos = 0
    peek = lambda: tokens[pos] if pos < len(tokens) else (None, None)
    def take():
        nonlocal pos
        if pos >= len(tokens): raise Oops("The condition ends too early. Something is missing at the end.")
        pos += 1; return tokens[pos - 1]
    word = lambda w: peek()[0] == "word" and (peek()[1] == w if lang == "kql" else peek()[1].lower() == w)
    def either():
        parts = [both()]
        while word("or"): take(); parts.append(both())
        return parts[0] if len(parts) == 1 else lambda r: any(p(r) for p in parts)
    def both():
        parts = [one()]
        while word("and"): take(); parts.append(one())
        return parts[0] if len(parts) == 1 else lambda r: all(p(r) for p in parts)
    def close():
        if take()[1] != ")": raise Oops("I expected a bracket that closes: )")
    def one():
        if word("not"): take(); f = one(); return lambda r: not f(r)
        if peek() == ("sign", "("): take(); f = either(); close(); return f
        left = operand(); sign = take()[1]
        if sign in ("in", "!in"):
            if take()[1] != "(": raise Oops('After "in" comes a list between brackets: in ("a", "b")')
            values = [take()[1]]
            while peek() == ("sign", ","): take(); values.append(take()[1])
            close(); return lambda r: (left(r) in values) == (sign == "in")
        if sign == "=" and lang == "kql": raise Oops('In KQL, "is equal to" is written with two signs: ==')
        if sign not in ops: raise Oops(f'After {tokens[pos - 2][1]} I expected a comparison ({" ".join(k for k in ops if k[0] != "!")}), and I found {sign}.')
        right = operand(); f = ops[sign]
        return lambda r: left(r) is not None and right(r) is not None and f(left(r), right(r))
    def operand():
        what, value = take()
        if what in ("text", "number"): return lambda r: value
        if what == "word":
            if lang == "kql": known(value, columns)
            return lambda r: r.get(value)
        raise Oops(f"I expected a column or a value, and I found {value}")
    f = either()
    if pos < len(tokens): raise Oops(f"I do not know what to do with this: {tokens[pos][1]}")
    return f
def known(name, columns):
    if name not in columns:
        close = [c for c in columns if c.lower() == name.lower()]
        raise Oops(f"There is no column {name}. " + (f"The capitals matter: {close[0]}." if close else "There are: " + ", ".join(columns)))
    return name
def moment(text):
    text = unquote(text.strip()).replace("T", " ").rstrip("Z")
    for shape in ("%Y-%m-%d %H:%M:%S", "%Y-%m-%d %H:%M", "%Y-%m-%d"):
        try: return datetime.strptime(text, shape).strftime("%Y-%m-%dT%H:%M:%SZ")
        except ValueError: pass
    raise Oops(f"I do not understand the date {text}. Write it like datetime(2027-07-12 08:00).")

# ---- counting ----
rank = lambda v: (0, 0) if v is None else (1, v) if isinstance(v, (int, float)) else (2, str(v))
def different(values): return sorted({v for v in values if v is not None}, key=rank)
def numbers(values, name):
    values = [v for v in values if v is not None]
    if any(not isinstance(v, (int, float)) for v in values): raise Oops(f"{name} needs numbers, and that column has texts.")
    return values
def add(name, values):
    if name == "count": return len(values)
    if name in ("dc", "dcount"): return len(different(values))
    if name in ("values", "make_set"): return ", ".join(map(str, different(values)))
    if name in ("min", "max"): v = different(values); return v[0 if name == "min" else -1] if v else None
    v = numbers(values, name); return None if not v else sum(v) if name == "sum" else round(sum(v) / len(v), 2)
def group(rows, keys, sums):
    piles = {}
    for r in rows: piles.setdefault(tuple(r.get(k) for k in keys), []).append(r)
    if not keys: piles = {(): rows}
    return [dict(zip(keys, k)) | {label: add(name, [r for r in pile if test(r)] if column is None else [r.get(column) for r in pile]) for label, name, column, test in sums} for k, pile in sorted(piles.items(), key=lambda p: [rank(v) for v in p[0]])]
CALL = re.compile(r"(\w+)\((.*)\)", re.S)

# ---- KQL: the table first, and then pipes ----
def kql_sums(text, columns):
    out = []
    for i, piece in enumerate(cut(text, ",")):
        m = re.match(r"(\w+)\s*=(?![=~])\s*(.*)", piece, re.S); label, what = (m[1], m[2]) if m else (None, piece)
        m = CALL.fullmatch(what.strip())
        if not m or m[1] not in ("count", "countif", "dcount", "sum", "avg", "min", "max", "make_set"): raise Oops(f"I do not know how to calculate {what or 'nothing'}. I know count(), countif(x), dcount(X), sum(X), avg(X), min(X), max(X) and make_set(X).")
        name, arg = m[1], m[2].strip()
        if name == "count": out.append((label or "count_", "count", None, lambda r: True))
        elif name == "countif": out.append((label or "countif_", "count", None, condition(arg, columns, "kql")))
        else: out.append((label or {"make_set": "set"}.get(name, name) + "_" + arg, name, known(arg, columns), None))
    return out
def kql(text):
    text = "\n".join(l for l in text.splitlines() if not l.strip().startswith("//"))
    first, *stages = cut(text.strip(), r"\|"); names = tables()
    if first not in names: raise Oops((f"There is no table {first}. " if re.fullmatch(r"\w+", first) else "A question begins with the name of a table, alone. ") + "There are: " + ", ".join(names))
    columns, rows = load(first)
    for stage in stages:
        name, _, rest = re.sub(r"\s+", " ", stage, count=1).partition(" "); rest = rest.strip()
        if name in ("where", "filter"): f = condition(rest, columns, "kql"); rows = [r for r in rows if f(r)]
        elif name == "summarize":
            parts = cut(" " + rest, r"\s+by\s+"); keys = []
            sums = kql_sums(parts[0], columns) if parts[0] else []
            for piece in cut(parts[1], ",") if len(parts) > 1 else []:
                m = re.fullmatch(r"(?:(\w+)\s*=\s*)?bin\(\s*(\w+)\s*,\s*(\w+)\s*\)", piece)
                if m: label = m[1] or known(m[2], columns); rows = [r | {label: floor(r[m[2]], m[3])[0]} for r in rows]; keys.append(label)
                else: keys.append(known(piece, columns))
            rows = group(rows, keys, sums); columns = keys + [s[0] for s in sums]
        elif name in ("sort", "order", "top"):
            most = 0
            if name == "top":
                m = re.match(r"(\d+)\s+(by\s.*)", rest, re.S)
                if not m: raise Oops("It is written like this: top 5 by count_")
                most, rest = int(m[1]), m[2]
            if not re.match(r"by\s", rest): raise Oops(f"It is written like this: {name} by count_ desc")
            for piece in reversed(cut(rest[2:], ",")):
                k, _, way = piece.partition(" "); known(k, columns)
                if way.strip() not in ("", "asc", "desc"): raise Oops(f"After the column comes asc or desc, and I found {way.strip()}.")
                rows = sorted(rows, key=lambda r: rank(r.get(k)), reverse=way.strip() != "asc")
            rows = rows[:most] if most else rows
        elif name in ("take", "limit"):
            if not rest.isdigit(): raise Oops("How many? For example: take 5")
            rows = rows[:int(rest)]
        elif name in ("project", "distinct"):
            columns = [known(k, columns) for k in cut(rest, ",")]; rows = [{k: r.get(k) for k in columns} for r in rows]
            if name == "distinct": rows = [dict(t) for t in dict.fromkeys(tuple(r.items()) for r in rows)]
        elif name == "count": rows = [{"Count": len(rows)}]; columns = ["Count"]
        else: raise Oops(f"This small engine does not know {name or 'an empty piece between two pipes'}. It knows: where, summarize, sort, top, take, project, distinct, count.")
    return columns, rows

LANGUAGES = {"kql": kql}
def show(columns, rows, most=40):
    cells = [columns] + [["" if r.get(c) is None else str(r[c])[:150] for c in columns] for r in rows[:most]]
    wide = [max(len(row[i]) for row in cells) for i in range(len(columns))]
    lines = ["  ".join(v.ljust(w) for v, w in zip(row, wide)).rstrip() for row in cells]
    lines.insert(1, "  ".join("-" * w for w in wide))
    return "\n".join(lines) + f"\n({len(rows)} {'row' if len(rows) == 1 else 'rows'}{f', and here are the first {most}' if len(rows) > most else ''})"
if __name__ == "__main__":
    lang, args = sys.argv[1], sys.argv[2:]; plain = "--csv" in args; args = [a for a in args if a != "--csv"]
    try:
        if len(args) == 2 and args[0] == "-f":
            try: text = open(args[1]).read()
            except OSError: raise Oops(f"I cannot read the file {args[1]}.")
        elif len(args) == 1: text = args[0]
        else: sys.exit(f"Write the question between single quotes: {lang} '" + ("SigninLogs | take 5") + "'")
        columns, rows = LANGUAGES[lang](text)
        if plain: w = csv.writer(sys.stdout, lineterminator="\n"); w.writerow(columns); w.writerows([r.get(c) for c in columns] for r in rows)
        else: print(show(columns, rows))
    except Oops as e: sys.exit(f"{lang}: {e}")
