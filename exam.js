// The timed test: as many questions as the real exam, with the weight that each domain has there. No files or network here.
import { createHash } from "node:crypto";
import { shuffle } from "./content.js";

// A question of the bank: [point, room, ask, right, wrong, wrong, wrong, why]. Its name is the hash of its text.
export const idOf = (q) => createHash("sha256").update(q[2]).digest("hex").slice(0, 10);
const byId = (bank) => new Map(bank.questions.map((q) => [idOf(q), q]));
const options = (q, item) => item.order.map((i) => q[3 + i]);

// Of each domain, first the questions that you have seen the fewest times.
export function begin(bank, seen = {}, now = Date.now()) {
  const times = (q) => seen[idOf(q)] ?? 0;
  const picked = bank.domains.flatMap(([n, , count]) => shuffle(bank.questions.filter((q) => q[0].startsWith(`${n}.`))).sort((a, b) => times(a) - times(b)).slice(0, count));
  return { startedAt: now, endsAt: now + bank.minutes * 60_000,
    items: shuffle(picked).map((q) => ({ id: idOf(q), order: shuffle([0, 1, 2, 3]), chosen: null, later: false })) };
}

// What the browser may see while the clock runs: never which one is right.
export function view(bank, test) {
  const all = byId(bank);
  return { endsAt: test.endsAt, items: test.items.map((i) => { const q = all.get(i.id); return { ask: q?.[2] ?? "This question is not in the bank any more.", options: q ? options(q, i) : [], chosen: i.chosen, later: i.later }; }) };
}

export function mark(bank, test, now = Date.now()) {
  const all = byId(bank), items = test.items.filter((i) => all.has(i.id)), domains = {}, wrong = [];
  for (const i of items) {
    const q = all.get(i.id), ok = i.order[i.chosen] === 0, d = (domains[q[0][0]] ??= [0, 0]);
    d[1]++;
    if (ok) d[0]++;
    else wrong.push({ point: q[0], room: q[1], ask: q[2], right: q[3], chosen: i.chosen === null ? null : options(q, i)[i.chosen], why: q[7] });
  }
  return { at: new Date(now).toISOString(), minutes: Math.max(1, Math.round((Math.min(now, test.endsAt) - test.startedAt) / 60_000)),
    right: items.length - wrong.length, total: items.length, domains, wrong };
}
