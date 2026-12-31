"use strict";
// Before the first room: six questions, and the certification that fits the answers. The rules are few and fixed, and a test tries every combination.
const QUESTIONS = [
  { ask: "What have you done until now?", options: ["Nothing yet. I have never opened a terminal", "I study or work with computers, but not in security", "I know the basics of security", "I already work in security"] },
  { ask: "What are you looking for?", options: ["A first job in security", "To learn all of it, from zero to expert", "To do my present job better", "I am curious, and I do not know yet"] },
  { ask: "Which of these would you enjoy most?", options: ["Getting into a system, with permission, and explaining how I did it", "Reading records to catch somebody who has got in", "Reading the code of a program to find its flaw", "Protecting what a company has in the cloud", "Deciding what a company must protect, and checking its rules", "I do not know yet"] },
  { ask: "Which exam would you choose?", options: ["Questions with four answers, and a clock", "One or several days working on machines, and a report", "A small one first, because I have no experience", "I do not mind"] },
  { ask: "Can you program?", options: ["No", "A little", "Yes, I write programs often"] },
  { ask: "How many hours a week can you study?", options: ["About 3", "About 7", "About 15", "25 or more"] },
];
const WEEKLY = [3, 7, 15, 25];
// For each kind of work: the exams in order, for who prefers questions, machines, or has no preference.
const LADDERS = [
  { questions: ["secplus", "pentestplus"], machines: ["ejpt", "cpts", "oscp"], any: ["secplus", "ejpt", "cpts"] },
  { questions: ["secplus", "cysa", "sc200"], machines: ["sal1", "btl1", "cdsa"], any: ["secplus", "btl1", "cdsa"] },
  { machines: ["cwes", "oswe", "cwee"] },
  { questions: ["secplus", "awssec"] },
  { questions: ["secplus"] },
  { questions: ["secplus"], machines: ["ejpt"], any: ["secplus"] },
];
const REASONS = {
  cc: "It is the smallest one. It is for people without experience, and it lets you see what an exam is like.",
  secplus: "It touches a little of everything, so it is a good base before you choose a side.",
  ejpt: "It is practical and made for beginners: you work on machines instead of choosing answers.",
  cpts: "You attack a whole company for several days, and you write the report. It is close to the real work.",
  oscp: "It is a long and hard practical exam. It comes when you have many machines behind you.",
  pentestplus: "It is about attacking with permission, and it is an exam of questions.",
  cwes: "It is about attacking web applications, which is the part closest to programming.",
  oswe: "They give you the code of the applications, and you have to find how to break them.",
  cwee: "It is the expert level of web applications, with code and without it.",
  sal1: "It is a first practical exam of defence, with a simulated alert room.",
  cysa: "It goes after Security+, and it is about finding and stopping attacks.",
  btl1: "You investigate one whole incident, with the records and the tools of a defender.",
  cdsa: "You investigate attacks on several networks for days, and you write the report.",
  sc200: "It is about the defence tools of Microsoft. It is useful if your company uses them.",
  awssec: "It is about protecting what is in the cloud of Amazon. It expects experience, so it is not a first exam.",
};

function fits([who, why, like, how, code]) {
  const l = LADDERS[like], wanted = ["questions", "machines", "questions", "any"][how];
  let list = [...(l[wanted] ?? l.any ?? l.questions ?? l.machines)];
  if (who < 2 && (why === 0 || like === 5 && how !== 1) && !list.includes("secplus")) list.unshift("secplus");
  if (who < 2 && how === 2) list.unshift("cc");
  const easy = who === 3 ? ["ejpt", "sal1", "secplus"] : who === 2 ? ["ejpt", "sal1"] : [];
  const rest = list.filter((id) => !easy.includes(id));
  if (rest.length) list = rest;
  const notes = [];
  if (like === 2 && how !== 1 && how !== 3) notes.push("The exams about code are all practical. There is none with only questions.");
  if (like === 2 && code === 0) notes.push("For this kind of work you need to read code. Python is taught here from the beginning, but the applications of the lab are in Java: learn the basics of it first.");
  if (like === 3 && how === 1) notes.push("The exam about the cloud in this list has questions, and not machines.");
  if (like === 4) notes.push("The next exams about rules and risk usually ask for years of work, and they are not in this lab.");
  if (like === 4 && how === 1) notes.push("In this kind of work the exams have questions, and not machines.");
  if (like === 0 && code === 2) notes.push("You write programs, so look at CWES too. It is about attacking web applications.");
  if (like === 5) notes.push("You do not have to choose a side now. After the first rooms of attack and defence you will know which one you like.");
  if (who === 3 && list[0] === "secplus") notes.push("You may already know most of it. Take it only if somebody asks you for the title.");
  return { list: list.slice(0, 3), notes, all: why === 1 };
}

let given = [];
async function saveStart(answers) {
  await fetch("/api/start", { method: "POST", body: JSON.stringify({ answers }) });
  state.start = answers;
}
const skipStart = async () => { await saveStart("skipped"); if (location.hash === "#/" || !location.hash) await route(); else location.hash = "#/"; };
function showStart() { $main.replaceChildren(startPage()); $main.scrollTop = 0; $main.querySelector("h1").focus(); }

function startPage() { return Array.isArray(state.start) ? resultPage(state.start) : questionPage(); }
function questionPage() {
  const n = given.length, q = QUESTIONS[n];
  const choose = async (i) => { given.push(i); if (given.length === QUESTIONS.length) { await saveStart(given); given = []; } showStart(); };
  return h("div", { class: "page start" },
    n === 0 && h("p", { class: "soft" }, "Welcome. A certification is an exam that shows others what you know. There are many, and each one fits a different person. Answer six questions and see which one fits you. No answer is wrong."),
    h("p", { class: "soft" }, `Question ${n + 1} of ${QUESTIONS.length}`), bar(n, QUESTIONS.length, `${n} of ${QUESTIONS.length} answered`),
    h("h1", { tabindex: "-1" }, q.ask),
    h("ul", {}, q.options.map((o, i) => h("li", {}, h("button", { onclick: () => choose(i) }, o)))),
    h("p", { class: "go" }, n > 0 && h("button", { onclick: () => { given.pop(); showStart(); } }, "Back"),
      h("button", { class: "quiet", onclick: skipStart }, "Skip this and see the rooms")));
}

function howLong(rooms, weekly) {
  const hours = Math.round(rooms.filter((r) => !finished(r)).reduce((a, r) => a + r.hours, 0)), weeks = Math.ceil(hours / weekly);
  if (!hours) return "You have finished all its rooms.";
  return `${rooms.length} rooms, about ${time(hours)} left. At ${weekly} hours a week, ${weeks < 9 ? `${weeks} ${weeks === 1 ? "week" : "weeks"}` : `about ${Math.round(weeks / 4.35)} months`}.`;
}
function resultPage(answers) {
  const { list, notes, all } = fits(answers), weekly = WEEKLY[answers[5]], found = list.map((id) => certs.groups.flatMap((g) => g.certs).find((c) => c.id === id)), [first, ...next] = found;
  const everything = async () => { if (state.route) await follow(null); location.hash = "#/"; };
  const ready = state.rooms.filter((r) => r.ready);
  return h("div", { class: "page start" },
    h("p", { class: "soft" }, all ? "The first exam that fits you" : "The certification that fits you"), h("h1", { tabindex: "-1" }, first.name),
    h("p", { class: "soft" }, `${first.by} · ${first.format}`), h("p", {}, REASONS[first.id]),
    all && h("section", { class: "way" }, h("h2", {}, "You want to learn all of it"),
      h("p", {}, "So follow the whole map, from the first room to the last. The exams are steps on that way, and not the goal. ", howLong(ready, weekly)),
      h("p", { class: "go" }, h("button", { class: "primary", onclick: everything }, "Begin the whole map"))),
    h("section", { class: "way" }, h("h2", {}, all ? "If you only want the exam" : "Your route"),
      h("p", {}, howLong(first.route.rooms.map(find), weekly), " Only the rooms that this exam needs, in order."),
      h("p", { class: "go" }, h("button", { class: all ? "" : "primary", onclick: () => follow(first.id) }, `Follow the route of ${first.name}`),
        h("a", { class: "button", href: `#/certs/${first.id}` }, "What it asks for"),
        !all && h("button", { onclick: everything }, "See every room"))),
    next.length > 0 && h("section", {}, h("h2", {}, "And after it"), h("ol", { class: "rows" }, next.map((c) => h("li", {}, h("div", {}, h("b", {}, h("a", { href: `#/certs/${c.id}` }, c.name)), h("small", {}, `${c.by} · ${c.format}`), REASONS[c.id]))))),
    notes.map((n) => h("p", {}, n)),
    h("p", { class: "soft" }, "This is advice from six answers, and not a promise. Before you pay for an exam, read its official page, and look at which ones the job offers near you ask for."),
    h("p", { class: "go" }, h("button", { onclick: () => { state.start = null; given = []; showStart(); } }, "Answer again"), h("a", { class: "button", href: "#/certs" }, "All certifications")));
}
