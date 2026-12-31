// Tests that need no Docker and no open port: they call the server's own handler.
import { failure, program, script, solution } from "./examples.js";
import test from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import vm from "node:vm";
import { Readable } from "node:stream";

process.env.CYBERLAB_PROGRESS = path.join(fs.mkdtempSync(path.join(os.tmpdir(), "cyberlab-")), "progress.json");
const { timedTest, missedCards, exercise, handle, machine, terminalAllowed } = await import("../server.js");
const { ready, GOALS } = await import("../exam.js");
const practical = await import("../practical.js");
const { isCorrect, loadRooms, catalog, outside, kind, shape, readLesson, recaps } = await import("../content.js");
const { shortRoute } = await import("../route.js");
const prog = await import("../progress.js");
const lab = await import("../lab.js");
const { untaught, taskTexts, typed, parse } = await import("./taught.js");
const certs = JSON.parse(fs.readFileSync(path.join(import.meta.dirname, "../rooms/certs.json"), "utf8")).groups.flatMap((g) => g.certs);
const lesson = (r) => fs.readFileSync(path.join(r.dir, "lesson.md"), "utf8");

async function call(method, url, { body, headers } = {}) {
  const req = Readable.from(body === undefined ? [] : [JSON.stringify(body)]);
  Object.assign(req, { method, url, headers: { host: "localhost:5180", ...(method === "POST" && { origin: "http://localhost:5180" }), ...headers } });
  const res = { headersSent: false, writeHead(c, h) { this.code = c; this.headers = h; this.headersSent = true; }, end(d) { this.data = d; } };
  await handle(req, res);
  return { code: res.code, headers: res.headers, text: String(res.data), json: () => JSON.parse(res.data) };
}
const post = (room, action, body = {}, headers) => call("POST", `/api/room/${room}/${action}`, { body, headers });

test("every room is complete and never asks for something it does not have", () => {
  for (const r of loadRooms()) {
    const ids = r.tasks.map((t) => t.id), placed = r.steps.flatMap((s) => s.blocks).filter((b) => b.task).map((b) => b.task);
    assert.deepEqual([...placed].sort(), [...ids].sort(), `${r.id}: tasks in the lesson`);
    assert.equal(new Set(ids).size, ids.length);
    assert.ok(r.about, r.id);
    for (const t of r.tasks) {
      assert.ok(t.ask && t.points > 0, `${r.id}/${t.id}`);
      if (kind(t) === "explain") { assert.ok(!t.review && t.model); continue; }
      assert.equal(t.hints?.length, 3, `${r.id}/${t.id} hints`);
      assert.ok(t.solution, `${r.id}/${t.id} solution`);
      if (kind(t) === "answer") assert.ok(t.key ? r.machine : t.answers.length);
      if (t.check) assert.ok([t.check].flat().every((c) => fs.existsSync(path.join(r.dir, c.script))) && ["target", "attackbox", ...r.machine.targets.map((m) => m.name)].some((m) => fs.existsSync(path.join(r.dir, m === "target" ? "fix.sh" : `fix-${m}.sh`))), `${r.id}/${t.id}: the check and its model fix`);
    }
    if (r.machine) {
      assert.ok(fs.existsSync(path.join(r.dir, "solve.sh")));
      for (const m of r.machine.targets) assert.ok(fs.existsSync(path.join(lab.ROOT, "images", m.image, "Dockerfile")));
      for (const t of r.terminals) assert.ok(!t.after || ids.includes(t.after));
    }
  }
});

test("nothing is used before it is taught", () => {
  assert.deepEqual(parse("grep -vc x 'a -z.txt' | sort -nr").map((c) => c[0] + c[1].join("")), ["grep-v-c", "sort-n-r"]);
  assert.deepEqual(untaught(loadRooms(), (r) => [...taskTexts(r), ["lesson", typed(lesson(r))]]), []);
});

test("the verifier tells a record that speaks of an error from a command that fails", () => {
  const shown = "student@target:~$ x\ndatabase   syntax error: a text starts at ' and has no end";
  assert.equal(failure("head desk/*.txt", shown), undefined);
  assert.ok(failure("python3 mine.py", shown) && failure("cat a | sh", shown));
  assert.ok(failure("head desk/9.txt", "$ x\nhead: cannot open 'desk/9.txt' for reading: No such file or directory"));
  assert.ok(failure("grep -Q a b", "$ x\ngrep: invalid option -- 'Q'") && failure("head a", "$ x\n-bash: head: command not found"));
  assert.equal(failure("ls x", "$ x\nls: cannot access 'x'", "ls: cannot access 'x'"), undefined, "the lesson shows it on purpose");
});

test("a fixed answer written in solve.sh is the one of the room", () => {
  for (const r of loadRooms().filter((x) => x.machine)) {
    const text = fs.readFileSync(path.join(r.dir, "solve.sh"), "utf8");
    for (const [, id, said] of text.matchAll(/\becho "([\w-]+)=([^"$`]*)"/g)) {
      const t = r.tasks.find((x) => x.id === id);
      if (t?.answers) assert.ok(isCorrect(t, said, {}), `${r.id}/${id}: solve.sh says ${said}`);
    }
  }
});

test("each room goes in short steps and leads to the next one", () => {
  const rooms = loadRooms(), next = (r) => rooms.filter((x) => x.needs.includes(r.id));
  for (const r of rooms) {
    for (const s of r.steps) assert.ok(s.title && s.blocks.filter((b) => b.task).length <= 3, `${r.id}: ${s.title}`);
    for (const n of r.needs) assert.ok(!rooms.some((x) => x.id === n) || rooms.findIndex((x) => x.id === n) < rooms.indexOf(r), `${r.id} comes after ${n}`);
    if (next(r).length && r.id !== "proxy-1") assert.ok(next(r).some((x) => lesson(r).includes(`**${x.title}**`)), `${r.id} says what comes next`);
    for (const [usage, what] of r.commands) assert.ok(usage && what && what.split(/\s+/).length <= 14, `${r.id}: ${usage}`);
  }
});

test("when a lesson names another room, that room exists", () => {
  const titles = catalog().rooms.map((r) => r.title), others = ["Group Policy", "Maven Central", "Hack The Box", "Web Security Academy", "OWASP Juice Shop"];
  for (const r of loadRooms())
    for (const [, name] of [lesson(r), JSON.stringify(r.tasks)].join("\n").matchAll(/\b(?:in|of|from|is|as|with|and|to|before|after) \*\*([A-Z][\w',-]*(?: [\w',-]+)* [A-Z][\w',-]*)\*\*/g))
      if (!/[A-Z]{2}/.test(name)) assert.ok(titles.includes(name) || others.includes(name), `${r.id}: there is no room with the name ${name}`);
});

test("a lesson only says that you know something from a room that comes before", () => {
  const all = catalog().rooms, by = Object.fromEntries(all.map((r) => [r.id, r])), named = Object.fromEntries(all.map((r) => [r.title, r.id]));
  const before = (id, seen = new Set()) => { for (const n of by[id].needs) if (!seen.has(n)) before(n, seen.add(n)); return seen; };
  for (const r of loadRooms()) {
    const known = before(r.id), text = [lesson(r).split("## What you can do now")[0], ...r.tasks.flatMap((t) => [t.ask, ...(t.hints ?? []), t.solution, t.model])].filter(Boolean).join("\n");
    for (const sentence of text.split(/(?<=[.:?!])\s|\n/)) for (const [, name] of sentence.matchAll(/\*\*([^*]+)\*\*/g))
      if (named[name] && named[name] !== r.id && !known.has(named[name])) assert.doesNotMatch(sentence.replace(/\*\*[^*]+\*\*/g, "**…**"), /\byou (?:already |have )?(?:know|saw|seen|learned|looked|did|done|met|wrote|read a|built|repaired|found)\b|\bas in \*\*|^Rooms?: /i, `${r.id} speaks of ${name} as if it were done`);
  }
});

test("the shape of an answer helps with the format and gives nothing away", () => {
  const of = (a) => shape({ answers: [a] });
  assert.deepEqual(["marta", "FLAG{ab12}", "13", "10.13.37.10", "21:05:33", "/etc/passwd"].map(of), ["", "FLAG{…}", "A number", "An address: 0.0.0.0", "00:00:00", "The whole path: /…"]);
  assert.equal(shape({ key: "x" }, {}), "");
});

test("an old Docker, which cannot close off the machines, is refused", () => {
  assert.match(lab.oldDocker("27.5.1"), /28 or later/);
  assert.equal(lab.oldDocker("29.9.1"), "");
});

test("the verifier types a lesson as a student does", () => {
  const lesson = "```run\nls\nnano a.sh\n```\n```\n#!/bin/bash\necho hi\n```\n[[q]]\n```\nstudent@target:~$ ./a.sh\nhi\n```";
  assert.deepEqual(script(lesson), [{ prompt: "", command: "ls" }, { prompt: "", command: "nano a.sh" }, { file: "a.sh", text: "#!/bin/bash\necho hi\n" },
    { task: "q" }, { prompt: "student@target:~$ ", command: "./a.sh" }]);
  assert.deepEqual(solution({ solution: "`nmap target`, then `curl http://<address>/` and the word `open`" }, new Set(["nmap", "curl"])), ["nmap target"]);
  const python = "```python\nimport sys\n```";
  assert.deepEqual(program({ ask: "Finish `weak.py` and run it.", solution: python }), { file: "weak.py", text: "import sys\n" });
  assert.equal(program({ ask: "`invoice.py` keeps its settings as numbers.", solution: python }), null, "a file of the machine is never written over");
});

test("the coach reads the terminal", () => {
  const coach = vm.runInNewContext(fs.readFileSync(path.join(import.meta.dirname, "../public/coach.js"), "utf8") + ";coach");
  const say = (text, ...rest) => { const l = text.split("\n"); return coach(l, l.length - 1, ...rest); };
  assert.equal(say("student@target:~/notes$ ").folder, "~/notes");
  assert.equal(say("student@target:~$ cat x\ncat: x: No such file or directory\nstudent@target:~$ ").tone, "error");
  assert.equal(say("student@target:~$ cat x\ncat: x: No such file or directory\nstudent@target:~$ ls\nx\nstudent@target:~$ ").tone, "place", "an old error is forgotten");
  assert.equal(say("student@target:~$ grep denied log\n21:04 Permission denied for leo\nstudent@target:~$ ").tone, "place", "words inside a file are not an error");
  assert.match(say("student@target:~$ echo 'a\n> ").text, /closing quote/);
  assert.match(say("PS /home/student> pwdd\npwdd: The term 'pwdd' is not recognized as a name of a cmdlet, function\nPS /home/student> ").text, /spelling/);
  assert.match(say("[sudo] password for student: ").text, /not on your list/);
  assert.equal(say("student@target:~$ sleep 9\n").tone, "busy");
  assert.match(say("student@target:~$ cat\n", false, 6000).text, /press Stop/);
  assert.match(say("  GNU nano 7.2\n", true).text, /Control\+X/);
});

test("the examples of a lesson can be sent to the terminal, and nothing else", () => {
  const [step] = readLesson("## One\n```run\nls -l\n```\n```\nada@target:~$ cat a.txt\nhi\n```\n```\n<b>x</b>\n```\n"), html = step.blocks[0].html;
  assert.deepEqual([...html.matchAll(/data-cmd="([^"]*)"/g)].map((m) => m[1]), ["ls -l", "cat a.txt"]);
  assert.ok(html.includes("&lt;b&gt;"));
});

test("every key of a room is generated by its machine", () => {
  for (const r of loadRooms().filter((x) => x.machine)) {
    const setup = r.machine.targets.map((m) => path.join(lab.ROOT, "images", m.image, "setup.sh")).filter(fs.existsSync).map((f) => fs.readFileSync(f, "utf8")).join("\n");
    for (const t of r.tasks.filter((x) => x.key)) assert.match(setup, new RegExp(`lab-(flag|answer) ${t.key}\\b`), `${r.id}/${t.key}`);
  }
});

test("the tool of the detection rules is the same in the rooms that use it", () => {
  const [first, ...others] = ["sigma-1", "gate-4", "case-1"].map((n) => fs.readFileSync(path.join(import.meta.dirname, "../images", n, "sigma-try"), "utf8"));
  for (const other of others) assert.equal(other, first);
});

test("the small engine of SPL and KQL is the same in the rooms that use it", () => {
  const [a, b] = ["siem-2", "mock-2"].map((n) => fs.readFileSync(path.join(import.meta.dirname, "../images", n, "ask.py"), "utf8"));
  assert.equal(b, a);
});

test("KQL is the same in the rooms that use it", () => {
  const images = path.join(import.meta.dirname, "../images");
  const [first, ...others] = fs.readdirSync(images).map((n) => path.join(images, n, "kql.py")).filter(fs.existsSync).map((f) => fs.readFileSync(f, "utf8"));
  assert.ok(others.length);
  for (const other of others) assert.equal(other, first);
});

test("the catalog and the built rooms agree", () => {
  const ids = catalog().rooms.map((r) => r.id);
  for (const d of fs.readdirSync(path.join(lab.ROOT, "rooms"), { withFileTypes: true })) if (d.isDirectory() && !d.name.startsWith(".")) assert.ok(ids.includes(d.name), d.name);
});

test("every point of a certification leads to rooms that exist", () => {
  const ids = new Set([...catalog().rooms.map((r) => r.id), ...outside().map((b) => b.id)]);
  assert.equal(new Set(certs.map((c) => c.id)).size, certs.length);
  for (const c of certs) {
    assert.match(c.url, /^https:/);
    assert.ok(c.name && c.by && c.format && c.besides && c.points.length > 4, c.id);
    for (const [title, rooms] of c.points) for (const r of rooms.split(" ")) assert.ok(ids.has(r), `${c.id}, ${title}: there is no room ${r}`);
  }
});

test("the exercises of other platforms are listed once, each one after a room", async () => {
  const blocks = outside(), items = blocks.flatMap((b) => b.items), ids = new Set(catalog().rooms.map((r) => r.id));
  assert.ok(items.length > 50);
  assert.equal(new Set(items.map((i) => i.url)).size, items.length);
  for (const b of blocks) assert.ok(ids.has(b.after) && b.title && b.items.length, b.id);
  for (const i of items) assert.ok(i.by && i.price && i.title, i.url);
  const { blocks: written } = JSON.parse(fs.readFileSync(path.join(import.meta.dirname, "../rooms/practice.json"), "utf8"));
  assert.equal(written.length, blocks.filter((b) => b.id.startsWith("out-")).length, "a block comes after a room that does not exist");
});

test("the script that solves a room answers all its questions", () => {
  for (const r of loadRooms()) {
    const read = (f) => (fs.existsSync(path.join(r.dir, f)) ? fs.readFileSync(path.join(r.dir, f), "utf8") : ""), all = read("solve.sh") + read("solve-target.sh");
    if (all) for (const t of r.tasks) if (t.answers || t.key) assert.ok(all.includes(`${t.id}=`), `${r.id}: solve.sh says nothing about ${t.id}`);
  }
});

test("the short route of a certification leaves nothing without explanation", () => {
  const rooms = loadRooms(), all = JSON.parse(fs.readFileSync(path.join(import.meta.dirname, "../rooms/certs.json"), "utf8")), base = all.base.split(" "), known = recaps();
  const byId = new Map(rooms.map((r) => [r.id, r]));
  const before = (r, seen = new Set()) => { for (const n of r.needs) if (byId.has(n) && !seen.has(n)) { before(byId.get(n), seen); seen.add(n); } return seen; };
  rooms.forEach((r, i) => r.needs.forEach((n) => assert.ok(rooms.findIndex((x) => x.id === n) < i, `${r.id} comes in the map before ${n}, and needs it`)));
  for (const c of all.groups.flatMap((g) => g.certs)) {
    const way = shortRoute(rooms, c, base);
    // The one rule again, as if the other rooms did not exist. The last one is not real: it only says which words are commands.
    const only = way.rooms.map((id) => { const r = byId.get(id); return { ...r, needs: [...before(r)].filter((n) => way.rooms.includes(n)), commands: [...r.commands, ...(way.cards[id] ?? [])] }; });
    const names = { id: "names", needs: [], commands: rooms.flatMap((r) => r.commands), tasks: [], text: "" };
    assert.deepEqual(untaught([...only, names], (r) => [...taskTexts(r), ["lesson", typed(r.text)]]), [], c.name);
    for (const [id, cards] of Object.entries(way.cards)) assert.ok(cards.length <= 6, `${c.name}: ${id} needs ${cards.length} cards`);
    // A mistake in the timed test sends the student to a room. It has to be one of the route.
    const bank = path.join(import.meta.dirname, `../exams/${c.id}.json`);
    if (fs.existsSync(bank)) assert.deepEqual([...new Set(JSON.parse(fs.readFileSync(bank, "utf8")).questions.map((q) => q[1]))].filter((id) => !way.rooms.includes(id)), [], `${c.name}: questions of rooms that are not in its route`);
    if (c.id === "secplus") assert.ok(way.hours <= 160, `Security+ takes ${way.hours} hours`);
  }
  assert.deepEqual(Object.keys(known), rooms.map((r) => r.id));
  for (const [id, text] of Object.entries(known)) { const n = text.split(/\s+/).length; assert.ok(n >= 20 && n <= 60, `${id}: a reminder of ${n} words`); }
});

test("the timed tests: good banks, no answers in the browser, and a clock that closes them", () => {
  const ids = new Set(catalog().rooms.map((r) => r.id)), dir = path.join(import.meta.dirname, "../exams"), t0 = 1e12;
  for (const f of fs.readdirSync(dir)) {
    const bank = JSON.parse(fs.readFileSync(path.join(dir, f), "utf8")), id = f.replace(".json", ""), all = bank.domains.reduce((a, d) => a + d[2], 0), do_ = (b, t) => timedTest(id, b, t);
    assert.ok(certs.some((c) => c.id === id) && bank.by && bank.title, f);
    assert.equal(new Set(bank.questions.map((q) => q[2])).size, bank.questions.length);
    for (const q of bank.questions) { assert.equal(q.length, 8, q[2]); assert.ok(ids.has(q[1]), q[1]); assert.equal(new Set(q.slice(3, 7)).size, 4, q[2]); }
    for (const [n, , count] of bank.domains) assert.ok(bank.questions.filter((q) => q[0].startsWith(`${n}.`)).length > count, `${f} ${n}`);
    // Whoever always chooses the longest option must not get more than by chance: 25 %, with some margin.
    const longest = bank.questions.filter((q) => q.slice(4, 7).every((o) => o.length < q[3].length)).length;
    assert.ok(longest <= bank.questions.length * 0.3, `${f}: the right answer is the longest one in ${longest} of ${bank.questions.length}`);
    const right = new Map(bank.questions.map((q) => [q[2], q[3]])), good = Math.round(all * 0.7);
    let t = do_({ do: "start" }, t0);
    assert.equal(t.running.items.length, all);
    assert.ok(!JSON.stringify(t.running).includes('"why"') && !("order" in t.running.items[0]));
    const first = t.running.items.map((i) => i.ask);
    t.running.items.forEach((i, n) => n < good && do_({ do: "answer", n, chosen: i.options.indexOf(right.get(i.ask)) }, t0 + 1000));
    assert.ok(do_({ do: "answer", n: 200, chosen: 1 }, t0 + 1000).error);
    t = do_({ do: "answer", n: all - 1, chosen: 0 }, t0 + (bank.minutes + 1) * 60_000);
    assert.equal(t.running, null, "the time is over");
    assert.deepEqual([t.last.right, t.last.total, t.last.minutes, t.last.left, t.last.wrong.length], [good, all, bank.minutes, 0, all - good]);
    t = do_({ do: "start" }, t0 + 1e8);
    const again = t.running.items.filter((i) => first.includes(i.ask)).length;
    assert.ok(again <= Math.max(0, 2 * all - bank.questions.length) + bank.domains.length, "the second one brings the questions that were not seen");
    do_({ do: "finish" }, t0 + 1e8 + 1);
  }
  assert.ok(timedTest("../exercises").error && timedTest("nothing").error);
});

test("ready or not: two new tests with margin, the exercises, the time and a test of somebody else", () => {
  const bank = { minutes: 90, domains: [["1", "One", 5], ["2", "Two", 5]] }, r = (a, b, fresh = 10, left = 30) => ({ right: a + b, total: 100, left, fresh: [0, fresh * 10], domains: { 1: [a, 50], 2: [b, 50] } });
  const all = (past, practicals = [{ last: 90 }], outside = true, goal) => ready(bank, { past, outside }, practicals, goal).map((x) => x.ok);
  assert.ok(all([r(46, 46), r(45, 47)]).every(Boolean));
  assert.ok(ready(bank, { past: [] }, []).every((x) => !x.ok), "nothing done, nothing ready");
  assert.equal(all([r(50, 50), r(50, 30)])[0], false, "both of them, and not the mean");
  assert.equal(all([r(46, 46), r(46, 46, 3)])[1], false, "repeated questions do not count");
  assert.deepEqual(all([r(50, 40), r(50, 39)]).slice(0, 3), [false, true, false], "a weak part");
  assert.equal(all([r(46, 46), r(46, 46)], [{ last: 100 }, { last: null }])[3], false, "all the exercises");
  assert.equal(all([r(46, 46), r(46, 46, 10, 9)])[4], false, "in a hurry");
  assert.equal(all([r(46, 46), r(46, 46)], undefined, false)[5], false);
  assert.ok(!all([r(46, 46), r(46, 46)], undefined, true, GOALS.top).every(Boolean), "a very high mark asks for more");
});

test("the scripts of the page share one space, so no name is used twice", () => {
  const names = ["coach", "exams", "start", "app"].flatMap((f) => [...fs.readFileSync(path.join(import.meta.dirname, `../public/${f}.js`), "utf8").matchAll(/^(?:async )?(?:function|const|let|class) (\w+)/gm)].map((m) => m[1]));
  assert.deepEqual(names.filter((n, i) => names.indexOf(n) !== i), []);
});

test("the first questions: every combination leads to a certification that exists", async () => {
  const { QUESTIONS, REASONS, LADDERS, fits } = vm.runInNewContext(fs.readFileSync(path.join(import.meta.dirname, "../public/start.js"), "utf8") + ";({ QUESTIONS, REASONS, LADDERS, fits })");
  const ids = JSON.parse(fs.readFileSync(path.join(import.meta.dirname, "../rooms/certs.json"), "utf8")).groups.flatMap((g) => g.certs.map((c) => c.id));
  assert.equal(LADDERS.length, QUESTIONS[2].options.length);
  const seen = new Set();
  const all = QUESTIONS.reduce((sets, q) => sets.flatMap((s) => q.options.map((_, i) => [...s, i])), [[]]);
  for (const a of all) {
    const { list } = fits(a);
    assert.ok(list.length > 0 && list.length < 4 && new Set(list).size === list.length, a.join());
    for (const id of list) { assert.ok(ids.includes(id) && REASONS[id], id); seen.add(id); }
    if (a[0] < 2) assert.ok(!["cwee", "oswe", "oscp", "cdsa", "awssec"].includes(list[0]), `too hard to begin with: ${a} ${list[0]}`);
  }
  assert.deepEqual([...seen].sort(), Object.keys(REASONS).sort(), "each reason is used");
  const send = (answers) => call("POST", "/api/start", { headers: { origin: "http://localhost:5180" }, body: { answers } });
  for (const bad of [null, [1], [0, 0, 0, 0, 0, 9], "x", { a: 1 }]) assert.equal((await send(bad)).code, 400);
  assert.equal((await send([0, 1, 5, 2, 1, 1])).code, 200);
  assert.deepEqual(JSON.parse((await call("GET", "/api/state")).text).start, [0, 1, 5, 2, 1, 1]);
});

test("what you missed comes back after 1, 3 and 10 days", () => {
  const DAY = 86_400_000, t0 = 2e12, dir = path.join(import.meta.dirname, "../exams"), key = new Map(fs.readdirSync(dir).flatMap((f) => JSON.parse(fs.readFileSync(path.join(dir, f), "utf8")).questions.map((q) => [q[2], q[3]])));
  timedTest("secplus", { do: "start" }, t0); timedTest("secplus", { do: "finish" }, t0 + 1);
  let m = missedCards(undefined, t0 + 2 * DAY), c = m.card;
  assert.ok(m.left >= 90 && c.options.length === 4 && !("why" in c));
  const say = (answer, t) => missedCards({ test: c.test, id: c.id, answer }, t), due = (t) => { let k = 0; for (let x = missedCards(undefined, t); x.card && k < 2000; k++) { if (x.card.id === c.id) return true; missedCards({ test: x.card.test, id: x.card.id, answer: key.get(x.card.ask) }, t); x = missedCards(undefined, t); } return false; };
  assert.deepEqual([say("nonsense", t0 + 2 * DAY).ok, say(key.get(c.ask), t0 + 3 * DAY).ok], [false, true]);
  assert.equal(due(t0 + 5 * DAY), false, "not before three days"); assert.equal(due(t0 + 6 * DAY + 1), true);
  say(key.get(c.ask), t0 + 7 * DAY); say(key.get(c.ask), t0 + 18 * DAY);
  assert.equal(say("x", t0 + 90 * DAY).error, "unknown question", "right three times: it does not come back");
});

test("the practical exercises: well made, marked by parts, and without the answers in the browser", () => {
  const list = JSON.parse(fs.readFileSync(path.join(import.meta.dirname, "../rooms/exercises.json"), "utf8")).exercises, ids = new Set(catalog().rooms.map((r) => r.id));
  assert.equal(new Set(list.map((x) => x.id)).size, list.length);
  for (const x of list) {
    assert.deepEqual(practical.problems(x), []);
    assert.ok(ids.has(x.room), `${x.id}: ${x.room}`);
    for (const [c, point] of Object.entries(x.certs)) assert.ok(certs.some((k) => k.id === c) && point, `${x.id}: ${c}`);
    const seen = exercise(x.id);
    assert.ok(!("why" in seen) && !("right" in seen) && exercise(x.id, { do: "solution" }).error, x.id);
    const half = x.form === "lines" ? x.right.slice(0, 1) : practical.rights(x).map((r, i) => (i ? r : "nothing"));
    const s = exercise(x.id, { do: "check", answer: half }).score;
    assert.ok(s > 0 && s < 100 && exercise(x.id, { do: "solution" }).why, `${x.id}: a part that is right gives a part of the points`);
    if (x.form === "lines") assert.ok(practical.mark(x, x.lines.map((_, i) => i + 1)).score <= 34, `${x.id}: pointing at every line`);
  }
  for (const c of ["secplus"]) for (const form of practical.FORMS) assert.ok(list.some((x) => x.certs[c] && x.form === form), `${c}: ${form}`);
  assert.ok(exercise("nothing").error);
});

test("other websites cannot use the lab", async () => {
  assert.equal((await call("GET", "/api/state", { headers: { host: "evil.example" } })).code, 403);
  assert.equal((await post("rules", "answer", { task: "cia", answer: "availability" }, { origin: "https://evil.example" })).code, 403);
  assert.equal((await post("rules", "answer", { task: "cia", answer: "availability" }, { origin: undefined })).code, 403);
  assert.equal((await call("PUT", "/api/state", {})).code, 403);
  const ws = (host, origin, url = "/term?room=shell-1") => terminalAllowed({ url, headers: { host, origin } });
  assert.equal(ws("localhost:5180", "http://localhost:5180"), true);
  assert.equal(ws("localhost:5180", "http://127.0.0.1:8088"), false, "not even the vulnerable website");
  assert.equal(ws("evil.example", "http://localhost:5180"), false);
  assert.equal(ws("localhost:5180", undefined), false);
});

test("only the listed files are served", async () => {
  assert.equal((await call("GET", "/")).code, 200);
  for (const u of ["/server.js", "/../server.js", "/progress.json", "/%2e%2e/progress.json", "/constructor", "/api/room/../../x", "/api/room/rules/constructor"])
    assert.equal((await call("GET", u)).code, 404, u);
  assert.equal((await post("rules", "constructor")).code, 404);
});

test("answers never leave the server before they are earned", async () => {
  const text = (await call("GET", "/api/room/shell-1")).text;
  for (const t of loadRooms().find((r) => r.id === "shell-1").tasks) if (t.solution) assert.ok(!text.includes(JSON.stringify(t.solution).slice(1, 40)), t.id);
  assert.ok(!text.includes('"answers"') && !text.includes('"key"'));
  Object.assign(machine, { room: "shell-1", status: "on", answers: { hidden: "FLAG{secret}" } });
  assert.ok(!(await call("GET", "/api/state")).text.includes("FLAG{secret}"));
  assert.ok(!(await call("GET", "/api/room/shell-1")).text.includes("FLAG{secret}"));
});

test("answering, hints and points", async () => {
  Object.assign(machine, { room: null, status: "off", answers: {} });
  assert.match((await post("shell-1", "answer", { task: "hidden", answer: "x" })).json().error, /Start the machine/);
  Object.assign(machine, { room: "shell-1", status: "on", answers: { hidden: "FLAG{secret}" } });
  assert.equal((await post("shell-1", "answer", { task: "hidden", answer: "" })).json().correct, false);
  assert.equal((await post("shell-1", "answer", { task: "grep", answer: "undefined" })).json().correct, false, "a missing key is never right");
  await post("shell-1", "hint", { task: "hidden" });
  let t = (await call("GET", "/api/room/shell-1")).json().tasks.hidden;
  assert.equal(t.hints.length, 1);
  assert.equal(t.solution, undefined);
  assert.equal((await post("shell-1", "answer", { task: "hidden", answer: "  flag{secret} " })).json().correct, true);
  t = (await call("GET", "/api/room/shell-1")).json().tasks.hidden;
  assert.equal(t.earned, 8);
  assert.ok(t.solution);
});

test("finishing a room, its review and the notebook", async () => {
  assert.match((await post("rules", "review")).json().error, /Finish/);
  for (const [task, answer] of [["permission", "b"], ["scope", "C"], ["cia", "Availability"]]) assert.equal((await post("rules", "answer", { task, answer })).json().correct, true);
  assert.match((await post("rules", "explain", { task: "own-words", text: "short" })).json().error, /sentence/);
  await post("rules", "explain", { task: "own-words", text: "Because fixing it proves that I understood the cause." });
  await post("rules", "note", { note: "Ask first." });
  await post("rules", "read", { step: 0 });
  assert.deepEqual((await call("GET", "/api/room/rules")).json().read, [0]);
  assert.match((await post("rules", "read", { step: 99 })).json().error, /unknown/);
  const r = (await call("GET", "/api/state")).json().rooms.find((x) => x.id === "rules");
  assert.equal(r.level, "seen");
  assert.ok(r.due);
  const book = (await call("GET", "/api/notebook")).text;
  assert.ok(book.includes("Ask first.") && book.includes("I understood the cause"));
  assert.equal((await post("rules", "answer", { task: "cia", answer: "x", review: true })).code, 400);
  await post("rules", "review");
  assert.match((await post("rules", "hint", { task: "cia", review: true })).json().error, /no hints/);
  for (const [task, answer] of [["permission", "b"], ["scope", "c"], ["cia", "availability"]]) await post("rules", "answer", { task, answer, review: true });
  assert.equal((await call("GET", "/api/state")).json().rooms.find((x) => x.id === "rules").level, "solo");
  assert.ok(JSON.parse(fs.readFileSync(process.env.CYBERLAB_PROGRESS, "utf8")).rules.completedAt, "it is saved to disk");
});

test("an exercise of another platform is marked, and its notes go to the notebook", async () => {
  const url = "https://tryhackme.com/room/kenobi", send = (body) => call("POST", "/api/practice", { body });
  const one = (r) => r.json().flatMap((b) => b.items).find((i) => i.url === url);
  assert.equal(one(await call("GET", "/api/practice")).done, false);
  assert.equal(one(await send({ url, done: true, note: "The share had no password." })).done, true);
  assert.equal(one(await send({ url, done: true })).note, "The share had no password.", "to mark it again does not delete the notes");
  assert.ok((await call("GET", "/api/notebook")).text.includes("The share had no password."));
  assert.equal(one(await send({ url, done: false })).done, false);
  assert.equal((await send({ url: "https://evil.example/", done: true })).code, 404);
});

test("review dates: 2, 7 and 30 days, and 2 again after a failure", () => {
  const p = { completedAt: "2027-01-01T10:00:00.000Z", tasks: {}, reviews: [] }, day = () => prog.dueAt(p)?.slice(0, 10);
  assert.equal(day(), "2027-01-03");
  p.reviews.push({ at: "2027-01-03T10:00:00.000Z", ok: true }); assert.equal(day(), "2027-01-10");
  p.reviews.push({ at: "2027-01-10T10:00:00.000Z", ok: false }); assert.equal(day(), "2027-01-12");
  p.reviews.push({ at: "2027-01-12T10:00:00.000Z", ok: true }); assert.equal(day(), "2027-02-11");
  p.reviews.push({ at: "2027-02-11T10:00:00.000Z", ok: true }); assert.equal(day(), undefined);
  assert.equal(prog.level(p), "solid");
});

test("machines are isolated by construction", () => {
  const net = lab.networkArgs("front").join(" "), run = lab.runArgs({ name: "target", image: "base", ips: { front: 10 } });
  assert.ok(net.includes("--internal") && net.includes("gateway_mode_ipv4=isolated"));
  for (const no of ["--privileged", "-v", "--volume", "--mount", "-p", "--cap-add"]) assert.ok(!run.includes(no), no);
  assert.ok(run.includes("--memory") && run.includes("--pids-limit"));
  const wall = lab.runArgs({ name: "target", image: "base", ips: { front: 10 }, firewall: true });
  assert.deepEqual(wall.filter((x) => !run.includes(x)), ["--cap-add", "NET_ADMIN"]);
  const trace = lab.runArgs({ name: "target", image: "base", ips: { front: 10 }, trace: true });
  assert.deepEqual(trace.filter((x) => !run.includes(x)), ["--cap-add", "SYS_PTRACE"]);
});

test("the README says how many rooms are ready", () => {
  const readme = fs.readFileSync(path.join(import.meta.dirname, "../README.md"), "utf8"), ready = new Set(loadRooms().map((r) => r.id));
  const { stages, rooms } = JSON.parse(fs.readFileSync(path.join(import.meta.dirname, "../rooms/catalog.json"), "utf8"));
  const count = stages.map((s) => rooms.filter((r) => r.stage === s.n)).map((all) => `${all.filter((r) => ready.has(r.id)).length} of ${all.length}`);
  assert.deepEqual([...readme.matchAll(/\| (\d+ of \d+) \|/g)].map((m) => m[1]), count);
  const hours = rooms.filter((r) => ready.has(r.id)).reduce((sum, r) => sum + r.hours, 0), said = Number(readme.match(/about (\d+) hours/)[1]);
  assert.ok(Math.abs(said - hours) < 3, `the README says ${said} hours and the map says ${hours}`);
});
