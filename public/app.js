"use strict";
const $main = document.getElementById("main"), $machine = document.getElementById("machine");
let state, room, term, socket, tab = 0, timer;

// Small DOM helper: h("p", { class: "x" }, "text", child). Text is always escaped.
function h(tag, props = {}, ...kids) {
  const e = document.createElement(tag);
  for (const [k, v] of Object.entries(props)) {
    if (k.startsWith("on")) e.addEventListener(k.slice(2), v);
    else if (k === "html") e.innerHTML = v; // only for lessons that come from our own files
    else if (v === true) e.setAttribute(k, "");
    else if (v !== false && v != null) e.setAttribute(k, v);
  }
  e.append(...kids.flat().filter((x) => x != null && x !== false));
  return e;
}

async function get(url) { const r = await fetch(url); return r.json(); }
async function post(id, action, body = {}) {
  try {
    const r = await fetch(`/api/room/${id}/${action}`, { method: "POST", body: JSON.stringify(body) });
    return await r.json();
  } catch { return { error: "The lab is not answering. Is its window still open?" }; }
}

const LEVELS = { new: "", started: "Started", seen: "Seen", solo: "Solo", solid: "Solid" };
const PARTS = { L: ["Learn", "learn"], A: ["Attack", "attack"], F: ["Fix", "fix"], D: ["Detect", "detect"], G: ["Gate", "gate"] };
const SIDES = { learn: "Learn", attack: "Attack", fix: "Fix", detect: "Detect" };
const due = () => state.rooms.filter((r) => r.reviewing || (r.due && Date.parse(r.due) <= Date.now()));

// ---- pages ----
function mapPage() {
  const waiting = due(), next = state.rooms.find((r) => r.ready && r.done < r.total);
  const card = waiting.length
    ? [`${waiting.length} ${waiting.length === 1 ? "review is" : "reviews are"} due today`, "Short, without hints, on a different machine.", "#/review", "Review"]
    : next ? [next.title, next.about, `#/room/${next.id}`, next.done ? "Continue" : "Start"]
    : ["You have finished every room that is ready", "New rooms will show up on this map.", null];
  return h("div", { class: "page" },
    h("section", { class: "next" }, h("div", {}, h("h1", {}, card[0]), h("p", {}, card[1])),
      card[2] && h("a", { class: "button primary", href: card[2] }, card[3])),
    state.stages.map((s) => {
      const rooms = state.rooms.filter((r) => r.stage === s.n), done = rooms.filter((r) => r.ready && r.done === r.total).length;
      return h("section", { class: "stage" },
        h("h2", {}, `${s.n}. ${s.title}`, h("span", {}, `${done} of ${rooms.length} rooms`)),
        h("ul", { class: "rooms" }, rooms.map((r) => h("li", {},
          h("div", {}, r.ready ? h("a", { href: `#/room/${r.id}` }, r.title) : h("span", { class: "planned" }, r.title),
            r.about && h("small", {}, r.about)),
          h("div", { class: "tags" }, [...r.mode].map((m) => h("span", { class: `tag ${PARTS[m][1]}` }, PARTS[m][0]))),
          h("div", { class: "num" }, `${r.hours} h`),
          h("div", { class: `level ${r.level}` }, !r.ready ? "Planned" : r.level === "started" ? `${r.done} of ${r.total}` : LEVELS[r.level])))));
    }));
}

function reviewPage() {
  const now = due(), later = state.rooms.filter((r) => r.due && !now.includes(r)).sort((a, b) => a.due.localeCompare(b.due));
  const start = (r) => async () => {
    const res = await post(r.id, "review");
    if (!res.error) location.hash = `#/review/${r.id}`;
  };
  const row = (r, right) => h("li", {}, h("div", {}, h("b", {}, r.title), h("small", {}, r.about)), h("span"), h("span"), right);
  return h("div", { class: "page" }, h("h1", {}, "Review"),
    h("p", { class: "planned" }, "A finished room comes back after 2, 7 and 30 days. No lesson and no hints: only you and a different machine."),
    now.length ? h("ul", { class: "rooms" }, now.map((r) => row(r, h("button", { class: "primary", onclick: start(r) }, r.reviewing ? "Continue" : "Review"))))
      : h("p", {}, "Nothing is due today."),
    later.length > 0 && h("section", { class: "stage" }, h("h2", {}, "Coming up"),
      h("ul", { class: "rooms" }, later.map((r) => row(r, h("span", { class: "level" }, new Date(r.due).toLocaleDateString("en-GB", { day: "numeric", month: "short" })))))));
}

function notebookPage() {
  const rooms = state.rooms.filter((r) => r.note.trim());
  return h("div", { class: "page" }, h("h1", {}, "Notebook"),
    h("p", {}, h("a", { class: "button", href: "/api/notebook", download: "cyberlab-notebook.md" }, "Download as Markdown")),
    rooms.length ? rooms.map((r) => h("section", {}, h("h2", {}, h("a", { href: `#/room/${r.id}` }, r.title)), h("p", { class: "said" }, r.note)))
      : h("p", { class: "planned" }, "Your notes will show up here. You write them at the end of each room."));
}

// ---- a room ----
function taskBox(t) {
  const msg = h("p", { class: "msg", role: "alert" });
  const send = async (action, body) => {
    msg.textContent = action === "check" ? t.side === "detect" ? "Checking: trying it with new cases, good and bad…" : "Checking: using it normally first, then attacking it…" : "";
    const r = await post(room.id, action, { task: t.id, review: room.review, ...body });
    if (r.error || r.correct === false) { msg.textContent = r.error ?? r.message ?? "Not that. Look at it again."; return; }
    await refreshRoom(t.id);
  };
  const submit = (action, field) => (e) => { e.preventDefault(); const f = e.target.elements[0]; send(action, field ? { [field]: f.value } : {}); };
  const label = "Your answer";
  const form = t.done ? null
    : t.kind === "check" ? h("form", { onsubmit: submit("check") }, h("button", { class: "primary" }, t.side === "detect" ? "Check my work" : "Check my fix"))
    : t.kind === "explain" ? h("form", { onsubmit: submit("explain", "text") }, h("textarea", { rows: 4, "aria-label": label }), h("button", { class: "primary" }, "Save and compare"))
    : h("form", { onsubmit: submit("answer", "answer") }, h("input", { "aria-label": label, autocomplete: "off", autocapitalize: "off", spellcheck: "false" }), h("button", { class: "primary" }, "Submit"));
  const left = t.hintsTotal - t.hints.length;
  return h("section", { class: `task${t.done ? " done" : ""}`, id: `task-${t.id}` },
    h("div", { class: "head" }, h("span", { class: t.side }, SIDES[t.side]), h("span", { class: "points" }, t.done ? `${t.earned} of ${t.points} points` : `${t.points} points`)),
    h("div", { html: t.ask }), t.text && h("p", { class: "said" }, t.text),
    t.hints.map((x) => h("div", { class: "hint", html: x })), form, msg,
    !t.done && t.kind !== "explain" && h("div", { class: "help" },
      left > 0 && h("button", { class: "quiet", onclick: () => send("hint") }, `Hint (${left} left)`),
      left === 0 && h("button", { class: "quiet", onclick: () => send("reveal") }, "Show the solution")),
    t.done && h("div", { class: "solution" }, h("b", { class: "label" }, t.kind === "explain" ? "Compare it with this one" : t.revealed ? "Solution" : "Correct"), h("div", { html: t.solution })));
}

function roomPage() {
  let saving;
  const note = h("textarea", { rows: 7, "aria-label": "Notes", oninput: (e) => {
    clearTimeout(saving); saving = setTimeout(() => post(room.id, "note", { note: e.target.value }), 600); } });
  note.value = room.note;
  return h("div", { class: `room${room.machine ? "" : " single"}` },
    h("article", { class: "lesson" }, h("h1", {}, room.review ? `Review: ${room.title}` : room.title), h("p", { class: "about" }, room.about),
      room.blocks.map((b) => (b.task ? taskBox(room.tasks[b.task]) : h("div", { html: b.html }))),
      !room.review && h("section", { class: "notes" }, h("h2", {}, "Notebook"),
        h("p", { class: "planned" }, "The idea, the step that mattered, why it worked, how it is fixed, and what confused you."), note)),
    room.machine && h("aside", { class: "side" }, h("div", { class: "bar", id: "bar" }), h("div", { id: "term" })));
}

const mine = () => state.machine.room === room?.id;

function drawSide() {
  const bar = document.getElementById("bar"), box = document.getElementById("term");
  if (!bar) return;
  const m = state.machine, on = mine() && m.status === "on";
  bar.replaceChildren(...(on ? room.terminals.map((t) => h("button", { role: "tab", "aria-selected": String(t.i === tab), disabled: !t.unlocked,
      title: t.unlocked ? null : "Finish the attack first", onclick: () => { tab = t.i; connect(); drawSide(); } }, t.label)) : []),
    h("span", { class: "grow" }),
    ...(on && room.web ? [h("a", { class: "button", href: `http://127.0.0.1:${state.webPort}/`, target: "_blank", rel: "noreferrer" }, "Open the website")] : []),
    ...(on ? [h("button", { onclick: act("start") }, "Reset"), h("button", { onclick: act("stop") }, "Stop")] : []));
  if (on) { if (!term) connect(); return; }
  disconnect();
  box.replaceChildren(h("div", { class: "empty" }, ...(mine() && m.status === "starting"
    ? [h("p", {}, "Starting the machine. The first time it has to be built, and that takes several minutes."), h("p", { class: "line" }, m.line)]
    : [mine() && m.status === "error" ? h("p", { class: "error", role: "alert" }, m.error) : h("p", {}, "This room needs its machine. Its answers change every time you start it."),
       h("button", { class: "primary", onclick: act("start") }, "Start machine")])));
}

const act = (what) => async () => {
  disconnect();
  const r = await post(room.id, what);
  await poll();
  if (r.error) document.querySelector("#term .empty")?.append(h("p", { class: "error", role: "alert" }, r.error));
};

function disconnect() {
  if (socket) { socket.onclose = null; socket.close(); }
  term?.dispose();
  socket = term = null;
}

function connect() {
  disconnect();
  const box = document.getElementById("term");
  box.replaceChildren();
  const t = (term = new Terminal({ fontFamily: "Mono, monospace", fontSize: 14, cursorBlink: true, scrollback: 5000,
    theme: { background: "#08100e", foreground: "#eef4f1", cursor: "#2bd46f", selectionBackground: "#2a5a41" } }));
  const fit = (t.fit = new FitAddon.FitAddon());
  t.loadAddon(fit);
  t.open(box);
  fit.fit();
  const ws = (socket = new WebSocket(`ws://${location.host}/term?room=${room.id}&t=${tab}&c=${t.cols}&r=${t.rows}`));
  ws.binaryType = "arraybuffer";
  const send = (m) => ws.readyState === 1 && ws.send(JSON.stringify(m));
  ws.onmessage = (e) => t.write(new Uint8Array(e.data));
  ws.onclose = () => t.write("\r\n\x1b[2m[The session has ended. Press Enter to open a new one.]\x1b[0m\r\n");
  t.onData((d) => (ws.readyState === 3 ? d === "\r" && connect() : send({ d })));
  t.onResize(({ cols, rows }) => send({ c: cols, r: rows }));
  t.focus();
}
addEventListener("resize", () => term?.fit.fit());

async function refreshRoom(focus) {
  const lesson = document.querySelector(".lesson"), top = lesson.scrollTop, before = room.terminals.filter((t) => t.unlocked).length;
  const fresh = await get(`/api/room/${room.id}${room.review ? "?review=1" : ""}`);
  if (fresh.error) { await poll(); location.hash = "#/review"; return; } // the last answer closes a review
  const old = room.tasks;
  room = { ...fresh, note: lesson.querySelector(".notes textarea")?.value ?? fresh.note };
  for (const [id, t] of Object.entries(room.tasks))
    if (id === focus || JSON.stringify(t) !== JSON.stringify(old[id])) document.getElementById(`task-${id}`).replaceWith(taskBox(t));
  lesson.scrollTop = top;
  if (room.terminals.filter((t) => t.unlocked).length !== before) drawSide();
}

// ---- navigation ----
async function route() {
  disconnect();
  room = null; tab = 0;
  state = await get("/api/state");
  const [, page, id] = location.hash.split("/");
  for (const a of document.querySelectorAll("nav a")) a.toggleAttribute("aria-current", a.getAttribute("href") === `#/${page ?? ""}`);
  if (id) {
    const r = await get(`/api/room/${encodeURIComponent(id)}${page === "review" ? "?review=1" : ""}`);
    if (r.error) { location.hash = "#/"; return; }
    room = r;
  }
  $main.replaceChildren(room ? roomPage() : page === "review" ? reviewPage() : page === "notebook" ? notebookPage() : mapPage());
  $main.scrollTop = 0;
  document.title = room ? `${room.title} · Cyberlab` : "Cyberlab";
  drawMachine(); drawSide(); schedule();
}

function drawMachine() {
  const m = state.machine, r = state.rooms.find((x) => x.id === m.room);
  $machine.replaceChildren(...(m.status === "on" || m.status === "starting"
    ? [h("span", {}, m.status === "on" ? "Machine on:" : "Starting:"), h("a", { href: `#/room/${m.room}` }, r?.title ?? m.room)] : []));
}

async function poll() {
  try {
    const before = JSON.stringify(state.machine);
    state = await get("/api/state");
    if (JSON.stringify(state.machine) !== before) { drawMachine(); drawSide(); }
  } catch { $machine.textContent = "The lab is not answering"; }
  schedule();
}
function schedule() { clearTimeout(timer); timer = setTimeout(poll, state.machine.status === "starting" ? 1000 : 8000); }

addEventListener("hashchange", route);
route();
