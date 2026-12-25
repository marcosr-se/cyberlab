#!/usr/bin/env python3
"""Builds rooms/catalog.json from the table of rooms and checks it. Usage: catalog.py tools/catalog.txt [PLAN.md]"""
import json, sys, re, pathlib
# Exploits, Metasploit and Windows are practised outside: rooms/practice.json
CORE = """networking linux windows http principles crypto scripting cloud process reporting recon nmap vulnscan
shells passwords linprivesc pivoting ad cms phishing proxy discovery sqli xss cmdi traversal upload ssrf access xxe auth csrf
api logic misconfig ai soc siem logs winlogs traffic ids ir increport hunting attck malware forensics chain
services threatintel automation endpoint lfi ssti nosql graphql browser httpheaders js iac architecture iam resilience thirdparty""".split()
root = pathlib.Path(__file__).parent.parent
stages, rooms = [], []
for line in open(sys.argv[1]):
    line = line.rstrip("\n")
    if line.startswith("#"):
        n, t, es = line[1:].split("|"); stages.append({"n": int(n), "title": t, "es": es})
    elif line:
        i, t, h, mode, kind, needs, topics, es = line.split("|")
        rooms.append(dict(id=i, stage=stages[-1]["n"], title=t, hours=float(h), mode=mode, kind=kind, needs=needs.split(), topics=topics.split(), es=es))
seen, problems = set(), []
for r in rooms:
    problems += [f"{r['id']} needs {n}, which is not earlier" for n in r["needs"] if n not in seen]
    if r["id"] in seen: problems.append("duplicate " + r["id"])
    seen.add(r["id"])
covered = {t for r in rooms for t in r["topics"]}
problems += [f"core topic without a room: {t}" for t in CORE if t not in covered]
used = {n for r in rooms for n in r["needs"]}
loose = [r["id"] for r in rooms if r["id"] not in used]
(root / "rooms/catalog.json").write_text(json.dumps({k: [{a: b for a, b in x.items() if a != "es"} for x in v] for k, v in (("stages", stages), ("rooms", rooms))}, ensure_ascii=False, indent=1))
hrs = lambda x: f"{x:g}".replace(".", ",")
out = []
for s in stages:
    rs = [r for r in rooms if r["stage"] == s["n"]]
    out += [f"### Etapa {s['n']} · {s['title']} ({len(rs)} {'sala' if len(rs) == 1 else 'salas'}, {hrs(sum(r['hours'] for r in rs))} h)", "", s["es"] + ".", "",
            "| Sala | Qué aprendes | Horas | Tipo | Máquina | Antes |", "|---|---|---|---|---|---|"]
    names = {"own": "propia", "embed": "libre", "data": "datos", "link": "externa", "none": "—"}
    out += [f"| **{r['title']}** `{r['id']}` | {r['es']} | {hrs(r['hours'])} | {r['mode']} | {names[r['kind']]} | {', '.join(r['needs']) or '—'} |" for r in rs] + [""]
total = sum(r["hours"] for r in rooms)
by = {k: (sum(r["kind"] == k for r in rooms), sum(r["hours"] for r in rooms if r["kind"] == k)) for k in ("own", "embed", "data", "link", "none")}
if len(sys.argv) > 2:
    p = pathlib.Path(sys.argv[2]); s = p.read_text()
    p.write_text(re.sub(r"(<!-- mapa -->\n).*?(<!-- /mapa -->)", lambda m: m[1] + "\n".join(out) + m[2], s, flags=re.S))
print(f"{len(rooms)} rooms, {total:g} h, core {len(CORE)} covered {len(set(CORE) & covered)}")
print("by kind", by); print("not needed by anything:", loose)
for w in (4, 6, 8): print(f"{w} h/week: {total/w:.0f} weeks, with +25% reviews {total*1.25/w:.0f}")
print("PROBLEMS:", problems or "none"); sys.exit(bool(problems))
