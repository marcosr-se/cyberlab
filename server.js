import http from "node:http";
import fs from "node:fs";
import path from "node:path";
import { WebSocketServer } from "ws";
import * as lab from "./lab.js";
import * as prog from "./progress.js";
import * as exam from "./exam.js";
import * as practical from "./practical.js";
import { catalog, loadRooms, outside, publicTask, isCorrect, kind, recaps, reminder, md } from "./content.js";
import { shortRoute } from "./route.js";

const PORT = Number(process.env.PORT || 5180);
const ORIGINS = [`http://localhost:${PORT}`, `http://127.0.0.1:${PORT}`];
const HOSTS = ORIGINS.map((o) => o.slice(7));
const PROGRESS = process.env.CYBERLAB_PROGRESS || path.join(lab.ROOT, "progress.json");
const JS = "text/javascript", CSS = "text/css", FONT = "font/ttf", PNG = "image/png";
const FILES = {
  "/": ["public/index.html", "text/html"], "/app.js": ["public/app.js", JS], "/style.css": ["public/style.css", CSS],
  "/xterm.js": ["node_modules/@xterm/xterm/lib/xterm.js", JS], "/xterm.css": ["node_modules/@xterm/xterm/css/xterm.css", CSS],
  "/fit.js": ["node_modules/@xterm/addon-fit/lib/addon-fit.js", JS], "/coach.js": ["public/coach.js", JS], "/exams.js": ["public/exams.js", JS], "/start.js": ["public/start.js", JS],
  "/mono.ttf": ["public/fonts/JetBrainsMono-Regular.ttf", FONT], "/mono-bold.ttf": ["public/fonts/JetBrainsMono-Bold.ttf", FONT],
  "/mono-extra.ttf": ["public/fonts/JetBrainsMono-ExtraBold.ttf", FONT], "/serif.ttf": ["public/fonts/InstrumentSerif-Regular.ttf", FONT],
  "/inter.ttf": ["public/fonts/Inter.ttf", FONT], "/favicon.png": ["public/favicon.png", PNG],
};
const HEADERS = { "Cache-Control": "no-store", "X-Content-Type-Options": "nosniff", "Referrer-Policy": "no-referrer",
  "Content-Security-Policy": `default-src 'self'; connect-src 'self' ws://localhost:${PORT} ws://127.0.0.1:${PORT}; style-src 'self' 'unsafe-inline'; img-src 'self' data:; frame-ancestors 'none'; base-uri 'none'; form-action 'none'` };

const progress = fs.existsSync(PROGRESS) ? JSON.parse(fs.readFileSync(PROGRESS, "utf8")) : {};
function save() {
  fs.writeFileSync(PROGRESS + ".tmp", JSON.stringify(progress, null, 2));
  fs.renameSync(PROGRESS + ".tmp", PROGRESS);
}
const of = (room) => prog.roomProgress(progress, room.id);

// One room at a time. status: off | starting | on | error
const OFF = { room: null, status: "off", line: "", error: "", answers: {} };
export const machine = { ...OFF };

function start(room) {
  Object.assign(machine, OFF, { room: room.id, status: "starting", line: "Checking Docker…" });
  (async () => {
    const docker = await lab.dockerReady();
    if (!docker) throw new Error("Docker is not running. Open Docker Desktop, wait until it is ready and try again.");
    if (docker.error) throw new Error(docker.error);
    machine.answers = await lab.startRoom(room, (l) => { machine.line = l.slice(0, 160); });
    machine.status = "on";
  })().catch((e) => Object.assign(machine, { status: "error", error: e.message }));
}
const isOn = (room) => machine.room === room.id && machine.status === "on";
const unlocked = (room, t) => !t.after || !!of(room).tasks[t.after]?.done;

const actions = {
  start({ room }) {
    if (!room.machine) return { error: "This room has no machine." };
    if (machine.status === "starting") return { error: "A machine is already starting." };
    start(room);
    return { ok: true };
  },
  async stop() {
    if (machine.status === "starting") return { error: "Wait until the machine has finished starting." };
    await lab.stopAll();
    Object.assign(machine, OFF);
    return { ok: true };
  },
  note({ room, body }) { of(room).note = String(body.note ?? "").slice(0, 50_000); save(); return { ok: true }; },
  // A step without questions is finished when you say so.
  read({ room, body }) {
    const p = of(room), step = Number(body.step);
    if (!room.steps[step]) return { error: "unknown step" };
    p.read = [...new Set([...(p.read ?? []), step])]; save();
    return { ok: true };
  },
  review({ room }) {
    if (!of(room).completedAt) return { error: "Finish the room first." };
    prog.startReview(of(room)); save();
    return { ok: true };
  },
};
const taskActions = {
  answer({ room, task, body, review }) {
    if (kind(task) !== "answer") return { error: "This task is not a question." };
    if (task.key && !isOn(room)) return { error: "Start the machine first: this answer changes every time." };
    if (!isCorrect(task, body.answer, machine.answers)) return { correct: false };
    prog.finish(of(room), room, task, { review });
    return { correct: true };
  },
  explain({ room, task, body, review }) {
    const text = String(body.text ?? "").trim().slice(0, 5000);
    if (kind(task) !== "explain") return { error: "This task needs no explanation." };
    if (text.length < 20) return { error: "Write at least one full sentence, in your own words." };
    prog.finish(of(room), room, task, { review, text });
    return { correct: true };
  },
  hint({ room, task, review }) {
    if (review) return { error: "There are no hints in a review." };
    prog.useHint(of(room), task, false);
    return { ok: true };
  },
  reveal({ room, task, review }) { prog.finish(of(room), room, task, { review, revealed: true }); return { ok: true }; },
  async check({ room, task, review }) {
    if (!task.check) return { error: "This task has no check." };
    if (!isOn(room)) return { error: "Start the machine first." };
    const r = await lab.runCheck(room, task.check);
    if (r.code === 0) prog.finish(of(room), room, task, { review });
    return { correct: r.code === 0, message: (r.out.trim() || r.err.trim()).slice(-500) };
  },
};

// The certification that you prepare. With it, the map shows only the rooms of its short route.
const ROUTE = "route"; // no room can have this name
const START = "start"; // the answers of the first visit, or "skipped"
const certs = () => JSON.parse(fs.readFileSync(path.join(lab.ROOT, "rooms/certs.json"), "utf8"));
const routes = {}; // they are worked out once, because the rooms do not change while the lab is open
function routeOf(id) {
  const all = certs(), cert = all.groups.flatMap((g) => g.certs).find((c) => c.id === id);
  return cert && (routes[id] ??= { id, name: cert.name, ...shortRoute(loadRooms(), cert, all.base.split(" ")) });
}
const following = () => (progress[ROUTE] ? routeOf(progress[ROUTE]) : null) ?? null;

function state() {
  const { stages, rooms: all } = catalog(), built = new Map(loadRooms().map((r) => [r.id, r]));
  const rooms = all.map((c) => {
    const r = built.get(c.id), p = progress[c.id], tasks = r?.tasks ?? [], finished = (t) => !!p?.tasks[t.id]?.done;
    const sides = Object.groupBy(tasks, (t) => t.side ?? "learn");
    return { id: c.id, stage: c.stage, title: c.title, about: r?.about ?? "", hours: c.hours, mode: c.mode, needs: c.needs, topic: c.topics[0], ready: !!r,
      track: ["learn", "attack", "fix", "detect"].filter((s) => sides[s]).map((s) => [s, sides[s]]).map(([side, list]) => [side, list.filter(finished).length, list.length]),
      total: tasks.length, done: tasks.filter(finished).length,
      points: tasks.reduce((a, t) => a + t.points, 0), earned: tasks.reduce((a, t) => a + (p?.tasks[t.id]?.earned ?? 0), 0),
      level: prog.level(p), due: r && prog.reviewTasks(r).length ? prog.dueAt(p) : null, reviewing: !!p?.review, note: p?.note ?? "" };
  });
  const { answers, ...visible } = machine;
  const way = following();
  return { missed: missedNow().length, start: progress[START] ?? null, route: way && { id: way.id, name: way.name, rooms: way.rooms, hours: way.hours }, machine: visible, webPort: lab.WEB_PORT, stages: stages.map((s) => ({ n: s.n, title: s.title })), rooms };
}

function roomView(room, review) {
  const p = of(room);
  if (review && !p.review) return { error: "There is no review in progress." };
  const seen = prog.bucket(p, review), tasks = review ? prog.reviewTasks(room) : room.tasks;
  const view = { id: room.id, title: room.title, about: room.about, hours: room.hours, stage: room.stage, review, machine: !!room.machine, cards: following()?.cards[room.id] ?? [],
    exercises: exerciseList().filter((x) => x.room === room.id).map((x) => ({ id: x.id, title: x.title })),
    web: room.machine?.web ?? null, note: p.note, read: p.read ?? [],
    steps: review ? [{ title: "Without help", blocks: tasks.map((t) => ({ task: t.id })) }] : room.steps,
    terminals: (room.terminals ?? []).map((t, i) => ({ i, label: t.label, side: t.side, unlocked: unlocked(room, t) })),
    tasks: Object.fromEntries(tasks.map((t) => [t.id, publicTask(t, seen[t.id], review, isOn(room) ? machine.answers : {})])) };
  const texts = recaps(), named = new Set([...JSON.stringify(view).matchAll(/data-room=\\"([\w-]+)/g)].map((m) => m[1]));
  return { ...view, recalls: Object.fromEntries([...named].map((id) => [id, reminder(texts[id] ?? "")])) };
}

const PRACTICE = "outside practice"; // no room can have this name
const practice = () => outside().map((b) => ({ ...b, items: b.items.map((i) => ({ ...i, done: !!progress[PRACTICE]?.[i.url]?.done, note: progress[PRACTICE]?.[i.url]?.note ?? "" })) }));

// The timed tests, one for each file of exams. The clock is here, so that closing the page does not stop it.
const TEST = "timed test"; // no room can have this name
const TESTS = path.join(lab.ROOT, "exams");
if (progress[TEST]?.seen) progress[TEST] = { secplus: progress[TEST] }; // until December 2026 there was only one
const bank = (id) => (/^[a-z0-9]+$/.test(id) && fs.existsSync(path.join(TESTS, `${id}.json`)) ? JSON.parse(fs.readFileSync(path.join(TESTS, `${id}.json`), "utf8")) : null);
function testsOf(id) {
  const t = ((progress[TEST] ??= {})[id] ??= {});
  return Object.assign(t, { seen: t.seen ?? {}, running: t.running ?? null, past: t.past ?? [], last: t.last ?? null, missed: t.missed ?? {} });
}
function closeTest(t, b, now) {
  const { wrong, ...result } = exam.mark(b, t.running, now);
  for (const i of t.running.items) t.seen[i.id] = (t.seen[i.id] ?? 0) + 1;
  for (const w of wrong) exam.miss(t.missed, w.id, now);
  t.past.push(result); t.last = { ...result, wrong }; t.running = null; save();
}
export function timedTest(id, body, now = Date.now()) {
  const b = bank(id);
  if (!b) return { error: "There is no test with that name." };
  const t = testsOf(id);
  if (t.running && now >= t.running.endsAt) closeTest(t, b, now);
  if (body?.do === "start" && !t.running) { t.running = exam.begin(b, t.seen, now); save(); }
  else if (body?.do === "finish" && t.running) closeTest(t, b, now);
  else if (body?.do === "outside") { t.outside = body.done === true; save(); }
  else if (body?.do === "answer" && t.running) {
    const i = t.running.items[body.n];
    if (!i || !(body.chosen === null || [0, 1, 2, 3].includes(body.chosen))) return { error: "unknown answer" };
    i.chosen = body.chosen; i.later = body.later === true; save();
  }
  const mine = exercises().filter((x) => x.certs[id]);
  return { id, title: b.title, code: b.code, note: b.note, by: b.by, minutes: b.minutes, domains: b.domains, questions: b.questions.length, past: t.past, last: t.last, now, running: t.running && exam.view(b, t.running),
    outside: !!t.outside, ready: { pass: exam.ready(b, t, mine), top: exam.ready(b, t, mine, exam.GOALS.top) } };
}

// The questions that you missed in any test, when their day comes. Without a clock, one at a time.
const missedNow = (now = Date.now()) => Object.keys(progress[TEST] ?? {}).filter(bank).flatMap((id) => { const b = bank(id), t = testsOf(id);
  return Object.entries(t.missed).filter(([q, m]) => m.due <= now && exam.card(b, q)).map(([q]) => [id, q]); });
export function missedCards(body, now = Date.now()) {
  if (body?.test !== undefined) {
    const b = bank(String(body.test)), t = b && testsOf(body.test), r = b && t.missed[body.id] && exam.correct(b, body.id, body.answer);
    if (!r) return { error: "unknown question" };
    exam.answered(t.missed, body.id, r.ok, now); save();
    return { ...r, left: missedNow(now).length };
  }
  const list = missedNow(now), [id, q] = list[0] ?? [];
  return { left: list.length, waiting: Object.values(progress[TEST] ?? {}).reduce((a, t) => a + Object.keys(t.missed ?? {}).length, 0), card: id ? { test: id, title: bank(id).title, ...exam.card(bank(id), q) } : null };
}

// The practical exercises: how the last try went, and never the right answers before you ask for them.
const EXERCISES = "exercises"; // no room can have this name
const exerciseList = () => JSON.parse(fs.readFileSync(path.join(lab.ROOT, "rooms/exercises.json"), "utf8")).exercises;
const exercises = () => exerciseList().map((x) => ({ ...x, last: progress[EXERCISES]?.[x.id]?.last ?? null }));
export function exercise(id, body, now = Date.now()) {
  const x = exerciseList().find((e) => e.id === id);
  if (!x) return { error: "not found" };
  const box = (progress[EXERCISES] ??= {}), saved = box[id];
  if (body?.do === "check") {
    const r = practical.mark(x, body.answer);
    box[id] = { tries: (saved?.tries ?? 0) + 1, best: Math.max(saved?.best ?? 0, r.score), last: r.score, at: new Date(now).toISOString() }; save();
    const s = practical.solution(x); return { ...r, ...(r.score === 100 ? { ...s, why: md(s.why) } : {}) };
  }
  if (body?.do === "solution") { const s = practical.solution(x); return saved ? { ...s, why: md(s.why) } : { error: "Try it once first." }; }
  return { ...practical.view(x), text: md(x.text), certs: x.certs, saved: saved ?? null };
}

function notebook() {
  return loadRooms().filter((r) => progress[r.id]?.note?.trim() || r.tasks.some((t) => progress[r.id]?.tasks[t.id]?.text))
    .map((r) => {
      const said = r.tasks.filter((t) => progress[r.id].tasks[t.id]?.text)
        .map((t) => `**${t.ask}**\n\n${progress[r.id].tasks[t.id].text}`);
      return [`# ${r.title}`, progress[r.id].note.trim(), ...said].filter(Boolean).join("\n\n");
    }).concat(practice().flatMap((b) => b.items).filter((i) => i.note.trim()).map((i) => `# ${i.title}\n\n${i.url}\n\n${i.note.trim()}`)).join("\n\n---\n\n");
}

async function readBody(req) {
  let s = "";
  for await (const c of req) { s += c; if (s.length > 100_000) throw new Error("Request too large."); }
  const data = s ? JSON.parse(s) : {};
  if (typeof data !== "object" || data === null) throw new Error("Bad request.");
  return data;
}

export async function handle(req, res) {
  const send = (code, data, type) => {
    res.writeHead(code, { ...HEADERS, "Content-Type": type ? (type === FONT || type === PNG ? type : type + "; charset=utf-8") : "application/json" });
    res.end(type ? data : JSON.stringify(data));
  };
  try {
    // A hostile website must not be able to drive the lab from your browser (DNS rebinding, CSRF).
    if (!HOSTS.includes(req.headers.host)) return send(403, { error: "bad host" });
    const url = new URL(req.url, ORIGINS[0]);
    if (req.method === "GET") {
      const file = Object.hasOwn(FILES, url.pathname) && FILES[url.pathname];
      if (file) return send(200, fs.readFileSync(path.join(lab.ROOT, file[0])), file[1]);
      if (url.pathname === "/api/state") return send(200, state());
      if (url.pathname === "/api/commands") return send(200, Object.fromEntries(loadRooms().map((r) => [r.id, r.commands])));
      if (url.pathname === "/api/certs") {
        const all = certs();
        return send(200, { ...all, groups: all.groups.map((g) => ({ ...g, certs: g.certs.map((c) => { const w = routeOf(c.id); return { ...c, test: !!bank(c.id), route: { rooms: w.rooms, hours: w.hours } }; }) })) });
      }
      if (url.pathname === "/api/practice") return send(200, practice());
      if (url.pathname === "/api/missed") return send(200, missedCards());
      if (url.pathname === "/api/exercises") return send(200, exercises().map(({ id, title, form, room, certs, last }) => ({ id, title, form, room, certs, last })));
      if (url.pathname === "/api/notebook") return send(200, notebook(), "text/markdown");
    } else if (req.method !== "POST" || !ORIGINS.includes(req.headers.origin)) return send(403, { error: "bad origin" });
    const one = url.pathname.match(/^\/api\/(test|exercise|missed)(?:\/([\w-]+))?$/); // GET to look, POST to do something
    if (one) {
      const body = req.method === "POST" ? await readBody(req) : undefined;
      const r = one[1] === "test" ? timedTest(one[2] ?? "", body) : one[1] === "exercise" ? exercise(one[2] ?? "", body) : missedCards(body);
      return send(r.error ? 400 : 200, r);
    }
    if (url.pathname === "/api/route") { // follow the route of a certification, or none
      const { id } = await readBody(req);
      if (id && !routeOf(id)) return send(404, { error: "not found" });
      if (id) progress[ROUTE] = id; else delete progress[ROUTE];
      save();
      return send(200, { ok: true });
    }
    if (url.pathname === "/api/start") {
      const { answers } = await readBody(req);
      if (answers !== "skipped" && !(Array.isArray(answers) && answers.length === 6 && answers.every((a) => Number.isInteger(a) && a >= 0 && a < 6))) return send(400, { error: "bad answers" });
      progress[START] = answers;
      save();
      return send(200, { ok: true });
    }
    if (url.pathname === "/api/practice") { // an exercise of another platform: done or not, and your notes
      const { url: which, done, note } = await readBody(req), saved = (progress[PRACTICE] ??= {});
      if (!practice().some((x) => x.items.some((i) => i.url === which))) return send(404, { error: "not found" });
      saved[which] = { done: done ? saved[which]?.done || new Date().toISOString() : null, note: String(note ?? saved[which]?.note ?? "").slice(0, 20_000) };
      save();
      return send(200, practice());
    }
    const m = url.pathname.match(/^\/api\/room\/([\w-]+)(?:\/([a-z]+))?$/);
    const room = m && loadRooms().find((r) => r.id === m[1]);
    if (!room) return send(404, { error: "not found" });
    if (req.method === "GET") {
      const view = m[2] ? { error: "not found" } : roomView(room, url.searchParams.has("review"));
      return send(view.error ? 404 : 200, view);
    }
    const body = await readBody(req), review = body.review === true;
    if (Object.hasOwn(actions, m[2])) return send(200, await actions[m[2]]({ room, body }));
    if (!Object.hasOwn(taskActions, m[2] ?? "")) return send(404, { error: "not found" });
    if (review && !of(room).review) return send(400, { error: "There is no review in progress." });
    const task = (review ? prog.reviewTasks(room) : room.tasks).find((t) => t.id === body.task);
    if (!task) return send(400, { error: "unknown task" });
    const result = await taskActions[m[2]]({ room, task, body, review });
    save();
    return send(200, result);
  } catch (e) {
    if (!res.headersSent) send(500, { error: e.message });
  }
}

export function terminalAllowed(req) {
  const url = new URL(req.url, ORIGINS[0]);
  return HOSTS.includes(req.headers.host) && ORIGINS.includes(req.headers.origin) && url.pathname === "/term";
}

const size = (v, d) => Math.min(500, Math.max(2, Math.trunc(Number(v)) || d));

async function terminal(ws, q) {
  const room = loadRooms().find((r) => r.id === q.get("room")), t = room?.terminals?.[Number(q.get("t"))];
  if (!t || !isOn(room) || !unlocked(room, t)) return ws.close(4000, "machine not running");
  const waiting = [];
  let term;
  const receive = (raw) => {
    if (!term) return waiting.push(raw);
    let msg;
    try { msg = JSON.parse(raw); } catch { return; }
    if (typeof msg?.d === "string") term.stream.write(msg.d);
    else if (msg?.c) term.resize(size(msg.c, 80), size(msg.r, 24));
  };
  ws.on("message", receive);
  ws.on("error", () => {});
  try { term = await lab.openTerminal(t, size(q.get("c"), 80), size(q.get("r"), 24)); }
  catch (e) { return ws.close(4001, e.message.slice(0, 100)); }
  term.stream.on("data", (d) => ws.readyState === 1 && ws.send(d));
  term.stream.on("close", () => ws.close());
  term.stream.on("error", () => ws.close());
  ws.on("close", () => term.stream.destroy());
  if (ws.readyState !== 1) return term.stream.destroy();
  waiting.splice(0).forEach(receive);
}

export function createServer() {
  const server = http.createServer(handle), wss = new WebSocketServer({ noServer: true, maxPayload: 1 << 20 });
  server.on("upgrade", (req, socket, head) => {
    if (!terminalAllowed(req)) return socket.destroy();
    wss.handleUpgrade(req, socket, head, (ws) => terminal(ws, new URL(req.url, ORIGINS[0]).searchParams));
  });
  return server;
}

if (process.argv[1] === import.meta.filename) {
  // A machine left on by a previous run has answers we no longer know: start clean.
  if (await lab.dockerReady()) await lab.stopAll().catch((e) => console.error(e.message));
  createServer().listen(PORT, "127.0.0.1", () => console.log(`Cyberlab: http://localhost:${PORT}`));
}
