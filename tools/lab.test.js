// Tests that need no Docker and no open port: they call the server's own handler.
import { program, script, solution } from "./examples.js";
import test from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import vm from "node:vm";
import { Readable } from "node:stream";

process.env.CYBERLAB_PROGRESS = path.join(fs.mkdtempSync(path.join(os.tmpdir(), "cyberlab-")), "progress.json");
const { timedTest, handle, machine, terminalAllowed } = await import("../server.js");
const { loadRooms, catalog, outside, kind, shape, readLesson, recaps } = await import("../content.js");
const { shortRoute } = await import("../route.js");
const prog = await import("../progress.js");
const lab = await import("../lab.js");
const { untaught, taskTexts, typed, parse } = await import("./taught.js");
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
      if (t.check) assert.ok([t.check].flat().every((c) => fs.existsSync(path.join(r.dir, c.script))) && ["fix.sh", "fix-attackbox.sh"].some((f) => fs.existsSync(path.join(r.dir, f))));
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

test("the catalog and the built rooms agree", () => {
  const ids = catalog().rooms.map((r) => r.id);
  for (const d of fs.readdirSync(path.join(lab.ROOT, "rooms"), { withFileTypes: true })) if (d.isDirectory() && !d.name.startsWith(".")) assert.ok(ids.includes(d.name), d.name);
});

test("every point of a certification leads to rooms that exist", () => {
  const certs = JSON.parse(fs.readFileSync(path.join(import.meta.dirname, "../rooms/certs.json"), "utf8")).groups.flatMap((g) => g.certs);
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
    if (c.id === "secplus") assert.ok(way.hours <= 140, `Security+ takes ${way.hours} hours`);
  }
  assert.deepEqual(Object.keys(known), rooms.map((r) => r.id));
  for (const [id, text] of Object.entries(known)) { const n = text.split(/\s+/).length; assert.ok(n >= 20 && n <= 60, `${id}: a reminder of ${n} words`); }
});

test("the timed test: a good bank, no answers in the browser, and a clock that closes it", () => {
  const bank = JSON.parse(fs.readFileSync(path.join(import.meta.dirname, "../rooms/exam-1/test.json"), "utf8")), ids = new Set(catalog().rooms.map((r) => r.id));
  assert.equal(new Set(bank.questions.map((q) => q[2])).size, bank.questions.length);
  for (const q of bank.questions) { assert.equal(q.length, 8, q[2]); assert.ok(ids.has(q[1]), q[1]); assert.equal(new Set(q.slice(3, 7)).size, 4, q[2]); }
  for (const [n, , count] of bank.domains) assert.ok(bank.questions.filter((q) => q[0].startsWith(n)).length > count, n);
  const right = new Map(bank.questions.map((q) => [q[2], q[3]])), t0 = 1e12;
  let t = timedTest({ do: "start" }, t0);
  assert.equal(t.running.items.length, 90);
  assert.ok(!JSON.stringify(t.running).includes('"why"') && !("order" in t.running.items[0]));
  const first = t.running.items.map((i) => i.ask);
  t.running.items.forEach((i, n) => n < 60 && timedTest({ do: "answer", n, chosen: i.options.indexOf(right.get(i.ask)) }, t0 + 1000));
  assert.ok(timedTest({ do: "answer", n: 200, chosen: 1 }, t0 + 1000).error);
  t = timedTest({ do: "answer", n: 61, chosen: 0 }, t0 + 91 * 60_000);
  assert.equal(t.running, null, "the time is over");
  assert.deepEqual([t.last.right, t.last.total, t.last.minutes, t.last.wrong.length], [60, 90, 90, 30]);
  t = timedTest({ do: "start" }, t0 + 1e8);
  assert.ok(t.running.items.filter((i) => !first.includes(i.ask)).length >= 60, "the second one brings the questions that were not seen");
  timedTest({ do: "finish" }, t0 + 1e8 + 1);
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
