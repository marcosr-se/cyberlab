"use strict";
const $main = document.getElementById("main"), $machine = document.getElementById("machine"), $due = document.getElementById("due");
let whole = false, test, clock, state, commands, certs, practice, room, term, socket, tab = 0, timer, open, side = "terminal", typed = 0;

// Small DOM helper: h("p", { class: "x" }, "text", child). Text is always escaped.
function h(tag, props = {}, ...kids) {
  const e = document.createElement(tag);
  for (const [k, v] of Object.entries(props)) {
    if (k.startsWith("on")) e.addEventListener(k.slice(2), v);
    else if (k === "html") e.innerHTML = v; // only for lessons and drawings that come from our own files
    else if (v === true) e.setAttribute(k, "");
    else if (v !== false && v != null) e.setAttribute(k, v);
  }
  e.append(...kids.flat(Infinity).filter((x) => x != null && x !== false));
  return e;
}

async function get(url) { const r = await fetch(url); return r.json(); }
async function post(id, action, body = {}) {
  try {
    const r = await fetch(`/api/room/${id}/${action}`, { method: "POST", body: JSON.stringify(body) });
    return await r.json();
  } catch { return { error: "The lab is not answering. Is its window still open?" }; }
}

const LEVELS = { seen: "Done", solo: "Done without help", solid: "Solid" };
const SIDES = { learn: "Learn", attack: "Attack", fix: "Fix", detect: "Detect" };
const LETTERS = { L: "learn", A: "attack", F: "fix", D: "detect" };

const ICONS = {
  scale: '<path d="M12 4v16M7 20h10M5 7h14M5 7l-3 7a3 3 0 0 0 6 0zM19 7l-3 7a3 3 0 0 0 6 0z"/>',
  shell: '<rect x="3" y="4" width="18" height="16" rx="2.5"/><path d="m7 9 3 3-3 3M13 15h4"/>',
  lock: '<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3M12 15v2"/>',
  code: '<path d="m8 7-5 5 5 5M16 7l5 5-5 5M13.5 5l-3 14"/>',
  nodes: '<circle cx="12" cy="5" r="2.5"/><circle cx="5" cy="18" r="2.5"/><circle cx="19" cy="18" r="2.5"/><path d="M10.8 7.2 6.2 15.8M13.2 7.2l4.6 8.6M7.5 18h9"/>',
  wave: '<path d="M2 12h4l2.5-7 4 14 3-10 1.5 3H22"/>',
  globe: '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c3 3 3.5 6 3.5 9s-.5 6-3.5 9c-3-3-3.5-6-3.5-9S9 6 12 3z"/>',
  between: '<path d="M3 8h13M12 4l4 4-4 4M21 16H8M12 12l-4 4 4 4"/>',
  key: '<circle cx="8" cy="15" r="4.5"/><path d="M11.5 11.5 20 3M16 7l3 3M13.5 9.5l2 2"/>',
  window: '<rect x="3" y="4" width="18" height="16" rx="1.5"/><path d="M12 4v16M3 12h18"/>',
  ticket: '<path d="M3 9V6h18v3a3 3 0 0 0 0 6v3H3v-3a3 3 0 0 0 0-6zM14 6v2M14 11v2M14 16v2"/>',
  bell: '<path d="M6 16v-5a6 6 0 0 1 12 0v5l2 2H4zM10 21h4"/>',
  lines: '<path d="M8 6h13M8 12h13M8 18h8M3.5 6h.01M3.5 12h.01M3.5 18h.01"/>',
  layers: '<path d="m12 3 9 5-9 5-9-5zM3 12.5l9 5 9-5M3 17l9 5 9-5"/>',
  target: '<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="3"/><path d="M12 1.5v5M12 17.5v5M1.5 12h5M17.5 12h5"/>',
  wire: '<path d="M4 4v16M20 4v16M4 9h16M4 15h5l1.5-2 3 4 1.5-2h5"/>',
  mail: '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="m4 7 8 6 8-6"/>',
  glass: '<circle cx="10.5" cy="10.5" r="6.5"/><path d="m15.5 15.5 5.5 5.5"/>',
  bug: '<ellipse cx="12" cy="14" rx="5" ry="6.5"/><path d="M9 8.5a3 3 0 0 1 6 0M12 8v12M7 12 3 10M7 15H2.5M7.5 18 4 20.5M17 12l4-2M17 15h4.5M16.5 18l3.5 2.5"/>',
  disk: '<rect x="4" y="3" width="16" height="18" rx="2"/><circle cx="12" cy="10" r="4"/><path d="M12 10h.01M8 18h4"/>',
  siren: '<path d="M7 18v-6a5 5 0 0 1 10 0v6M4 21h16M4 18h16M12 2v2M4 5l1.5 1.5M20 5l-1.5 1.5"/>',
  sort: '<path d="M4 6h16M4 11h11M4 16h7M18 11v9M15 17l3 3 3-3"/>',
  secret: '<rect x="2.5" y="7" width="19" height="10" rx="2"/><path d="M7 12h.01M11 12h.01M15 12h.01M18.5 10v4"/>',
  speech: '<path d="M4 4h16v12h-9l-5 4.5V16H4zM12 7.5v3.5M12 13.3h.01"/>',
  clock: '<circle cx="12" cy="12" r="9"/><path d="M12 6.5V12l3.5 2.5"/>',
  pencil: '<path d="M4 20l1-4.5L16.5 4 20 7.5 8.5 19zM14 6.5l3.5 3.5"/>',
  pipe: '<circle cx="5" cy="12" r="2.5"/><circle cx="19" cy="12" r="2.5"/><path d="M7.5 12h2M14.5 12h2M9.5 8.5h5v7h-5z"/>',
  box: '<path d="m12 3 8 4.5v9L12 21l-8-4.5v-9zM4 7.5l8 4.5 8-4.5M12 12v9"/>',
  flag: '<path d="M5 22V3M5 4h13l-3 4.5 3 4.5H5"/>',
  cloud: '<path d="M7 19a4.5 4.5 0 0 1-.5-9 6 6 0 0 1 11.4 1.5A3.8 3.8 0 0 1 17.5 19z"/>',
  person: '<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/>',
  phone: '<rect x="6.5" y="2.5" width="11" height="19" rx="2.5"/><path d="M11 18h2"/>',
  data: '<ellipse cx="12" cy="6" rx="8" ry="3"/><path d="M4 6v12c0 1.7 3.6 3 8 3s8-1.3 8-3V6M4 12c0 1.7 3.6 3 8 3s8-1.3 8-3"/>',
  paper: '<path d="M6 3h8l4 4v14H6zM14 3v4h4M9 12h6M9 16h6"/>',
  folder: '<path d="M3 6h6l2 2.5h10V19H3z"/>',
  page: '<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M3 9h18M6 6.5h.01M8.5 6.5h.01"/>',
  up: '<path d="M4 20h5v-5h5v-5h5V5M15 5h4v4"/>',
  plan: '<rect x="3" y="4" width="7" height="6" rx="1"/><rect x="14" y="4" width="7" height="6" rx="1"/><rect x="8.5" y="15" width="7" height="6" rx="1"/><path d="M6.5 10v2.5h11V10M12 12.5V15"/>',
  shield: '<path d="m12 3 8 3v6c0 5-3.5 8-8 9.5C7.5 20 4 17 4 12V6z"/>',
  spark: '<path d="m12 3 2 7 7 2-7 2-2 7-2-7-7-2 7-2z"/>',
  check: '<path d="m5 12.5 4.5 4.5L19 7"/>',
  play: '<path d="M7 5v14l11-7z"/>',
};
const TOPICS = { law: "scale", physical: "ticket", linux: "shell", hardening: "lock", scripting: "code", networking: "nodes", traffic: "wave", http: "globe", proxy: "between",
  crypto: "key", windows: "window", access: "ticket", soc: "bell", logs: "lines", siem: "layers", sigma: "target", ids: "wire", phishing: "mail",
  winlogs: "window", hunting: "glass", malware: "bug", forensics: "disk", ir: "siren",
  vulnscan: "sort", passwords: "secret", errors: "speech", logic: "clock", threatmodel: "pencil", devsecops: "pipe", supplychain: "box",
  sqli: "data", nosql: "data", data: "shield", xss: "page", browser: "page", js: "code", csrf: "page", upload: "up", traversal: "folder", lfi: "folder", auth: "person", iam: "person", ad: "person", career: "person", discovery: "glass", recon: "glass", nmap: "target", cloud: "cloud", iac: "plan", architecture: "plan", containers: "box", deserialization: "box", cms: "page", mobile: "phone", grc: "paper", audit: "paper", reporting: "paper", process: "paper", thirdparty: "paper", certification: "paper", ai: "spark", api: "between", httpheaders: "between", ssrf: "between", pivoting: "nodes", xxe: "paper", codereview: "glass", automation: "pipe", endpoint: "shield", resilience: "layers", threatintel: "target", linprivesc: "up", shells: "wire", cmdi: "shell", chain: "flag" };
const icon = (name) => h("span", { class: "icon", "aria-hidden": "true", html: `<svg viewBox="0 0 24 24">${ICONS[name] ?? ICONS.shell}</svg>` });
const roomIcon = (r) => icon(r.mode.includes("G") ? "flag" : TOPICS[r.topic]);

// ---- what you know, and what you still need ----
const find = (id) => state.rooms.find((r) => r.id === id);
const finished = (r) => r.ready && r.done === r.total;
const due = () => state.rooms.filter((r) => r.reviewing || (r.due && Date.parse(r.due) <= Date.now()));
// On the route of a certification, only its rooms count: what the others teach comes on a card or in a reminder.
const onRoute = (r) => !state.route || state.route.rooms.includes(r.id);
const missing = (r) => (state.route && onRoute(r) ? before(r).filter(onRoute) : r.needs.map(find)).filter((n) => n.ready && !finished(n));
const nextRoom = () => state.rooms.find((r) => onRoute(r) && r.ready && !finished(r) && r.done > 0 && !missing(r).length)
  ?? state.rooms.find((r) => onRoute(r) && r.ready && !finished(r) && !missing(r).length);
async function follow(id) { await fetch("/api/route", { method: "POST", body: JSON.stringify({ id }) }); whole = false; if (id) location.hash = "#/"; await route(); }
function before(r, seen = new Set()) { // every room that comes before this one
  for (const n of r.needs.map(find)) if (!seen.has(n)) { before(n, seen); seen.add(n); }
  return [...seen];
}
const time = (hours) => (hours === 1 ? "1 hour" : `${hours} hours`);

// One segment for each kind of work, as long as the number of its questions. It fills up as you answer.
const track = (r) => h("span", { class: "track", role: "img", "aria-label": `${r.done} of ${r.total} questions done` },
  r.track.map(([s, done, total]) => h("i", { class: s, style: `flex:${total}` }, h("i", { style: `width:${(100 * done) / total}%` }))));
const kinds = (r) => h("span", { class: "kinds" }, (r.mode.includes("G") ? ["Exam"] : r.track.map(([s]) => h("span", { class: s }, SIDES[s]))));

// ---- pages ----
function roomCard(r) {
  const done = finished(r), status = done ? LEVELS[r.level] ?? "Done" : r.done ? `${r.done} of ${r.total}` : time(r.hours);
  return h("a", { class: `card${done ? " done" : r === nextRoom() ? " now" : ""}`, href: `#/room/${r.id}` },
    done ? icon("check") : roomIcon(r), h("b", {}, r.title), h("small", {}, r.about), track(r),
    h("span", { class: "foot" }, kinds(r), h("span", {}, status)));
}

function mapPage() {
  const way = state.route, shown = state.rooms.filter((r) => whole || onRoute(r));
  const waiting = due(), next = nextRoom(), all = state.rooms.filter((r) => r.ready), started = all.some((r) => r.done);
  const hero = waiting.length
    ? { icon: icon("target"), title: `${waiting.length} ${waiting.length === 1 ? "review is" : "reviews are"} due today`, text: "Ten or twenty minutes each, on a different machine, to see what you still remember.", href: "#/review", action: "Review" }
    : next ? { icon: roomIcon(next), title: next.title, text: next.about, href: `#/room/${next.id}`, action: next.done ? "Continue" : started ? "Start" : "Start here", room: next }
    : way ? { icon: icon("check"), title: `You have finished the route of ${way.name}`, text: "Now look at its page: what is left is outside these rooms.", href: `#/certs/${way.id}`, action: way.name }
    : { icon: icon("check"), title: "You have finished every room", text: "New rooms will show up here." };
  const left = way ? way.rooms.map(find).filter((r) => !finished(r)) : [];
  const strip = way && h("p", { class: "strip" }, h("span", {}, "Your route: ", h("a", { href: `#/certs/${way.id}` }, way.name), `. ${way.rooms.length - left.length} of ${way.rooms.length} rooms, and about ${time(Math.round(left.reduce((a, r) => a + r.hours, 0)))} left.`),
    h("button", { class: "quiet", onclick: () => { whole = !whole; $main.replaceChildren(mapPage()); } }, whole ? "Show only my route" : "Show every room"));
  const count = (s) => { const rooms = shown.filter((r) => r.stage === s.n); return [rooms.filter(finished).length, rooms.length]; };
  return h("div", { class: "home" },
    h("nav", { class: "path", "aria-label": "Stages" }, h("ol", {}, state.stages.filter((s) => shown.some((r) => r.stage === s.n)).map((s) => {
      const [done, total] = count(s);
      return h("li", {}, h("button", { onclick: () => document.getElementById(`stage-${s.n}`).scrollIntoView({ behavior: "smooth" }) },
        h("span", { class: "ring", style: `--p:${(100 * done) / total}%` }, done === total ? icon("check") : h("b", {}, String(s.n))),
        h("span", {}, s.title, h("small", {}, `${done} of ${total} rooms`))));
    })), h("p", {}, h("b", {}, String(all.reduce((a, r) => a + r.earned, 0))), " points"),
      h("a", { class: "mark", href: "https://github.com/marcosr-se", target: "_blank", rel: "noreferrer", "aria-label": "Made by marcosr-se" }, h("i", {}, ">"), "mr", h("i", {}, "_"))),
    h("div", { class: "stages" }, strip,
      h("section", { class: "hero" }, hero.icon, h("div", {}, h("h1", {}, hero.title), h("p", {}, hero.text), hero.room && track(hero.room)),
        hero.href && h("a", { class: "button primary", href: hero.href }, hero.action)),
      !started && h("ol", { class: "how" },
        h("li", {}, h("b", {}, "Read one short step"), "Each room is cut into small steps, with a drawing first."),
        h("li", {}, h("b", {}, "Try it on the machine"), "It opens next to the lesson. You cannot break anything: Reset brings it back."),
        h("li", {}, h("b", {}, "Answer the question"), "Stuck for fifteen minutes? Open a hint. That is what they are for.")),
      state.stages.map((s) => {
        const rooms = shown.filter((r) => r.stage === s.n), planned = rooms.filter((r) => !r.ready);
        return rooms.length > 0 && h("section", { class: "stage", id: `stage-${s.n}` },
          h("h2", {}, s.title, h("small", {}, `Stage ${s.n}`)),
          h("div", { class: "cards" }, rooms.filter((r) => r.ready).map(roomCard)),
          planned.length > 0 && h("details", { class: "planned" }, h("summary", {}, `${planned.length} rooms still to be built`), h("p", {}, planned.map((r) => r.title).join(" · "))));
      })));
}

// ---- certifications: every point of the official programme, and the rooms where it is learned ----
// A block of exercises on another platform counts as a room: it is finished when all of its free ones are.
function outsideBlock(id) {
  const b = practice.find((x) => x.id === id), must = b.items.filter((i) => i.price.startsWith("free")), items = must.length ? must : b.items;
  return { id, outside: true, title: b.title, ready: true, total: items.length, done: items.filter((i) => i.done).length };
}
const points = (c) => c.points.map(([title, ids, note]) => ({ title, note, rooms: ids.split(" ").map((id) => find(id) ?? outsideBlock(id)) }));
const learned = (p) => p.rooms.every(finished), built = (p) => p.rooms.every((r) => r.ready);
const bar = (done, total, text) => h("span", { class: "track", role: "img", "aria-label": text }, h("i", { style: "flex:1" }, h("i", { style: `width:${(100 * done) / total}%` })));

function certsPage() {
  return h("div", { class: "page" }, h("h1", {}, "Certifications"),
    h("p", { class: "soft" }, "What the official programme of each exam asks for, and the rooms where you learn it. Compared point by point on ", new Date(certs.checked).toLocaleDateString("en-GB", { day: "numeric", month: "long", year: "numeric" }), "."),
    h("p", { class: "soft" }, "Cyberlab is an independent project. None of these organizations has made it, reviewed it or approved it, and the names of the exams are theirs."),
    certs.groups.map((g) => h("section", {}, h("h2", {}, g.title), h("ul", { class: "rows" }, g.certs.map((c) => {
      const p = points(c), n = p.filter(learned).length, text = `${n} of ${p.length} points learned`;
      return h("li", {}, h("div", {}, h("b", {}, h("a", { href: `#/certs/${c.id}` }, c.name)), h("small", {}, `${c.by} · ${c.format}`), bar(n, p.length, text)), h("span", { class: "soft count" }, `${n} of ${p.length}`, h("br"), time(Math.round(c.route.hours))));
    })))));
}

function certPage(c) {
  const p = points(c), later = p.filter((x) => !built(x)).length;
  return h("div", { class: "page" }, h("p", {}, h("a", { href: "#/certs" }, "All certifications")), h("h1", {}, c.name),
    h("p", { class: "soft" }, [c.by, c.code, c.format].filter(Boolean).join(" · "), ". ", h("a", { href: c.url, target: "_blank", rel: "noreferrer" }, "Official page"), c.samples && [" · ", h("a", { href: c.samples, target: "_blank", rel: "noreferrer" }, "Official sample questions")]),
    bar(p.filter(learned).length, p.length, `${p.filter(learned).length} of ${p.length} points learned`),
    h("p", {}, `You have learned ${p.filter(learned).length} of its ${p.length} points.${later ? ` ${later} still wait for a room that is not built yet.` : ""}`),
    h("section", { class: "way" }, h("h2", {}, "The short route"),
      h("p", {}, `${c.route.rooms.length} rooms, about ${time(Math.round(c.route.hours))}. The map shows only those, in order. When one of them needs a command or an idea from a room that you skip, it explains it there.`),
      h("p", { class: "go" }, state.route?.id === c.id
        ? [h("a", { class: "button primary", href: "#/" }, "Go to my route"), h("button", { onclick: () => follow(null) }, "Leave this route")]
        : h("button", { class: "primary", onclick: () => follow(c.id) }, state.route ? "Change to this route" : "Follow this route"),
      c.id === "secplus" && h("a", { class: "button", href: "#/test" }, "Timed test"))),
    h("p", {}, h("b", {}, "Besides these rooms. "), c.besides),
    h("ul", { class: "points" }, p.map((x) => h("li", { class: learned(x) ? "done" : "" }, icon(learned(x) ? "check" : "target"),
      h("div", {}, h("b", {}, x.title), h("span", {}, x.rooms.map((r) => (r.ready ? h("a", { class: finished(r) ? "done" : "", href: r.outside ? `#/practice/${r.id}` : `#/room/${r.id}` }, r.outside ? `Practice: ${r.title}` : r.title) : h("i", { title: "This room is not built yet" }, r.title)))),
        x.note && h("small", {}, x.note + "."))))),
    later > 0 && h("p", { class: "soft" }, "The rooms with a broken line are not built yet."));
}

// ---- the timed test ----
async function testDo(body) { const r = await fetch("/api/test", { method: "POST", body: JSON.stringify(body) }); if (r.ok) { test = await r.json(); test.skew = Date.now() - test.now; } return r.ok; }
const percent = (r) => Math.round((100 * r.right) / r.total);
const redraw = (n) => { $main.replaceChildren(testPage(n)); $main.scrollTop = 0; };

function testPage(n = 0) {
  clearInterval(clock);
  if (test.running) return testRunning(n);
  const last = test.last, start = h("button", { class: "primary", onclick: async () => { if (await testDo({ do: "start" })) redraw(); } }, last ? "Do another one" : "Start the clock");
  const intro = h("div", { class: "page test" }, h("p", {}, h("a", { href: "#/certs/secplus" }, "Security+")), h("h1", {}, "Timed test"));
  const add = (...kids) => intro.append(...kids.flat(Infinity).filter(Boolean));
  if (last) {
    const rooms = Object.entries(Object.groupBy(last.wrong, (w) => w.room)).sort((a, b) => b[1].length - a[1].length);
    add(h("p", { class: "score" }, h("b", {}, `${percent(last)} %`), ` ${last.right} of ${last.total} right, in ${last.minutes} ${last.minutes === 1 ? "minute" : "minutes"}`),
      h("p", { class: "soft" }, "CompTIA does not say how many right answers make a 750. A prudent goal is 80 % here, twice, on different days."),
      test.domains.map(([d, title]) => { const [ok, total] = last.domains[d] ?? [0, 0]; return total > 0 && h("div", { class: "domain" }, h("span", {}, `${d}. ${title}`), h("span", { class: "soft count" }, `${ok} of ${total}`), bar(ok, total, `${ok} of ${total} right`)); }),
      rooms.length > 0 && h("section", {}, h("h2", {}, "Go back to these rooms"), h("p", { class: "back" }, rooms.map(([id, w]) => h("a", { href: `#/room/${id}` }, find(id).title, h("small", {}, ` ${w.length}`))))),
      h("p", { class: "go" }, start),
      rooms.length > 0 && h("section", {}, h("h2", {}, "What you missed"), h("ol", { class: "missed" }, last.wrong.map((w) => h("li", {}, h("b", {}, w.ask),
        h("p", {}, w.chosen ? ["You said ", h("s", {}, w.chosen), ". "] : "You left it empty. ", "It was ", h("strong", {}, w.right), "."), h("p", { class: "soft" }, w.why, " ", h("a", { href: `#/room/${w.room}` }, find(w.room).title)))))));
  } else add(h("p", {}, `${test.domains.reduce((a, d) => a + d[2], 0)} questions in ${test.minutes} minutes, like the ${test.code}, and with the weight that each domain has there. They come from ${test.questions}, so the next one will be different.`),
    h("ul", {}, h("li", {}, "The clock does not stop, even if you close the page."), h("li", {}, "A mistake does not take points away: leave nothing empty."), h("li", {}, "The real exam also has small simulations. For those you have the machines.")),
    h("p", {}, "First, the room ", h("a", { href: "#/room/exam-1" }, find("exam-1").title), "."),
    h("p", {}, h("b", {}, "Before you start. "), "An AI wrote these questions for Cyberlab. They do not come from the real exam, and CompTIA has not reviewed or approved them. ",
      h("a", { href: "https://www.comptia.org/en-us/resources/test-policies/unauthorized-training-materials/", target: "_blank", rel: "noreferrer" }, "Its rules"), " do not authorize practice questions made with AI, and it can punish people who study with real ones. If you prefer to be safe, use only its ",
      h("a", { href: certs.groups.flatMap((g) => g.certs).find((c) => c.id === "secplus").samples, target: "_blank", rel: "noreferrer" }, "official sample questions"), "."),
    h("p", { class: "go" }, start));
  if (test.past.length > 1) add(h("p", { class: "soft" }, "Your tests: ", test.past.map((r) => `${percent(r)} %`).join(" · ")));
  return intro;
}

function testRunning(n) {
  const items = test.running.items, i = items[n], left = h("b", { role: "timer" });
  const save = async (change) => { const next = { chosen: i.chosen, later: i.later, ...change }; if (await testDo({ do: "answer", n, ...next })) { const at = document.activeElement?.value; $main.replaceChildren(testPage(n)); if (test.running) $main.querySelector(`.test [value="${at}"]`)?.focus(); } };
  const finish = async () => { if (await testDo({ do: "finish" })) redraw(); };
  const empty = items.filter((x) => x.chosen === null).length;
  const tick = () => {
    const s = Math.max(0, Math.round((test.running.endsAt - Date.now() + test.skew) / 1000));
    left.textContent = `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`; left.className = s < 600 ? "error" : "";
    if (s === 0) { clearInterval(clock); finish(); }
  };
  clock = setInterval(tick, 1000); tick();
  return h("div", { class: "page test" },
    h("p", { class: "clock" }, left, h("span", { class: "soft" }, empty ? `${empty} empty` : "Nothing is empty"), h("span", { class: "grow" }),
      h("details", {}, h("summary", { class: "button" }, "Finish"), h("p", {}, empty ? `${empty} are still empty. ` : "", h("button", { class: "primary", onclick: finish }, "Finish and see the result")))),
    h("fieldset", {}, h("legend", {}, h("small", {}, `Question ${n + 1} of ${items.length}`), i.ask),
      i.options.map((o, k) => h("label", { class: i.chosen === k ? "on" : "" }, h("input", { type: "radio", name: "option", value: k, checked: i.chosen === k, onchange: () => save({ chosen: k }) }), h("b", {}, "ABCD"[k]), o))),
    h("p", { class: "go" }, h("button", { disabled: n === 0, onclick: () => redraw(n - 1) }, "Previous"), h("button", { class: "primary", disabled: n === items.length - 1, onclick: () => redraw(n + 1) }, "Next"),
      h("label", { class: "later" }, h("input", { type: "checkbox", value: "later", checked: i.later, onchange: (e) => save({ later: e.target.checked }) }), "Look at it again later")),
    h("nav", { class: "numbers", "aria-label": "Questions" }, items.map((x, k) => h("button", { class: `${x.chosen !== null ? "on" : ""} ${x.later ? "later" : ""}`, "aria-current": k === n && "true", "aria-label": `Question ${k + 1}, ${x.chosen === null ? "empty" : "answered"}${x.later ? ", to look at later" : ""}`, onclick: () => redraw(k) }, String(k + 1)))));
}

// ---- practice: the exercises of other platforms, in the order of the rooms ----
function practicePage() {
  const all = practice.flatMap((b) => b.items), n = all.filter((i) => i.done).length;
  const set = async (body) => { const r = await fetch("/api/practice", { method: "POST", body: JSON.stringify(body) }); if (r.ok) practice = await r.json(); return r.ok; };
  const row = (i) => {
    const li = h("li", { class: i.done ? "done" : "" }), box = h("input", { type: "checkbox", "aria-label": `${i.title}: done`, onchange: async () => { if (await set({ url: i.url, done: box.checked })) $main.replaceChildren(practicePage()); else box.checked = !box.checked; } });
    box.checked = i.done;
    const said = h("p", { class: "msg", role: "status" }), text = h("textarea", { rows: 6, "aria-label": `Notes about ${i.title}`, placeholder: "What let you in, what the owner would have seen, and what would have stopped you." });
    text.value = i.note;
    li.append(box, h("div", {}, h("a", { href: i.url, target: "_blank", rel: "noreferrer" }, i.title), h("small", {}, `${i.by} · ${i.price}`),
      h("details", {}, h("summary", {}, i.note.trim() ? "Your notes" : "Write notes"), text, h("button", { onclick: async () => { said.textContent = await set({ url: i.url, done: box.checked, note: text.value }) ? "Saved. They are also in your notebook." : "It could not be saved."; } }, "Save"), said)));
    return li;
  };
  const block = (b) => {
    const r = find(b.after), wait = !r.ready || !finished(r);
    return h("section", { id: `practice-${b.id}` }, h("h3", {}, b.title), (b.why || wait) && h("p", { class: "soft" }, b.why ?? "", " ", wait && ["First, the room ", r.ready ? h("a", { href: `#/room/${r.id}` }, r.title) : r.title, "."]), h("ul", { class: "outside" }, b.items.map(row)));
  };
  return h("div", { class: "page practice" }, h("h1", {}, "Practice"),
    h("p", { class: "soft" }, "Here you learn to understand, repair and detect. The attack is practised on the platforms that are made for it, with their machines and their permission. This is the order."),
    bar(n, all.length, `${n} of ${all.length} exercises done`), h("p", {}, `${n} of ${all.length} done. The free ones are enough to go on. The prices were checked in December 2026: look at the label before you start.`),
    state.stages.map((s) => { const here = practice.filter((b) => find(b.after).stage === s.n); return here.length > 0 && h("section", {}, h("h2", {}, s.title), here.map(block)); }));
}

function reviewPage() {
  const now = due(), later = state.rooms.filter((r) => r.due && !now.includes(r)).sort((a, b) => a.due.localeCompare(b.due));
  const start = (r) => async () => {
    const res = await post(r.id, "review");
    if (!res.error) location.hash = `#/review/${r.id}`;
  };
  const row = (r, right) => h("li", {}, roomIcon(r), h("div", {}, h("b", {}, r.title), h("small", {}, r.about)), right);
  return h("div", { class: "page" }, h("h1", {}, "Review"),
    h("p", { class: "soft" }, "A finished room comes back after 2, 7 and 30 days. No lesson and no hints: only you and a different machine."),
    now.length ? h("ul", { class: "rows" }, now.map((r) => row(r, h("button", { class: "primary", onclick: start(r) }, r.reviewing ? "Continue" : "Review"))))
      : h("p", {}, "Nothing is due today."),
    later.length > 0 && h("section", {}, h("h2", {}, "Coming up"),
      h("ul", { class: "rows" }, later.map((r) => row(r, h("span", { class: "soft" }, new Date(r.due).toLocaleDateString("en-GB", { day: "numeric", month: "short" })))))));
}

function notebookPage() {
  const rooms = state.rooms.filter((r) => r.note.trim());
  return h("div", { class: "page" }, h("h1", {}, "Notebook"),
    rooms.length ? [h("p", {}, h("a", { class: "button", href: "/api/notebook", download: "cyberlab-notebook.md" }, "Download as Markdown")),
      rooms.map((r) => h("section", {}, h("h2", {}, h("a", { href: `#/room/${r.id}` }, r.title)), h("p", { class: "said" }, r.note)))]
      : h("p", { class: "soft" }, "You write five lines at the end of each room, and they are kept here."));
}

// The commands you have met, room by room. In a room, one click writes them in the terminal.
function commandList(rooms) {
  const box = h("div", { class: "commands" }), list = h("div", {});
  const draw = (q = "") => list.replaceChildren(...rooms.map((r) => {
    const found = (commands[r.id] ?? []).filter((c) => c.join(" ").toLowerCase().includes(q.toLowerCase()));
    return found.length > 0 && h("section", {}, h("h3", {}, r.title), h("dl", {}, found.map(([usage, what, code]) => h("div", {},
      h("dt", {}, room && !code ? h("button", { class: "try", "data-cmd": usage }, usage) : h("code", {}, usage)), h("dd", {}, what)))));
  }).filter(Boolean));
  draw();
  box.append(h("input", { type: "search", placeholder: "Search: count, folder, port…", "aria-label": "Search the commands", oninput: (e) => draw(e.target.value) }), list);
  return box;
}

function commandsPage() {
  const met = state.rooms.filter((r) => r.done && commands[r.id]?.length);
  return h("div", { class: "page" }, h("h1", {}, "Commands"), h("p", { class: "soft" }, "Everything you have met so far. Nobody remembers all of it: looking here is not cheating."),
    met.length ? commandList(met) : h("p", {}, "They will appear here as you start rooms."));
}

// ---- a room ----
const sections = () => room.steps.map((s, i) => ({ ...s, i, tasks: s.blocks.filter((b) => b.task).map((b) => room.tasks[b.task]) }));
const stepDone = (s) => (s.tasks.length ? s.tasks.every((t) => t.done) : room.read.includes(s.i));

function taskBox(t) {
  const msg = h("p", { class: "msg", role: "alert" }), number = room.steps.flatMap((s) => s.blocks).filter((b) => b.task).findIndex((b) => b.task === t.id) + 1;
  const send = async (action, body) => {
    msg.textContent = action === "check" ? t.side === "fix" ? "Checking: using it normally first, then attacking it…" : "Checking…" : "";
    const r = await post(room.id, action, { task: t.id, review: room.review, ...body });
    if (r.error || r.correct === false) { msg.textContent = r.error ?? (r.message || "Not that one. Read the question once more."); return; }
    await refreshRoom(t.id);
  };
  const submit = (action, field) => (e) => { e.preventDefault(); const f = e.target.elements[0]; send(action, field ? { [field]: f.value } : {}); };
  const label = "Your answer";
  const form = t.done ? null
    : t.kind === "check" ? h("form", { onsubmit: submit("check") }, h("button", { class: "primary" }, t.side === "fix" ? "Check my fix" : "Check my work"))
    : t.kind === "explain" ? h("form", { onsubmit: submit("explain", "text") }, h("textarea", { rows: 4, "aria-label": label, placeholder: "One or two sentences, in your own words" }), h("button", { class: "primary" }, "Save and compare"))
    : h("form", { onsubmit: submit("answer", "answer") }, h("input", { "aria-label": label, placeholder: t.shape, autocomplete: "off", autocapitalize: "off", spellcheck: "false" }), h("button", { class: "primary" }, "Submit"));
  const left = t.hintsTotal - t.hints.length;
  return h("section", { class: `task${t.done ? " done" : ""}`, id: `task-${t.id}` },
    h("div", { class: "head" }, h("span", { class: t.side }, SIDES[t.side]), h("span", {}, `Question ${number}`),
      h("span", { class: "points" }, t.done ? `${t.earned} of ${t.points} points` : `${t.points} points`)),
    h("div", { class: "ask", html: t.ask }), t.text && h("p", { class: "said" }, t.text),
    t.hints.map((x, i) => h("div", { class: "hint" }, h("b", {}, `Hint ${i + 1}`), h("div", { html: x }))), form, msg,
    !t.done && t.kind !== "explain" && !room.review && h("div", { class: "help" },
      left > 0 ? h("button", { class: "quiet", onclick: () => send("hint") }, `Give me a hint (${left} left)`)
        : h("button", { class: "quiet", onclick: () => send("reveal") }, "Show me the solution")),
    !t.done && room.review && t.kind !== "explain" && h("div", { class: "help" }, h("button", { class: "quiet", onclick: () => send("reveal") }, "I do not remember: show me the solution")),
    t.done && h("details", { class: "solution", open: t.id === open?.just || t.kind === "explain" }, h("summary", {}, t.kind === "explain" ? "Compare it with this one" : t.revealed ? "Solution" : "Correct. See how it is done"), h("div", { html: t.solution })));
}

function stepBox(s, all) {
  const done = stepDone(s), next = all[s.i + 1], left = s.tasks.filter((t) => !t.done).length;
  const go = async () => {
    if (!s.tasks.length && !done) { await post(room.id, "read", { step: s.i }); room.read.push(s.i); }
    showStep(next.i);
  };
  const box = h("details", { class: `step${done ? " done" : ""}`, id: `step-${s.i}`, open: open.step === s.i },
    h("summary", {}, h("span", { class: "mark" }, done ? icon("check") : String(s.i + 1)), h("span", { class: "name", html: s.title }),
      s.tasks.length > 0 && h("small", {}, done ? "Done" : left === 1 ? "1 question" : `${left} questions`)),
    h("div", { class: "body" }, s.blocks.map((b) => (b.task ? taskBox(room.tasks[b.task]) : h("div", { html: b.html }))),
      next && h("p", { class: "go" }, h("button", { class: !left ? "primary" : "", onclick: go }, "Next: ", h("span", { html: next.title })),
        left > 0 && h("small", {}, "You can come back to the question later."))));
  box.addEventListener("toggle", () => { if (box.open) open.step = s.i; });
  return box;
}

function showStep(i) {
  open.step = i;
  for (const s of sections()) document.getElementById(`step-${s.i}`).replaceWith(stepBox(s, sections()));
  document.getElementById(`step-${i}`).scrollIntoView({ block: "start" });
}

function ending() {
  const all = Object.values(room.tasks), next = nextRoom();
  if (room.review || !all.every((t) => t.done)) return h("div", { id: "ending" });
  return h("div", { id: "ending", class: "finished" }, icon("check"),
    h("div", {}, h("h2", {}, "Room finished"), h("p", {}, `${all.reduce((a, t) => a + t.earned, 0)} of ${all.reduce((a, t) => a + t.points, 0)} points. It comes back in two days, to see what you remember.`)),
    next && next.id !== room.id && h("a", { class: "button primary", href: `#/room/${next.id}` }, `Next room: ${next.title}`));
}

function roomPage() {
  let saving;
  const r = find(room.id), lacks = missing(r), all = sections();
  const need = lacks.filter((n) => !lacks.some((m) => m !== n && before(m).includes(n))); // only the last ones: each brings its own
  const note = h("textarea", { rows: 7, "aria-label": "Notes", oninput: (e) => {
    clearTimeout(saving); saving = setTimeout(() => post(room.id, "note", { note: e.target.value }), 600); } });
  note.value = room.note;
  return h("div", { class: `room${room.machine ? "" : " single"}` },
    h("article", { class: "lesson" },
      h("div", { class: "title" }, roomIcon(r), h("div", {}, h("a", { href: "#/" }, state.stages.find((s) => s.n === room.stage).title), h("h1", {}, room.review ? `Review: ${room.title}` : room.title), h("p", {}, room.about),
        h("div", { id: "track" }, track(r), h("span", { class: "foot" }, kinds(r), h("span", {}, time(r.hours)))))),
      state.route && !room.review && room.cards.length > 0 && h("section", { class: "notice cards-new" }, h("p", {}, "This room uses something from a room that is not on your route. This is all you need of it:"),
        h("dl", {}, room.cards.map(([usage, what]) => h("div", {}, h("dt", {}, h("code", {}, usage)), h("dd", {}, what))))),
      need.length > 0 && !room.review && h("p", { class: "notice" }, "This room uses what you learn in ", need.map((n, i) => [i > 0 && " and ", h("a", { href: `#/room/${n.id}` }, n.title)]), `. Do ${need.length > 1 ? "those" : "that"} first.`),
      all.map((s) => stepBox(s, all)), ending(),
      !room.review && h("section", { class: "notes" }, h("h2", {}, "Your notebook"),
        h("p", { class: "soft" }, "Five lines: the idea, the step that mattered, why it worked, how it is fixed, and what confused you."), note)),
    room.machine && h("div", { class: "divider", role: "separator", "aria-label": "Drag to change the size", onpointerdown: drag }),
    room.machine && h("aside", { class: "side" }, h("div", { class: "bar", id: "bar" }), h("div", { id: "term" }), h("div", { id: "foot" })));
}

function drag(e) {
  const box = e.target.parentElement, move = (m) => {
    const x = Math.min(75, Math.max(25, (100 * m.clientX) / box.clientWidth));
    box.style.setProperty("--split", `${x}%`);
  };
  e.target.setPointerCapture(e.pointerId);
  e.target.addEventListener("pointermove", move);
  e.target.addEventListener("pointerup", () => e.target.removeEventListener("pointermove", move), { once: true });
}

// ---- the machine and its terminal ----
const mine = () => state.machine.room === room?.id;
const size = (d) => () => { if (term) { term.options.fontSize = Math.min(24, Math.max(10, term.options.fontSize + d)); term.fit.fit(); } };
const running = () => mine() && state.machine.status === "on";

function drawSide() {
  const bar = document.getElementById("bar"), box = document.getElementById("term"), foot = document.getElementById("foot");
  if (!bar) return;
  const m = state.machine, on = running();
  bar.replaceChildren(...(on ? room.terminals.map((t) => h("button", { role: "tab", "aria-selected": String(t.i === tab), disabled: !t.unlocked,
      title: t.unlocked ? null : "Finish the attack first", onclick: () => { tab = t.i; connect(); drawSide(); } }, t.label)) : []),
    h("span", { class: "grow" }),
    ...(on && room.web ? [h("a", { class: "button", href: `http://127.0.0.1:${state.webPort}/`, target: "_blank", rel: "noreferrer" }, "Open the website")] : []),
    ...(on ? [h("button", { onclick: size(-1), "aria-label": "Smaller text" }, "A−"), h("button", { onclick: size(1), "aria-label": "Bigger text" }, "A+"),
      h("button", { onclick: act("start"), title: "Start again from the beginning, with new answers" }, "Reset"), h("button", { onclick: act("stop") }, "Turn off")] : []));
  if (on) { if (!term) connect(); drawFoot(); return; }
  disconnect();
  foot.replaceChildren();
  const starting = mine() && m.status === "starting", other = !mine() && m.status === "on" && find(m.room);
  box.replaceChildren(h("div", { class: "empty" },
    h("div", { class: `machines${starting ? " starting" : ""}`, "aria-hidden": "true" }, h("span", {}, icon("shell"), "You"), h("i", {}), h("span", {}, icon("layers"), "The machine")),
    ...(starting ? [h("h2", {}, "Starting the machine"), h("p", {}, "The first time it has to be built, and that can take several minutes."), h("p", { class: "line" }, m.line)]
    : [h("h2", {}, "This room has a machine for you"), mine() && m.status === "error" ? h("p", { class: "error", role: "alert" }, m.error)
        : h("p", {}, "It lives inside your computer, closed off from the internet. Do what you want with it: it is new every time."),
       other && h("p", {}, `The machine of ${other.title} will be turned off.`),
       h("button", { class: "primary big", onclick: act("start") }, "Start machine")])));
}

// Keys that a beginner does not know yet, with their names.
const KEYS = [["Tab", "Finish the word", "\t"], ["↑", "Last command", "\x1b[A"], ["Control+C", "Stop", "\x03"], ["Control+L", "Clear", "\x0c"]];
function drawFoot() {
  const foot = document.getElementById("foot");
  const learnt = [find(room.id), ...before(find(room.id)).reverse()].filter((r) => commands[r.id]?.length);
  if (room.cards.length) { commands["on a card"] = room.cards; learnt.unshift({ id: "on a card", title: "From rooms that are not on your route" }); }
  foot.replaceChildren(h("p", { id: "coach", role: "status" }),
    h("div", { class: "keys" }, KEYS.map(([key, name, code]) => h("button", { title: `The same as pressing ${key}`, onclick: () => press(code) }, name, h("kbd", {}, key))),
      h("span", { class: "grow" }),
      learnt.length > 0 && h("button", { "aria-pressed": String(side === "commands"), onclick: () => { side = side === "commands" ? "terminal" : "commands"; drawFoot(); } }, "Commands")),
    ...(side === "commands" && learnt.length ? [commandList(learnt)] : []));
  advise();
}

function press(code) { socket?.readyState === 1 && socket.send(JSON.stringify({ d: code })); typed = Date.now(); term?.focus(); }

function screenLines() {
  const b = term.buffer.active, lines = [];
  for (let i = Math.max(0, b.baseY + b.cursorY - 60); i <= b.baseY + term.rows - 1; i++) {
    const l = b.getLine(i), text = l?.translateToString(true) ?? "";
    if (l?.isWrapped && lines.length) lines[lines.length - 1] += text; else lines.push(text);
    if (i === b.baseY + b.cursorY) lines.cursor = lines.length - 1;
  }
  return lines;
}

function advice() { const lines = screenLines(); return coach(lines, lines.cursor, term.buffer.active.type === "alternate", Date.now() - typed); }

function advise() {
  const p = document.getElementById("coach");
  if (!p || !term) return;
  const a = advice();
  clearTimeout(advise.later);
  if (a.tone === "busy") advise.later = setTimeout(advise, 5500);
  const place = a.user && h("span", { class: "place" }, a.machine ? ["You are ", h("b", {}, a.user), " on ", h("b", {}, a.machine)] : "You are in PowerShell", ", in the folder ", h("b", {}, a.folder === "~" ? "~ (your home)" : a.folder));
  p.className = a.tone;
  p.replaceChildren(...[a.text && h("span", {}, a.text), place].filter(Boolean));
}

// Writes an example in the terminal and leaves Enter to you.
function tryIt(cmd, gaps) {
  const p = document.getElementById("coach");
  if (!running() || !term) { document.querySelector("#term .primary")?.focus(); return; }
  const a = advice();
  if (!a.user) { p.className = "tip"; p.textContent = "The terminal is busy with something else. Finish it first, or press Stop."; return; }
  // In the list of commands, the words in capitals are gaps: "cat FILE" writes "cat " and the rest is yours.
  const gap = gaps ? cmd.match(/[\w./:"'@-]*\b[A-Z]{3,}\b.*/)?.[0] : "";
  press((a.typing ? "\x15" : "") + (gap ? cmd.slice(0, -gap.length) : cmd));
  setTimeout(() => { p.className = "tip"; p.textContent = gap ? `Now write the rest: ${gap}` : "It is written. Read it, and press Enter to run it."; }, 250);
}
// The name of another room, inside a lesson: a click opens a reminder of two lines, and another one closes it.
addEventListener("click", (e) => {
  const b = e.target.closest("button.recall");
  if (!b || !room) return;
  const box = b.closest("p, li, td, div"), r = find(b.dataset.room), was = b.getAttribute("aria-expanded") === "true";
  for (const x of box.querySelectorAll(".recalled")) x.remove();
  for (const x of box.querySelectorAll(".recall")) x.setAttribute("aria-expanded", "false");
  if (was || !r) return;
  b.setAttribute("aria-expanded", "true");
  box.append(h("span", { class: "recalled" }, h("span", { html: room.recalls[r.id] ?? r.about }), " ", h("a", { href: `#/room/${r.id}` }, finished(r) ? "Open the room again" : onRoute(r) ? "Open the room" : "Open the room (it is not on your route)")));
});
addEventListener("click", (e) => { const b = e.target.closest("button.try"); if (b && room) tryIt(b.dataset.cmd, !!b.closest(".commands")); });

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
  const t = (term = new Terminal({ fontFamily: "Mono, monospace", fontSize: 15, lineHeight: 1.15, cursorBlink: true, scrollback: 5000,
    theme: { background: "#070d0b", foreground: "#eef4f1", cursor: "#2bd46f", selectionBackground: "#2a5a41", green: "#2bd46f", red: "#ff8468", blue: "#5cc4ff", yellow: "#ffc65a", magenta: "#b7a6ff" } }));
  // Windows and Linux copy and paste with Control, a key that the terminal wants for itself. Leave those two to the browser.
  t.attachCustomKeyEventHandler((e) => {
    if (/Mac/.test(navigator.platform) || !e.ctrlKey || e.altKey) return true;
    if (e.key === "c" && t.hasSelection()) { setTimeout(() => t.clearSelection()); return false; }
    return e.key.toLowerCase() !== "v";
  });
  const fit = (t.fit = new FitAddon.FitAddon());
  t.loadAddon(fit);
  t.open(box);
  fit.fit();
  resized.disconnect(); resized.observe(box);
  const ws = (socket = new WebSocket(`ws://${location.host}/term?room=${room.id}&t=${tab}&c=${t.cols}&r=${t.rows}`));
  ws.binaryType = "arraybuffer";
  const send = (m) => ws.readyState === 1 && ws.send(JSON.stringify(m));
  let soon;
  ws.onmessage = (e) => t.write(new Uint8Array(e.data), () => { clearTimeout(soon); soon = setTimeout(() => t === term && advise(), 150); });
  ws.onclose = () => t.write("\r\n\x1b[2m[The session has ended. Press Enter to open a new one.]\x1b[0m\r\n");
  t.onData((d) => { typed = Date.now(); return ws.readyState === 3 ? d === "\r" && connect() : send({ d }); });
  t.onResize(({ cols, rows }) => send({ c: cols, r: rows }));
  t.focus();
}
const resized = new ResizeObserver(() => term?.fit.fit());

async function refreshRoom(focus) {
  const lesson = document.querySelector(".lesson"), was = room.terminals.filter((t) => t.unlocked).length;
  const fresh = await get(`/api/room/${room.id}${room.review ? "?review=1" : ""}`);
  if (fresh.error) { await poll(); location.hash = "#/review"; return; } // the last answer closes a review
  const old = room.tasks;
  room = { ...fresh, note: lesson.querySelector(".notes textarea")?.value ?? fresh.note };
  open.just = focus;
  for (const [id, t] of Object.entries(room.tasks))
    if (id === focus || JSON.stringify(t) !== JSON.stringify(old[id])) document.getElementById(`task-${id}`).replaceWith(taskBox(t));
  state = await get("/api/state");
  // The marks of the steps change without touching what is half written inside them.
  const all = sections();
  for (const s of all) {
    const now = document.getElementById(`step-${s.i}`), fresh = stepBox(s, all);
    now.classList.toggle("done", stepDone(s));
    now.querySelector("summary").replaceWith(fresh.querySelector("summary"));
    const go = now.querySelector(".go"); if (go) go.replaceWith(fresh.querySelector(".go"));
  }
  document.querySelector("#track .track").replaceWith(track(find(room.id)));
  document.getElementById("ending").replaceWith(ending());
  if (room.terminals.filter((t) => t.unlocked).length !== was) drawSide();
}

// ---- navigation ----
async function route() {
  disconnect();
  room = null; tab = 0; clearInterval(clock);
  [state, commands] = await Promise.all([get("/api/state"), commands ?? get("/api/commands")]);
  const [, page, id] = location.hash.split("/");
  for (const a of document.querySelectorAll("header nav a")) a.toggleAttribute("aria-current", a.getAttribute("href") === `#/${page === "room" ? "" : page === "test" ? "certs" : page ?? ""}`);
  const list = page === "certs" || page === "practice"; // pages whose second part is not a room
  if (list) [certs, practice] = await Promise.all([get("/api/certs"), get("/api/practice")]);
  if (page === "test") { test = await get("/api/test"); test.skew = Date.now() - test.now; }
  if (id && !list) {
    const r = await get(`/api/room/${encodeURIComponent(id)}${page === "review" ? "?review=1" : ""}`);
    if (r.error) { location.hash = "#/"; return; }
    room = r;
    const all = sections(); open = { step: (all.find((s) => !stepDone(s)) ?? all[0]).i };
  }
  const cert = page === "certs" && certs.groups.flatMap((g) => g.certs).find((c) => c.id === id);
  $main.replaceChildren(room ? roomPage() : page === "test" ? testPage() : page === "practice" ? practicePage() : page === "certs" ? cert ? certPage(cert) : certsPage() : page === "review" ? reviewPage() : page === "commands" ? commandsPage() : page === "notebook" ? notebookPage() : mapPage());
  $main.scrollTop = 0;
  if (room && open.step > 0) document.getElementById(`step-${open.step}`).scrollIntoView({ block: "start" });
  if (page === "practice" && id) document.getElementById(`practice-${id}`)?.scrollIntoView({ block: "start" });
  document.title = room || cert ? `${room ? room.title : cert.name} · Cyberlab` : "Cyberlab";
  drawMachine(); drawSide(); schedule();
}

function drawMachine() {
  const m = state.machine, n = due().length;
  $due.textContent = n || "";
  $machine.className = m.status;
  $machine.replaceChildren(...(m.status === "on" || m.status === "starting"
    ? [h("a", { href: `#/room/${m.room}` }, `${find(m.room)?.title ?? m.room}: ${m.status === "on" ? "machine on" : "starting"}`)] : []));
}

async function poll() {
  try {
    const was = JSON.stringify(state.machine);
    state = await get("/api/state");
    if (JSON.stringify(state.machine) !== was) {
      if (room && running()) { const fresh = await get(`/api/room/${room.id}${room.review ? "?review=1" : ""}`); for (const [id, t] of Object.entries(fresh.tasks ?? {})) if (!room.tasks[id].done && t.shape !== room.tasks[id].shape) { room.tasks[id] = t; const i = document.querySelector(`#task-${id} input`); if (i) i.placeholder = t.shape; } }
      drawMachine(); drawSide();
    }
  } catch { $machine.textContent = "The lab is not answering"; }
  schedule();
}
function schedule() { clearTimeout(timer); timer = setTimeout(poll, state.machine.status === "starting" ? 1000 : 8000); }

addEventListener("hashchange", route);
route();
