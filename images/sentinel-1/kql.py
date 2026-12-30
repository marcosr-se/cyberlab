#!/usr/bin/env python3
"""A piece of KQL, the language of Microsoft Sentinel and Defender, for asking questions to the tables of this lab.

The words, their meaning and the names of the new columns are the real ones. What is missing says so.
Tables: DATA/<Table>.jsonl, and DATA/schema.json with the type of each column and the time that "now" is."""
import base64, ipaddress, json, os, re, sys
from datetime import datetime, timedelta, timezone

DATA = os.environ.get("KQL_DATA") or "/srv/tables"
class Oops(Exception): pass
UTC = timezone.utc
def when(v):
    if isinstance(v, datetime) or v is None: return v
    t = str(v).strip().replace(" ", "T").rstrip("Z")
    for shape in ("%Y-%m-%dT%H:%M:%S.%f", "%Y-%m-%dT%H:%M:%S", "%Y-%m-%dT%H:%M", "%Y-%m-%d"):
        try: return datetime.strptime(t, shape).replace(tzinfo=UTC)
        except ValueError: pass
    return None
UNIT = {"d": 86400, "h": 3600, "m": 60, "s": 1, "ms": .001}
def write(v):
    if v is None: return ""
    if isinstance(v, bool): return str(v).lower()
    if isinstance(v, datetime): return v.strftime("%Y-%m-%dT%H:%M:%S") + (f".{v.microsecond // 1000:03d}" if v.microsecond else "") + "Z"
    if isinstance(v, timedelta):
        s = int(abs(v).total_seconds()); return ("-" if v < timedelta(0) else "") + (f"{s // 86400}." if s >= 86400 else "") + f"{s // 3600 % 24:02d}:{s // 60 % 60:02d}:{s % 60:02d}"
    if isinstance(v, (dict, list)): return json.dumps(plain(v), ensure_ascii=False, separators=(",", ":"))
    if isinstance(v, float) and v == int(v): return str(int(v))
    return str(v)
def plain(v):
    if isinstance(v, dict): return {k: plain(x) for k, x in v.items()}
    if isinstance(v, list): return [plain(x) for x in v]
    return write(v) if isinstance(v, (datetime, timedelta)) else v
hashable = lambda v: write(v) if isinstance(v, (dict, list)) else v

# ---- words ----
TOKEN = re.compile(r"""\s+|//[^\n]*|(?P<text>[@hH]?"(?:[^"\\]|\\.)*"|[@hH]?'(?:[^'\\]|\\.)*')|(?P<span>\d+(?:\.\d+)?(?:ms|[dhms])\b)|(?P<number>\d+\.\d+|\d+)(?![A-Za-z_])
  |(?P<sign>!(?:has_cs|has|contains_cs|contains|startswith|endswith|in~|in\b|between)|in~|==|!=|=~|!~|<=|>=|<>|\.\.|\$left\b|\$right\b|[-+*/%()\[\],;|.<>=:{}])|(?P<word>[A-Za-z_]\w*)""", re.X)
def words(text):
    out, i = [], 0
    while i < len(text):
        m = TOKEN.match(text, i)
        if not m:
            if text[i] in "\"'": raise Oops("There is a quote that is never closed.")
            raise Oops(f"I do not understand this piece: {text[i:i + 30].strip()}")
        k = m.lastgroup; v = m[0]; at = i; i = m.end()
        if k == "text":
            raw = v[0] == "@"; v = v.lstrip("@hH")[1:-1]; out.append((k, v if raw else re.sub(r"\\(.)", lambda x: {"n": "\n", "t": "\t"}.get(x[1], x[1]), v), at))
        elif k == "number": out.append((k, float(v) if "." in v else int(v), at))
        elif k == "span": n, u = re.fullmatch(r"([\d.]+)(\w+)", v).groups(); out.append((k, timedelta(seconds=float(n) * UNIT[u]), at))
        elif k: out.append((k, v, at))
    return out + [("end", None, len(text))]

# ---- functions of one value ----
def same(a, b):
    if a is None or b is None: return False
    number = lambda v: isinstance(v, (int, float)) and not isinstance(v, bool)
    if isinstance(a, datetime) and isinstance(b, str): b = when(b)
    if isinstance(b, datetime) and isinstance(a, str): a = when(a)
    if number(a) != number(b) or isinstance(a, bool) != isinstance(b, bool) or isinstance(a, datetime) != isinstance(b, datetime) or isinstance(a, timedelta) != isinstance(b, timedelta):
        raise Oops(f"I cannot compare {write(a)!r} with {write(b)!r}: one is a {kind(a)} and the other one is a {kind(b)}." + (' A number between quotes is a text.' if "string" in (kind(a), kind(b)) else ""))
    return True
def kind(v): return "bool" if isinstance(v, bool) else "long" if isinstance(v, int) else "real" if isinstance(v, float) else "datetime" if isinstance(v, datetime) else "timespan" if isinstance(v, timedelta) else "dynamic" if isinstance(v, (dict, list)) else "string"
low = lambda v: write(v).lower()
def term(a, b, fold=True): return re.search(r"(?<![A-Za-z0-9])" + re.escape(write(b)) + r"(?![A-Za-z0-9])", write(a), re.I if fold else 0) is not None
COMPARE = {"==": lambda a, b: same(a, b) and a == b, "!=": lambda a, b: not (same(a, b) and a == b), "<>": lambda a, b: not (same(a, b) and a == b), "<": lambda a, b: same(a, b) and a < b, ">": lambda a, b: same(a, b) and a > b,
  "<=": lambda a, b: same(a, b) and a <= b, ">=": lambda a, b: same(a, b) and a >= b, "=~": lambda a, b: low(a) == low(b), "!~": lambda a, b: low(a) != low(b),
  "has": term, "has_cs": lambda a, b: term(a, b, False), "contains": lambda a, b: low(b) in low(a), "contains_cs": lambda a, b: write(b) in write(a), "startswith": lambda a, b: low(a).startswith(low(b)), "endswith": lambda a, b: low(a).endswith(low(b))}
for w in ("has", "has_cs", "contains", "contains_cs", "startswith", "endswith"): COMPARE["!" + w] = lambda a, b, f=COMPARE[w]: not f(a, b)
def cut(v, size):
    if v is None: return None
    if isinstance(v, datetime): base = datetime(1, 1, 1, tzinfo=UTC); return base + ((v - base) // size) * size
    if isinstance(v, timedelta): return (v // size) * size
    return (v // size) * size
def number(v, f):
    try: return f(float(v)) if f is int else f(v)
    except (TypeError, ValueError): return None
def dynamic(v):
    if not isinstance(v, str): return v
    try: return json.loads(v)
    except ValueError: return v
def extract(p, g, t): m = re.search(p, write(t)); return m[g] if m else ""
def inside(ip, net):
    try: return ipaddress.ip_address(ip) in ipaddress.ip_network(net, strict=False)
    except ValueError: return None
def split(t, sep, i=None): parts = write(t).split(sep); return parts if i is None else parts[i:i + 1]
STEP = {"second": 1, "minute": 60, "hour": 3600, "day": 86400}
def diff(unit, a, b):
    if unit not in STEP: raise Oops(f"datetime_diff knows here: {', '.join(STEP)}.")
    return int(cut(a, timedelta(seconds=STEP[unit])).timestamp() - cut(b, timedelta(seconds=STEP[unit])).timestamp()) // STEP[unit]
def decode(t):
    try: return base64.b64decode(t).decode()
    except ValueError: return ""
def shape(d, f):
    for k, p in (("yyyy", "%Y"), ("MM", "%m"), ("dd", "%d"), ("HH", "%H"), ("mm", "%M"), ("ss", "%S")): f = f.replace(k, p)
    return d.strftime(f)
FUNCTIONS = {
  "tolower": low, "toupper": lambda t: write(t).upper(), "strlen": lambda t: len(write(t)), "strcat": lambda *a: "".join(map(write, a)), "substring": lambda t, i, n=None: write(t)[i:] if n is None else write(t)[i:i + n],
  "split": split, "replace_string": lambda t, a, b: write(t).replace(a, b), "extract": extract, "indexof": lambda t, x: write(t).find(x), "trim": lambda p, t: re.sub(f"^(?:{p})+|(?:{p})+$", "", write(t)), "base64_decode_tostring": decode,
  "isempty": lambda v: v in (None, ""), "isnotempty": lambda v: v not in (None, ""), "isnull": lambda v: v is None, "isnotnull": lambda v: v is not None, "coalesce": lambda *a: next((v for v in a if v not in (None, "")), None),
  "tostring": write, "toint": lambda v: number(v, int), "tolong": lambda v: number(v, int), "todouble": lambda v: number(v, float), "toreal": lambda v: number(v, float), "todatetime": when, "parse_json": dynamic, "todynamic": dynamic, "tobool": lambda v: low(v) in ("true", "1"),
  "array_length": lambda v: len(v) if isinstance(v, list) else None, "set_has_element": lambda s, v: v in (s or []), "pack_array": lambda *a: list(a), "bin": cut, "floor": cut, "startofday": lambda d: cut(d, timedelta(days=1)), "hourofday": lambda d: d.hour,
  "dayofweek": lambda d: timedelta(days=(d.weekday() + 1) % 7), "datetime_diff": diff, "format_datetime": shape, "ipv4_is_in_range": inside, "ipv4_is_private": lambda ip: any(inside(ip, n) for n in ("10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16")),
  "round": lambda v, n=0: round(v, n), "abs": abs, "min_of": min, "max_of": max, "not": lambda v: not v}
SUMS = ("count", "countif", "dcount", "dcountif", "sum", "sumif", "avg", "min", "max", "make_set", "make_set_if", "make_list", "arg_max", "arg_min", "take_any")
OPERATORS = "where, extend, project, project-away, project-rename, summarize, join, union, mv-expand, distinct, sort, top, take, count, getschema"
rank = lambda v: (0, 0) if v is None else (1, float(v)) if isinstance(v, (int, float)) else (2, v.timestamp()) if isinstance(v, datetime) else (3, v.total_seconds()) if isinstance(v, timedelta) else (4, write(v))

class Table:
    def __init__(self, columns, rows): self.columns, self.rows = columns, rows
SCHEMA = None
def schema():
    global SCHEMA
    if SCHEMA is None: SCHEMA = json.load(open(f"{DATA}/schema.json"))
    return SCHEMA
def now(): return when(schema()["now"])
def load(name):
    types = schema()["tables"].get(name)
    if types is None:
        near = [t for t in schema()["tables"] if t.lower() == name.lower()]
        raise Oops(f"There is no table {name}. " + (f"The capitals matter: {near[0]}." if near else "There are: " + ", ".join(schema()["tables"])))
    rows = [json.loads(l) for l in open(f"{DATA}/{name}.jsonl")]
    for c, t in types.items():
        if t == "datetime":
            for r in rows: r[c] = when(r.get(c))
    return Table(dict(types), rows)

class Reader:
    """Reads a question from left to right. An expression becomes a function of one row."""
    def __init__(self, text): self.t, self.i, self.names, self.text = words(text), 0, {}, text
    def peek(self, n=0): return self.t[min(self.i + n, len(self.t) - 1)]
    def take(self): self.i += 1; return self.t[self.i - 1]
    def sign(self, s): return self.peek()[0] in ("sign", "word") and self.peek()[1] == s
    def eat(self, s):
        if self.sign(s): self.i += 1; return True
    def must(self, s, why=""):
        if not self.eat(s): raise Oops(f"I expected {s} and I found {'the end' if self.peek()[0] == 'end' else self.peek()[1]}. {why}".strip())
    # -- the whole text: let a = …; let b = …; question
    def everything(self):
        last = None
        while self.peek()[0] != "end":
            if self.eat(";"): continue
            if self.eat("let"):
                name = self.name(); self.must("="); self.names[name] = self.value()
                if self.peek()[0] != "end": self.must(";", "Each let ends with a ;")
            else:
                last = self.question()
                if self.peek()[0] != "end" and not self.sign(";"): raise Oops(f"I do not know what to do with this: {write(self.peek()[1])}")
        if last is None: raise Oops("There is a let, but there is no question after it.")
        return last
    def name(self):
        k, v, _ = self.take()
        if k != "word": raise Oops(f"I expected a name, and I found {'the end' if k == 'end' else write(v)}.")
        return v
    def value(self):
        """After let: a table, or one value."""
        k, v, _ = self.peek(); after = self.peek(1)
        table = k == "word" and (v in schema()["tables"] or isinstance(self.names.get(v), Table) or v in ("union", "datatable", "_GetWatchlist") or after[1] == "|")
        if table or (v == "(" and after[0] == "word" and (after[1] in schema()["tables"] or isinstance(self.names.get(after[1]), Table) or after[1] == "union")): return self.question()
        if v == "dynamic" or after: return self.expression({})[0]({})
    def source(self):
        if self.eat("("): t = self.question(); self.must(")"); return t
        if self.eat("union"): return self.union(None)
        if self.eat("datatable"): return self.datatable()
        if self.eat("print"): cells = self.items({}); r = {n: f({}) for n, f, _ in cells}; return Table({n: kind(v) for n, v in r.items()}, [r])
        v = self.name(); t = self.names.get(v)
        if v == "_GetWatchlist": self.must("("); v = "watchlist_" + write(self.take()[1]); self.must(")")
        if isinstance(t, Table): return Table(dict(t.columns), [dict(r) for r in t.rows])
        if v in self.names: raise Oops(f"{v} is one value, and a question begins with a table.")
        return load(v)
    def datatable(self):
        self.must("("); columns = {}
        while not self.eat(")"): n = self.name(); self.must(":"); columns[n] = self.name(); self.eat(",")
        self.must("["); cells = []
        while not self.eat("]"): cells.append(self.expression({})[0]({})); self.eat(",")
        n = len(columns); return Table(columns, [dict(zip(columns, cells[i:i + n])) for i in range(0, len(cells), n)])
    def question(self):
        t = self.source()
        while self.eat("|"): t = self.operator(t)
        return t
    # -- operators
    def operator(self, t):
        if self.peek()[0] != "word": raise Oops("After a | comes a word, such as where or summarize.")
        name = self.name()
        while self.sign("-") and name in ("project", "mv", "make"): self.take(); name += "-" + self.name()
        if name in ("where", "filter"):
            f, _ = self.expression(t.columns); return Table(t.columns, [r for r in t.rows if f(r) is True])
        if name == "extend":
            for n, f, k in self.items(t.columns):
                for r in t.rows: r[n] = f(r)
                t.columns[n] = k or self.guess(t.rows, n)
            return t
        if name == "project":
            cells = self.items(t.columns); rows = [{n: f(r) for n, f, _ in cells} for r in t.rows]
            return Table({n: k or self.guess(rows, n) for n, _, k in cells}, rows)
        if name == "project-away":
            gone = [self.column(t.columns)]
            while self.eat(","): gone.append(self.column(t.columns))
            keep = {c: k for c, k in t.columns.items() if c not in gone}; return Table(keep, [{c: r.get(c) for c in keep} for r in t.rows])
        if name == "project-rename":
            new = {}
            while True:
                n = self.name(); self.must("=", "It is written: project-rename New = Old"); new[self.column(t.columns)] = n
                if not self.eat(","): break
            return Table({new.get(c, c): k for c, k in t.columns.items()}, [{new.get(c, c): r.get(c) for c in t.columns} for r in t.rows])
        if name == "distinct":
            cells = [(c, (lambda r, c=c: r.get(c)), k) for c, k in t.columns.items()] if self.eat("*") else self.items(t.columns)
            seen = {}
            for r in t.rows: x = {n: f(r) for n, f, _ in cells}; seen.setdefault(tuple(map(hashable, x.values())), x)
            return Table({n: k or "string" for n, _, k in cells}, list(seen.values()))
        if name == "count": return Table({"Count": "long"}, [{"Count": len(t.rows)}])
        if name == "getschema": return Table({"ColumnName": "string", "ColumnType": "string"}, [{"ColumnName": c, "ColumnType": k} for c, k in t.columns.items()])
        if name in ("take", "limit"): n = self.expression({})[0]({}); return Table(t.columns, t.rows[:n])
        if name in ("sort", "order", "top"):
            n = None
            if name == "top": n = self.expression({})[0]({})
            self.must("by", "For example: sort by Timestamp asc"); keys = []
            while True:
                f, _ = self.expression(t.columns); way = "desc"
                if self.sign("asc") or self.sign("desc"): way = self.take()[1]
                if self.eat("nulls"): self.take()
                keys.append((f, way))
                if not self.eat(","): break
            for f, way in reversed(keys): t.rows = sorted(t.rows, key=lambda r: rank(f(r)), reverse=way == "desc")
            return Table(t.columns, t.rows if n is None else t.rows[:n])
        if name == "summarize": return self.summarize(t)
        if name == "join": return self.join(t)
        if name == "union": return self.union(t)
        if name == "mv-expand": return self.expand(t)
        if name == "render": raise Oops("This lab has no screen for drawings. In Microsoft, render makes a graph with the same numbers.")
        raise Oops(f"This piece of KQL does not know {name}. It knows: {OPERATORS}.")
    def guess(self, rows, n): return next((kind(r[n]) for r in rows if r.get(n) is not None), "string")
    def column(self, columns):
        v = self.name(); return known(v, columns)
    def items(self, columns):
        """Name = expression, or an expression alone, which gets the name that Microsoft gives it."""
        out, spare = [], 0; columns = dict(columns)
        while True:
            label = None
            if self.peek()[0] == "word" and self.peek(1)[1] == "=" and self.peek(1)[0] == "sign": label = self.name(); self.take()
            f, about = self.expression(columns)
            if not label: label = about.get("name")
            if not label: spare += 1; label = f"Column{spare}"
            out.append((label, f, about.get("type"))); columns[label] = about.get("type") or "string"
            if not self.eat(","): return out
    def summarize(self, t):
        sums, keys = [], []
        while not self.sign("by") and not self.sign("|") and not self.sign(")") and not self.sign(";") and self.peek()[0] != "end":
            label = None
            if self.peek()[0] == "word" and self.peek(1)[1] == "=" and self.peek(1)[0] == "sign": label = self.name(); self.take()
            what = self.name()
            if what not in SUMS: raise Oops(f"summarize does not know {what}. It knows: {', '.join(SUMS)}.")
            self.must("("); args = []
            while not self.eat(")"):
                if self.eat("*"): args.append(("*", None)); continue
                f, about = self.expression(t.columns); args.append((about.get("name") or "", f)); self.eat(",") or self.sign(")") or self.must(")")
            if what not in ("count",) and not args: raise Oops(f"{what} of what? It needs a column between the brackets.")
            sums.append((label, what, args))
            if not self.eat(","): break
        if self.eat("by"): keys = self.items(t.columns)
        for n, _, kd in keys:
            if kd == "dynamic": raise Oops(f"summarize cannot make groups by {n}, because it comes from inside a JSON and its type is dynamic. Write tostring(…) around it.")
        piles = {}
        for r in t.rows: k = [f(r) for _, f, _ in keys]; piles.setdefault(tuple(map(hashable, k)), (k, []))[1].append(r)
        if not keys and not piles: piles = {(): ([], [])}
        columns, rows = {n: k or "string" for n, _, k in keys}, []
        for k, pile in piles.values():
            out = {n: v for (n, _, _), v in zip(keys, k)}
            for label, what, args in sums: self.add(out, columns, label, what, args, pile, t.columns)
            rows.append(out)
        if not rows:
            for label, what, args in sums: self.add({}, columns, label, what, args, [], t.columns)
        return Table({c: k or self.guess(rows, c) for c, k in columns.items()}, sorted(rows, key=lambda r: [rank(r.get(n)) for n, _, _ in keys]))
    def add(self, out, columns, label, what, args, pile, have):
        if what in ("arg_max", "arg_min"):
            f = args[0][1]; best = None
            for r in pile:
                v = f(r)
                if v is not None and (best is None or (rank(v) > rank(f(best)) if what == "arg_max" else rank(v) < rank(f(best)))): best = r
            more = [(c, (lambda r, c=c: r.get(c))) for c in have if c not in out and c != args[0][0]] if len(args) > 1 and args[1][0] == "*" else args[1:]
            for n, g in [(label or args[0][0], f)] + more: out[n] = None if best is None else g(best); columns[n] = have.get(n)
            return
        name = label or (what + "_" if what in ("count", "countif", "sumif", "dcountif") and not (args and args[0][0] and what in ("sumif", "dcountif")) else {"make_set": "set", "make_list": "list", "make_set_if": "set", "take_any": ""}.get(what, what) + ("_" if what != "take_any" else "") + args[0][0])
        if what.endswith("if"): test = args[-1][1]; pile = [r for r in pile if test(r) is True]
        v = [x for x in (args[0][1](r) for r in pile) if x is not None] if what not in ("count", "countif") else pile
        if what in ("count", "countif"): x = len(pile)
        elif what in ("dcount", "dcountif"): x = len({hashable(y) for y in v})
        elif what in ("make_set", "make_set_if"): x = list({hashable(y): y for y in v}.values())
        elif what == "make_list": x = v
        elif what == "take_any": x = v[0] if v else None
        elif what in ("min", "max"): x = (min if what == "min" else max)(v, key=rank) if v else None
        else:
            if any(not isinstance(y, (int, float, timedelta)) for y in v): raise Oops(f"{what} needs numbers.")
            x = (sum(v, timedelta()) if v and isinstance(v[0], timedelta) else sum(v)) if what in ("sum", "sumif") else sum(v) / len(v) if v else None
        out[name] = x; columns[name] = {"count": "long", "countif": "long", "dcount": "long", "dcountif": "long", "make_set": "dynamic", "make_list": "dynamic", "make_set_if": "dynamic"}.get(what)
    KINDS = ("innerunique", "inner", "leftouter", "rightouter", "fullouter", "leftanti", "leftsemi", "rightanti", "rightsemi")
    def join(self, left):
        how = "innerunique"
        if self.eat("kind"):
            self.must("="); how = {"anti": "leftanti", "leftantisemi": "leftanti", "outer": "fullouter"}.get(self.peek()[1], self.peek()[1]); self.take()
            if how not in self.KINDS: raise Oops(f"There is no join of the kind {how}. There are: {', '.join(self.KINDS)}.")
        right = self.source(); self.must("on", "A join needs on, and the column that is the same in both."); pairs = []
        while True:
            if self.sign("$left") or self.sign("$right"):
                a = self.take()[1]; self.must("."); x = self.name(); self.must("=="); b = self.take()[1]; self.must("."); y = self.name()
                if a == b: raise Oops("In a join, one side is $left and the other one is $right.")
                pairs.append((x, y) if a == "$left" else (y, x))
            else: x = self.name(); pairs.append((x, x))
            if not (self.eat(",") or self.eat("and")): break
        for x, y in pairs: known(x, left.columns, "the table of the left"); known(y, right.columns, "the table of the right")
        for x, y in pairs:
            if "dynamic" in (left.columns[x], right.columns[y]): raise Oops(f"join cannot compare {x}, because its type is dynamic. Before, make a column of text with extend and tostring(…).")
        kl = lambda r: tuple(hashable(r.get(x)) for x, _ in pairs); kr = lambda r: tuple(hashable(r.get(y)) for _, y in pairs)
        if how in ("leftanti", "leftsemi"): have = {kr(r) for r in right.rows}; return Table(left.columns, [r for r in left.rows if (kl(r) in have) == (how == "leftsemi")])
        if how in ("rightanti", "rightsemi"): have = {kl(r) for r in left.rows}; return Table(right.columns, [r for r in right.rows if (kr(r) in have) == (how == "rightsemi")])
        new = {}
        for c in right.columns:
            n, i = c, 0
            while n in left.columns or n in new.values(): i += 1; n = f"{c}{i}"
            new[c] = n
        rows = left.rows
        if how == "innerunique": rows = list({kl(r): r for r in reversed(rows)}.values())[::-1]  # Microsoft keeps any one of them
        index = {}
        for r in right.rows: index.setdefault(kr(r), []).append(r)
        out, used = [], set()
        for r in rows:
            mates = index.get(kl(r), []); used.add(kl(r))
            out += [r | {new[c]: m.get(c) for c in right.columns} for m in mates]
            if not mates and how in ("leftouter", "fullouter"): out.append(r | {n: None for n in new.values()})
        if how in ("rightouter", "fullouter"): out += [{c: None for c in left.columns} | {new[c]: m.get(c) for c in right.columns} for m in right.rows if kr(m) not in used]
        return Table(left.columns | {new[c]: k for c, k in right.columns.items()}, out)
    def union(self, first):
        tables = [("", first)] if first else []; source = None
        while self.peek()[1] in ("kind", "withsource", "isfuzzy") and self.peek(1)[1] == "=":
            w = self.name(); self.take(); v = self.take()[1]; source = v if w == "withsource" else source
        while True:
            n = self.peek()[1]; tables.append((write(n), self.source()))
            if not self.eat(","): break
        columns = {source: "string"} if source else {}
        for _, t in tables: columns |= {c: k for c, k in t.columns.items() if c not in columns}
        return Table(columns, [{c: r.get(c) for c in columns} | ({source: n} if source else {}) for n, t in tables for r in t.rows])
    def expand(self, t):
        cells = self.items(t.columns); out = []; to = None
        if self.eat("to"): self.must("typeof"); self.must("("); to = self.name(); self.must(")")
        for r in t.rows:
            lists = [dynamic(f(r)) for _, f, _ in cells]; lists = [v if isinstance(v, list) else [{k: x} for k, x in v.items()] if isinstance(v, dict) else [v] for v in lists]
            for i in range(max(map(len, lists)) or 1): out.append(r | {n: v[i] if i < len(v) else None for (n, _, _), v in zip(cells, lists)})
        for n, _, _ in cells: t.columns[n] = to or "dynamic"
        return Table(t.columns, out)
    # -- expressions. Each one returns (function of a row, {"name": the name it would get, "type": its type})
    def expression(self, columns): return self.either(columns)
    def either(self, c):
        parts = [self.both(c)]
        while self.eat("or"): parts.append(self.both(c))
        if len(parts) == 1: return parts[0]
        return (lambda r: any(f(r) is True for f, _ in parts)), {"type": "bool"}
    def both(self, c):
        parts = [self.compare(c)]
        while self.eat("and"): parts.append(self.compare(c))
        if len(parts) == 1: return parts[0]
        return (lambda r: all(f(r) is True for f, _ in parts)), {"type": "bool"}
    def many(self, c):
        """The list of in, has_any and has_all: values between brackets, or a table with one column."""
        self.must("(", 'A list goes between brackets: ("a", "b")')
        if self.peek()[0] == "word" and (isinstance(self.names.get(self.peek()[1]), Table) or self.peek()[1] in schema()["tables"]):
            t = self.question(); self.must(")"); first = next(iter(t.columns)); v = [r.get(first) for r in t.rows]; return lambda r: v
        items = []
        while not self.eat(")"): items.append(self.expression(c)[0]); self.eat(",")
        def values(r):
            out = []
            for f in items: v = f(r); out += v if isinstance(v, list) else [v]
            return out
        return values
    def compare(self, c):
        f, about = self.sum(c); k, s, _ = self.peek()
        if k not in ("sign", "word"): return f, about
        if s == "=": raise Oops('To compare, KQL uses two signs: == (one alone gives a name).')
        if s in ("in", "in~", "!in", "!in~"):
            self.take(); values = self.many(c); fold = low if s.endswith("~") else hashable; yes = s[0] != "!"
            return (lambda r: (fold(f(r)) in {fold(v) for v in values(r)}) == yes), {"type": "bool"}
        if s in ("has_any", "has_all"): self.take(); values = self.many(c); test = any if s == "has_any" else all; return (lambda r: test(term(f(r), v) for v in values(r))), {"type": "bool"}
        if s in ("between", "!between"):
            self.take(); self.must("("); a = self.sum(c)[0]; self.must("..", "It is written: between (a .. b)"); b = self.sum(c)[0]; self.must(")")
            def test(r):
                v, x, y = f(r), a(r), b(r); y = x + y if isinstance(y, timedelta) and isinstance(x, datetime) else y
                return (COMPARE[">="](v, x) and COMPARE["<="](v, y)) == (s == "between")
            return test, {"type": "bool"}
        if s == "matches" and self.peek(1)[1] == "regex": self.take(); self.take(); g = self.sum(c)[0]; return (lambda r: re.search(g(r), write(f(r))) is not None), {"type": "bool"}
        if s in COMPARE: self.take(); g = self.sum(c)[0]; h = COMPARE[s]; return (lambda r: h(f(r), g(r))), {"type": "bool"}
        return f, about
    def sum(self, c):
        f, about = self.times(c)
        while self.sign("+") or self.sign("-"): f, about = self.math(self.take()[1], f, self.times(c)[0]), {}
        return f, about
    def times(self, c):
        f, about = self.unary(c)
        while self.sign("*") or self.sign("/") or self.sign("%"): f, about = self.math(self.take()[1], f, self.unary(c)[0]), {}
        return f, about
    def math(self, s, f, g):
        def go(r):
            a, b = f(r), g(r)
            if a is None or b is None: return None
            try:
                if s == "+": return a + b
                if s == "-": return a - b
                if s == "*": return a * b
                if s == "%": return a % b
                return (a // b if isinstance(a, int) and isinstance(b, int) else a / b) if b else None
            except TypeError: raise Oops(f"I cannot calculate {write(a)} {s} {write(b)}: a {kind(a)} and a {kind(b)}.")
        if s == "+":
            def plus(r):
                if isinstance(f(r), str) or isinstance(g(r), str): raise Oops("Texts are joined with strcat(a, b), and not with +.")
                return go(r)
            return plus
        return go
    def unary(self, c):
        if self.eat("-"): f = self.unary(c)[0]; return (lambda r: None if f(r) is None else -f(r)), {}
        f, about = self.primary(c)
        while True:
            if self.sign("."):
                self.take(); n = self.name(); f = (lambda f, n: lambda r: (dynamic(f(r)) or {}).get(n) if isinstance(dynamic(f(r)), dict) else None)(f, n); about = {"name": f"{about.get('name', '')}_{n}", "type": "dynamic"}
            elif self.sign("["):
                self.take(); g = self.expression(c)[0]; self.must("]")
                def pick(r, f=f, g=g):
                    v, i = dynamic(f(r)), g(r)
                    try: return v[i] if isinstance(v, list) else v.get(i) if isinstance(v, dict) else None
                    except (IndexError, TypeError): return None
                f = pick; about = {"name": about.get("name", ""), "type": "dynamic"}
            else: return f, about
    def primary(self, c):
        k, v, _ = self.take()
        if k in ("text", "number", "span"): return (lambda r: v), {"type": kind(v)}
        if v == "(" : f, about = self.expression(c); self.must(")"); return f, about
        if v == "[":
            items = []
            while not self.eat("]"): items.append(self.expression(c)[0]); self.eat(",")
            return (lambda r: [f(r) for f in items]), {"type": "dynamic"}
        if v == "{":
            pairs = []
            while not self.eat("}"): key = self.take()[1]; self.must(":"); pairs.append((key, self.expression(c)[0])); self.eat(",")
            return (lambda r: {a: f(r) for a, f in pairs}), {"type": "dynamic"}
        if k == "end": raise Oops("The question ends too early. Something is missing at the end.")
        if k != "word": raise Oops(f"I expected a column or a value, and I found {v}")
        if v in ("true", "false"): return (lambda r: v == "true"), {"type": "bool"}
        if self.sign("("): return self.call(v, c)
        if v in c: return (lambda r: r.get(v)), {"name": v, "type": c[v]}
        if v in self.names and not isinstance(self.names[v], Table): x = self.names[v]; return (lambda r: x), {"type": kind(x)}
        known(v, c)
    def call(self, v, c):
        self.must("(")
        if v in ("datetime", "date"):
            a = self.t[self.i][2]
            while not self.sign(")") and self.peek()[0] != "end": self.take()
            text = self.text[a:self.t[self.i][2]].strip().strip("\"'"); self.must(")"); d = now() if text == "now" else when(text)
            if d is None: raise Oops(f"I do not understand the date {text}. Write it like datetime(2027-03-10 08:00).")
            return (lambda r: d), {"type": "datetime"}
        args = []
        while not self.eat(")"):
            args.append(self.expression(c)); 
            if not self.eat(",") and not self.sign(")"): self.must(")")
        f = [a for a, _ in args]
        if v == "ingestion_time": return (lambda r: when(r.get("_ingested"))), {"type": "datetime"}
        if v == "now": return (lambda r: now() + (f[0](r) if f else timedelta())), {"type": "datetime"}
        if v == "ago":
            if not f: raise Oops("ago of what? For example ago(1h).")
            def ago(r):
                s = f[0](r)
                if not isinstance(s, timedelta): raise Oops("ago needs a time, such as 30m, 6h or 7d.")
                return now() - s
            return ago, {"type": "datetime"}
        if v == "dynamic": return f[0], {"type": "dynamic"}
        if v in ("iff", "iif"):
            if len(f) != 3: raise Oops("iff needs three things: iff(condition, if yes, if no)")
            return (lambda r: f[1](r) if f[0](r) is True else f[2](r)), {}
        if v == "case":
            if len(f) % 2 == 0: raise Oops("case needs an answer for the rest, at the end.")
            return (lambda r: next((f[i + 1](r) for i in range(0, len(f) - 1, 2) if f[i](r) is True), None) if any(f[i](r) is True for i in range(0, len(f) - 1, 2)) else f[-1](r)), {}
        if v in SUMS: raise Oops(f"{v} only works inside summarize.")
        if v not in FUNCTIONS: raise Oops(f"This piece of KQL does not know the function {v}.")
        g = FUNCTIONS[v]; named = v in ("tostring", "toint", "tolong", "todouble", "todatetime", "bin", "floor", "startofday", "todynamic", "parse_json")
        def go(r):
            a = [x(r) for x in f]
            if a and a[0] is None and v in ("bin", "floor", "startofday", "hourofday", "dayofweek", "datetime_diff", "format_datetime", "round", "abs"): return None
            try: return g(*a)
            except TypeError: raise Oops(f"{v} cannot work with this: {', '.join(map(write, a))}")
        types = {"tostring": "string", "tolower": "string", "strcat": "string", "extract": "string", "toint": "int", "tolong": "long", "todouble": "real", "parse_json": "dynamic", "split": "dynamic", "todatetime": "datetime", "startofday": "datetime"}
        return go, {"name": args[0][1].get("name", "") if named and args else "", "type": args[0][1].get("type") if v in ("bin", "floor") else types.get(v)}
def known(name, columns, where="this table"):
    if name in columns: return name
    near = [c for c in columns if c.lower() == name.lower()]
    raise Oops(f"There is no column {name} in {where}. " + (f"The capitals matter: {near[0]}." if near else "There are: " + ", ".join(columns)))

def ask(text): return Reader(text).everything()
def show(t, most=40):
    names = list(t.columns); cells = [names] + [[write(r.get(c)).replace("\n", " ")[:90] for c in names] for r in t.rows[:most]]
    wide = [max(len(row[i]) for row in cells) for i in range(len(names))]
    lines = ["  ".join(v.ljust(w) for v, w in zip(row, wide)).rstrip() for row in cells]; lines.insert(1, "  ".join("-" * w for w in wide))
    return "\n".join(lines) + f"\n({len(t.rows)} {'row' if len(t.rows) == 1 else 'rows'}{f', and here are the first {most}' if len(t.rows) > most else ''})"
if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if a != "--json"]
    try:
        if len(args) == 2 and args[0] == "-f":
            try: text = open(args[1]).read()
            except OSError: raise Oops(f"I cannot read the file {args[1]}.")
        elif len(args) == 1: text = args[0]
        else: sys.exit("Write the question between single quotes: kql 'SigninLogs | take 5'     or from a file: kql -f question.kql")
        t = ask(text)
        print(json.dumps({"columns": t.columns, "rows": plain(t.rows)}) if "--json" in sys.argv else show(t))
    except Oops as e: sys.exit(f"kql: {e}")
    except RecursionError: sys.exit("kql: This question has too many brackets.")
