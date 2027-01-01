"use strict";
// The timed tests, the practical exercises and the questions that come back. The rest of the page is in app.js.
let test, exercise, missed, clock;
const stopClock = () => clearInterval(clock);
const send = async (url, body) => { const r = await fetch(url, { method: "POST", body: JSON.stringify(body) }); return r.json(); };
const percent = (r) => Math.round((100 * r.right) / r.total);
const certOf = (id) => certs.groups.flatMap((g) => g.certs).find((c) => c.id === id);
const outlink = (href, text) => h("a", { href, target: "_blank", rel: "noreferrer" }, text);

async function openExam(page, id) { // what these pages need before they are drawn
  if (page === "test") { test = await get(`/api/test/${encodeURIComponent(id ?? "")}`); test.skew = Date.now() - test.now; return !test.error; }
  if (page === "exercise") { exercise = await get(`/api/exercise/${encodeURIComponent(id ?? "")}`); exercise.answer = null; return !exercise.error; }
  if (page === "missed") missed = await get("/api/missed");
  return true;
}

// The lines of a question that begin with two spaces are a log, a query or the output of a tool.
const asked = (text) => text.split(/((?:^|\n)(?: {2}.*(?:\n|$))+)/).filter((part) => part.trim()).map((part) => /^\n? {2}/.test(part) ? h("code", { class: "evidence" }, part.replace(/^\n|\n$/g, "").replace(/^ {2}/gm, "")) : part);

// CompTIA does not want questions made with artificial intelligence, and whoever studies with them has to know it.
const warning = (c) => c.by === "CompTIA" ? h("p", {}, h("b", {}, "Before you start. "), "An AI wrote these questions for Cyberlab. They do not come from the real exam, and CompTIA has not reviewed or approved them. ",
    outlink("https://www.comptia.org/en-us/resources/test-policies/unauthorized-training-materials/", "Its rules"), " do not authorize practice questions made with AI, and it can punish people who study with real ones. If you prefer to be safe, use only its ",
    outlink(c.samples, "official sample questions"), ".")
  : h("p", {}, h("b", {}, "Before you start. "), `An AI wrote these questions for Cyberlab. They do not come from the real exam, and ${c.by} has not reviewed or approved them.`);

// ---- the timed test ----
async function testDo(body) { const r = await send(`/api/test/${test.id}`, body); if (r.error) return false; test = r; test.skew = Date.now() - test.now; return true; }
const redraw = (n) => { $main.replaceChildren(testPage(n)); $main.scrollTop = 0; };

function testPage(n = 0) {
  stopClock();
  if (test.running) return testRunning(n);
  const c = certOf(test.id), last = test.last, start = h("button", { class: "primary", onclick: async () => { if (await testDo({ do: "start" })) redraw(); } }, last ? "Do another one" : "Start the clock");
  const intro = h("div", { class: "page test" }, h("p", {}, h("a", { href: `#/certs/${test.id}` }, test.title)), h("h1", {}, "Timed test"));
  const add = (...kids) => intro.append(...kids.flat(Infinity).filter(Boolean));
  if (last) {
    const rooms = Object.entries(Object.groupBy(last.wrong, (w) => w.room)).sort((a, b) => b[1].length - a[1].length);
    add(h("p", { class: "score" }, h("b", {}, `${percent(last)} %`), ` ${last.right} of ${last.total} right, in ${last.minutes} ${last.minutes === 1 ? "minute" : "minutes"}`),
      test.domains.map(([d, title]) => { const [ok, total] = last.domains[d] ?? [0, 0]; return total > 0 && h("div", { class: "domain" }, h("span", {}, `${d}. ${title}`), h("span", { class: "soft count" }, `${ok} of ${total}`), bar(ok, total, `${ok} of ${total} right`)); }),
      h("p", {}, "Are you ready for the real one? ", h("a", { href: `#/certs/${test.id}` }, "Look at the list"), "."),
      rooms.length > 0 && h("section", {}, h("h2", {}, "Go back to these rooms"), h("p", { class: "back" }, rooms.map(([id, w]) => h("a", { href: `#/room/${id}` }, find(id).title, h("small", {}, ` ${w.length}`))))),
      h("p", { class: "go" }, start),
      rooms.length > 0 && h("section", {}, h("h2", {}, "What you missed"), h("p", { class: "soft" }, "These questions come back in Review tomorrow, without a clock, until you get them right three times."),
        h("ol", { class: "missed" }, last.wrong.map((w) => h("li", {}, h("b", {}, asked(w.ask)),
          h("p", {}, w.chosen ? ["You said ", h("s", {}, w.chosen), ". "] : "You left it empty. ", "It was ", h("strong", {}, w.right), "."), h("p", { class: "soft" }, w.why, " ", h("a", { href: `#/room/${w.room}` }, find(w.room).title)))))));
  } else add(h("p", {}, `${test.domains.reduce((a, d) => a + d[2], 0)} questions in ${test.minutes} minutes${test.code ? `, like the ${test.code}` : ""}, and with the weight that each domain has there. They come from ${test.questions}, so the next one will be different.`),
    h("ul", {}, h("li", {}, "The clock does not stop, even if you close the page."), h("li", {}, "A mistake does not take points away: leave nothing empty."), h("li", {}, "The practical part is apart: ", exercises.some((e) => e.certs[test.id]) && ["the exercises of ", h("a", { href: `#/certs/${test.id}` }, "its page"), " and "], "the machines of the rooms.")),
    ["secplus", "cc"].includes(test.id) && h("p", {}, "First, the room ", h("a", { href: "#/room/exam-1" }, find("exam-1").title), "."), test.note && h("p", {}, test.note), warning(c),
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
    if (s === 0) { stopClock(); finish(); }
  };
  clock = setInterval(tick, 1000); tick();
  return h("div", { class: "page test" },
    h("p", { class: "clock" }, left, h("span", { class: "soft" }, empty ? `${empty} empty` : "Nothing is empty"), h("span", { class: "grow" }),
      h("details", {}, h("summary", { class: "button" }, "Finish"), h("p", {}, empty ? `${empty} are still empty. ` : "", h("button", { class: "primary", onclick: finish }, "Finish and see the result")))),
    h("fieldset", {}, h("legend", {}, h("small", {}, `Question ${n + 1} of ${items.length}`), asked(i.ask)),
      i.options.map((o, k) => h("label", { class: i.chosen === k ? "on" : "" }, h("input", { type: "radio", name: "option", value: k, checked: i.chosen === k, onchange: () => save({ chosen: k }) }), h("b", {}, "ABCD"[k]), o))),
    h("p", { class: "go" }, h("button", { disabled: n === 0, onclick: () => redraw(n - 1) }, "Previous"), h("button", { class: "primary", disabled: n === items.length - 1, onclick: () => redraw(n + 1) }, "Next"),
      h("label", { class: "later" }, h("input", { type: "checkbox", value: "later", checked: i.later, onchange: (e) => save({ later: e.target.checked }) }), "Look at it again later")),
    h("nav", { class: "numbers", "aria-label": "Questions" }, items.map((x, k) => h("button", { class: `${x.chosen !== null ? "on" : ""} ${x.later ? "later" : ""}`, "aria-current": k === n && "true", "aria-label": `Question ${k + 1}, ${x.chosen === null ? "empty" : "answered"}${x.later ? ", to look at later" : ""}`, onclick: () => redraw(k) }, String(k + 1)))));
}

// ---- are you ready? ----
function readyBox(c) {
  const box = h("section", { class: "way" }, h("h2", {}, "Are you ready?"));
  (async () => {
    test = await get(`/api/test/${c.id}`);
    const draw = () => {
      const { pass, top } = test.ready, go = pass.every((x) => x.ok), best = top.every((x) => x.ok);
      box.replaceChildren(h("h2", {}, "Are you ready?"),
        h("p", {}, best ? "Yes, and with room to spare for a very high mark. Book it." : go ? "Yes. You can book the exam. For a very high mark, the same list with higher numbers is below." : `Not yet: ${pass.filter((x) => !x.ok).length} of ${pass.length} are missing. These are careful margins, and not a promise.`),
        h("ul", { class: "ready" }, (go ? top : pass).map((x) => h("li", { class: x.ok ? "done" : "" }, icon(x.ok ? "check" : "target"), h("div", {}, h("b", {}, x.what),
          x.tick ? h("label", {}, h("input", { type: "checkbox", checked: x.ok, onchange: async (e) => { if (await testDo({ do: "outside", done: e.target.checked })) draw(); } }), " I have done it and passed it")
            : h("small", {}, `Now: ${x.now}`))))));
    };
    draw();
  })();
  return box;
}

// ---- the questions that you missed, one at a time ----
function missedPage() {
  const page = h("div", { class: "page test" }, h("h1", {}, "Questions that you missed")), c = missed.card;
  if (!c) { page.append(h("p", {}, missed.waiting ? `Nothing more for today. ${missed.waiting} will come back in the next days.` : "Nothing is waiting. What you miss in a timed test comes here."), h("p", { class: "go" }, h("a", { class: "button", href: "#/review" }, "Back to Review"))); return page; }
  const after = h("div", { role: "status" });
  const answer = async (o, label) => {
    const r = await send("/api/missed", { test: c.test, id: c.id, answer: o });
    if (r.error) return;
    for (const l of page.querySelectorAll("fieldset label")) { l.querySelector("input").disabled = true; if (l.dataset.text === r.right) l.classList.add("good"); }
    if (!r.ok) label.classList.add("bad");
    const next = h("button", { class: "primary", onclick: async () => { missed = await get("/api/missed"); state = await get("/api/state"); $main.replaceChildren(missedPage()); drawMachine(); } }, r.left ? "Next" : "Finish");
    after.replaceChildren(h("p", {}, h("b", {}, r.ok ? "Right. " : "Not that one. "), r.why, " ", h("a", { href: `#/room/${r.room}` }, find(r.room).title)), h("p", { class: "go" }, next));
    next.focus();
  };
  page.append(h("p", { class: "soft" }, `${c.title} · ${missed.left} for today`), h("fieldset", {}, h("legend", {}, asked(c.ask)), c.options.map((o, k) => { const l = h("label", { "data-text": o }, h("input", { type: "radio", name: "option", onchange: () => answer(o, l) }), h("b", {}, "ABCD"[k]), o); return l; })), after);
  return page;
}

// ---- the practical exercises ----
const FORMS = { match: "Match", order: "Put in order", table: "Fill the table", lines: "Find the lines", map: "Place on the drawing" };
const exerciseRows = (list) => list.length > 0 && h("section", {}, h("h2", {}, "Exercises"), h("p", { class: "soft" }, "Small situations to decide, like the practical part of an exam. Each piece that is right gives its part of the points."),
  h("ul", { class: "rows small" }, list.map((e) => h("li", {}, icon(e.last >= 80 ? "check" : "target"), h("div", {}, h("b", {}, h("a", { href: `#/exercise/${e.id}` }, e.title)), h("small", {}, FORMS[e.form])), h("span", { class: "soft count" }, e.last === null ? "" : `${e.last} %`)))));

function exercisePage() {
  const x = exercise, c = certOf(x.certs[state.route?.id] ? state.route.id : Object.keys(x.certs)[0]), said = h("div", { role: "status" });
  const list = exercises.filter((e) => e.certs[c.id]), next = list[list.findIndex((e) => e.id === x.id) + 1];
  const select = (label, options, k) => h("select", { "aria-label": label, "data-gap": k }, h("option", { value: "" }, "Choose…"), options.map((o) => h("option", { value: o }, o)));
  let order = x.items, k = 0, read;
  const body = h("div", { class: `exercise ${x.form}` });
  if (x.form === "match" || x.form === "map") {
    if (x.drawing) body.append(h("pre", {}, h("code", {}, x.drawing)));
    body.append(h("ul", {}, x.gaps.map((g, i) => h("li", {}, h("span", {}, x.form === "map" ? `${"①②③④⑤⑥⑦⑧⑨⑩"[i]} ${g}` : g), select(g, x.options, i)))));
  } else if (x.form === "table") {
    body.append(h("table", {}, h("thead", {}, h("tr", {}, x.head.map((t) => h("th", { scope: "col" }, t)))), h("tbody", {}, x.rows.map((r, n) => h("tr", {}, r.map((cell, m) => h("td", {}, cell.of ? select(`${x.head[m]}, row ${n + 1}`, cell.of, k++) : cell)))))));
  } else if (x.form === "lines") {
    body.append(h("p", { class: "soft" }, `Choose ${x.count} lines. A wrong one takes points away.`), h("ul", {}, x.lines.map((l, i) => h("li", {}, h("label", {}, h("input", { type: "checkbox", value: i + 1 }), h("code", {}, l))))));
    read = () => [...body.querySelectorAll("input:checked")].map((i) => Number(i.value));
  } else {
    const draw = (focus) => {
      const move = (i, d) => () => { const o = [...order]; [o[i], o[i + d]] = [o[i + d], o[i]]; order = o; draw([i + d, d]); };
      body.replaceChildren(h("ol", {}, order.map((t, i) => h("li", {}, h("span", {}, t), h("button", { disabled: i === 0, "aria-label": `Move up: ${t}`, "data-at": `${i},-1`, onclick: move(i, -1) }, "↑"), h("button", { disabled: i === order.length - 1, "aria-label": `Move down: ${t}`, "data-at": `${i},1`, onclick: move(i, 1) }, "↓")))));
      if (focus) { const [i, d] = focus; (body.querySelector(`[data-at="${i},${d}"]:not(:disabled)`) ?? body.querySelector(`[data-at="${i},${-d}"]`)).focus(); }
    };
    draw(); read = () => order;
  }
  read ??= () => [...body.querySelectorAll("select")].map((s) => s.value);
  const pieces = () => (x.form === "lines" ? [...body.querySelectorAll("li")] : x.form === "order" ? [...body.querySelectorAll("li")] : [...body.querySelectorAll("select")]);
  const paint = (marks) => pieces().forEach((p, i) => { const ok = x.form === "lines" ? marks.find(([n]) => n === i + 1)?.[1] : marks[i]; p.classList.toggle("good", ok === true); p.classList.toggle("bad", ok === false); });
  const showSolution = (s) => {
    if (x.form === "lines") { for (const i of body.querySelectorAll("input")) i.checked = s.right.includes(Number(i.value)); paint(s.right.map((n) => [n, true])); }
    else { if (x.form === "order") { order = s.right; body.querySelectorAll("li span").forEach((e, i) => { e.textContent = order[i]; }); } else body.querySelectorAll("select").forEach((e, i) => { e.value = s.right[i]; }); paint(s.right.map(() => true)); }
    said.replaceChildren(h("div", { html: s.why }), h("p", { class: "go" }, next && h("a", { class: "button primary", href: `#/exercise/${next.id}` }, `Next: ${next.title}`), h("a", { class: "button", href: `#/room/${x.room}` }, `The room: ${find(x.room).title}`)));
  };
  const check = async () => {
    const r = await send(`/api/exercise/${x.id}`, { do: "check", answer: read() });
    if (r.error) return;
    paint(r.each);
    if (r.score === 100) { showSolution(r); said.prepend(h("p", {}, h("b", {}, "All of it is right."))); return; }
    said.replaceChildren(h("p", {}, h("b", {}, `${r.score} %. `), "What is right is in green. Change the rest and check again."), h("p", {}, h("button", { class: "quiet", onclick: async () => { const s = await send(`/api/exercise/${x.id}`, { do: "solution" }); if (!s.error) showSolution(s); } }, "Show me the solution")));
  };
  return h("div", { class: "page" }, h("p", {}, h("a", { href: `#/certs/${c.id}` }, c.name)), h("h1", {}, x.title), h("div", { html: x.text }), body, h("p", { class: "go" }, h("button", { class: "primary", onclick: check }, "Check")), said);
}
