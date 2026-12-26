// The timed tests: as many questions as the real exam, with the weight that each domain has there. No files or network here.
import { createHash } from "node:crypto";
import { shuffle } from "./content.js";

// A question of the bank: [point, room, ask, right, wrong, wrong, wrong, why]. Its name is the hash of its text.
export const idOf = (q) => createHash("sha256").update(q[2]).digest("hex").slice(0, 10);
const byId = (bank) => new Map(bank.questions.map((q) => [idOf(q), q]));
const options = (q, item) => item.order.map((i) => q[3 + i]);
const percent = ([right, total]) => (total ? (100 * right) / total : 0);

// Of each domain, first the questions that you have seen the fewest times.
export function begin(bank, seen = {}, now = Date.now()) {
  const times = (q) => seen[idOf(q)] ?? 0;
  const picked = bank.domains.flatMap(([n, , count]) => shuffle(bank.questions.filter((q) => q[0].startsWith(`${n}.`))).sort((a, b) => times(a) - times(b)).slice(0, count));
  return { startedAt: now, endsAt: now + bank.minutes * 60_000,
    items: shuffle(picked).map((q) => ({ id: idOf(q), order: shuffle([0, 1, 2, 3]), chosen: null, later: false, seen: times(q) > 0 })) };
}

// What the browser may see while the clock runs: never which one is right.
export function view(bank, test) {
  const all = byId(bank);
  return { endsAt: test.endsAt, items: test.items.map((i) => { const q = all.get(i.id); return { ask: q?.[2] ?? "This question is not in the bank any more.", options: q ? options(q, i) : [], chosen: i.chosen, later: i.later }; }) };
}

export function mark(bank, test, now = Date.now()) {
  const all = byId(bank), items = test.items.filter((i) => all.has(i.id)), domains = {}, wrong = [], fresh = [0, 0];
  for (const i of items) {
    const q = all.get(i.id), ok = i.order[i.chosen] === 0, d = (domains[q[0].split(".")[0]] ??= [0, 0]);
    d[1]++;
    if (!i.seen) fresh[1]++;
    if (ok) { d[0]++; if (!i.seen) fresh[0]++; }
    else wrong.push({ id: i.id, point: q[0], room: q[1], ask: q[2], right: q[3], chosen: i.chosen === null ? null : options(q, i)[i.chosen], why: q[7] });
  }
  const used = Math.min(now, test.endsAt) - test.startedAt;
  return { at: new Date(now).toISOString(), minutes: Math.max(1, Math.round(used / 60_000)), left: Math.floor((test.endsAt - test.startedAt - used) / 60_000),
    right: items.length - wrong.length, total: items.length, domains, fresh, wrong };
}

// ---- the questions that you missed come back after 1, 3 and 10 days, without a clock ----
const DAY = 86_400_000, STEPS = [1, 3, 10];
export function miss(box, id, now = Date.now()) { box[id] = { step: 0, due: now + STEPS[0] * DAY }; }
export function answered(box, id, ok, now = Date.now()) {
  if (!ok) return miss(box, id, now);
  const step = (box[id]?.step ?? 0) + 1;
  if (step >= STEPS.length) delete box[id];
  else box[id] = { step, due: now + STEPS[step] * DAY };
}
export function card(bank, id) { // one question to answer now
  const q = byId(bank).get(id);
  return q && { id, ask: q[2], options: shuffle(q.slice(3, 7)) };
}
export function correct(bank, id, text) {
  const q = byId(bank).get(id);
  return q && { ok: q[3] === text, right: q[3], why: q[7], room: q[1] };
}

// ---- are you ready? Careful margins, and not a rule that somebody has proved ----
export const GOALS = { pass: { all: 90, domain: 80, practical: 80, left: 10 }, top: { all: 95, domain: 90, practical: 90, left: 20 } };
export function ready(bank, saved, practicals, goal = GOALS.pass) {
  const last = saved.past.slice(-2), names = Object.fromEntries(bank.domains.map(([n, title]) => [n, title]));
  const scores = last.map((r) => Math.round(percent([r.right, r.total]))), news = last.map((r) => (r.fresh ? percent([r.fresh[1], r.total]) : 100));
  const domains = Object.entries(last.reduce((sum, r) => { for (const [n, [a, b]] of Object.entries(r.domains)) { sum[n] ??= [0, 0]; sum[n][0] += a; sum[n][1] += b; } return sum; }, {}));
  const weak = domains.filter(([, d]) => percent(d) < goal.domain).map(([n, d]) => `${names[n]} (${Math.round(percent(d))} %)`);
  const tried = practicals.filter((p) => p.last !== null), hands = tried.length ? Math.round(tried.reduce((a, p) => a + p.last, 0) / tried.length) : 0;
  const spare = Math.round((goal.left * bank.minutes) / 90); // the goal is written for a test of 90 minutes
  return [
    { what: `Two tests in a row with ${goal.all} % or more`, ok: scores.length === 2 && scores.every((s) => s >= goal.all), now: scores.length ? scores.map((s) => `${s} %`).join(" and ") : "no test yet" },
    { what: "With questions that you had not seen", ok: last.length === 2 && news.every((x) => x >= 50), now: last.length ? `${Math.round(news.at(-1))} % of the last one was new for you` : "no test yet" },
    { what: `No part under ${goal.domain} %`, ok: last.length === 2 && !weak.length, now: !last.length ? "no test yet" : weak.length ? weak.join(", ") : "all of them are over it" },
    ...(practicals.length ? [{ what: `The exercises, all of them, with ${goal.practical} % or more`, ok: tried.length === practicals.length && hands >= goal.practical, now: `${tried.length} of ${practicals.length} done${tried.length ? `, ${hands} %` : ""}` }] : []),
    { what: `${spare} minutes left at the end`, ok: last.length === 2 && last.every((r) => (r.left ?? 0) >= spare), now: last.length ? last.map((r) => `${r.left ?? 0}`).join(" and ") + " minutes" : "no test yet" },
    { what: "One test written by somebody else, also passed", ok: !!saved.outside, now: saved.outside ? "you say that it is done" : "say it here when you have done it", tick: true },
  ];
}
