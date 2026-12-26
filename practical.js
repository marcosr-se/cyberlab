// The practical exercises: match, put in order, fill a table, point at lines, place on a drawing. No files or network here.
// They all are the same inside: a list of gaps with one right answer each. So a part that is right gives its part of the points.
import { shuffle } from "./content.js";

export const FORMS = ["match", "order", "table", "lines", "map"];

// The right answers, one for each gap. In "lines", the lines themselves.
export const rights = (x) => (x.form === "order" ? x.items : x.form === "lines" ? x.right.map((n) => x.lines[n - 1])
  : x.form === "table" ? x.rows.flat().filter((c) => c.of).map((c) => c.right) : x.items.map(([, right]) => right));

// What the browser may see: never which one is right.
export function view(x) {
  const all = x.form === "match" || x.form === "map" ? shuffle([...new Set([...rights(x), ...(x.extra ?? [])])]) : null;
  const gaps = { match: () => ({ gaps: x.items.map(([label]) => label), options: all }), map: () => ({ drawing: x.drawing, gaps: x.items.map(([label]) => label), options: all }),
    order: () => { let items = shuffle(x.items); if (items.every((t, i) => t === x.items[i])) items = items.reverse(); return { items }; },
    lines: () => ({ lines: x.lines, count: x.right.length }),
    table: () => ({ head: x.head, rows: x.rows.map((r) => r.map((c) => (c.of ? { of: shuffle(c.of) } : c))) }) };
  return { id: x.id, title: x.title, form: x.form, room: x.room, ...gaps[x.form]() };
}

// answer: the texts, in the order of the gaps. In "lines", the numbers of the lines.
export function mark(x, answer) {
  const right = rights(x), given = Array.isArray(answer) ? answer : [];
  let each, good;
  if (x.form === "lines") {
    const chosen = [...new Set(given)].filter((n) => Number.isInteger(n) && x.lines[n - 1] !== undefined);
    each = chosen.map((n) => [n, x.right.includes(n)]); // a wrong line takes away what a good one gives: pointing at all of them is not an answer
    good = Math.max(0, each.filter(([, ok]) => ok).length - each.filter(([, ok]) => !ok).length);
  } else { each = right.map((r, i) => given[i] === r); good = each.filter(Boolean).length; }
  return { score: Math.round((100 * good) / right.length), each };
}
export const solution = (x) => ({ right: x.form === "lines" ? x.right : rights(x), why: x.why });

// Is the exercise well made? The tests use it.
export function problems(x) {
  const bad = [], r = rights(x), say = (ok, text) => ok || bad.push(`${x.id}: ${text}`);
  say(FORMS.includes(x.form), "unknown form"); say(x.title && x.text && x.why && x.room && Object.keys(x.certs ?? {}).length, "something is missing");
  say(r.length >= 3 && r.length <= 12, `${r.length} gaps`);
  if (x.form === "order") say(new Set(x.items).size === x.items.length, "two equal steps");
  if (x.form === "lines") say(x.right.every((n) => x.lines[n - 1]) && new Set(x.lines).size === x.lines.length && x.lines.length >= 2 * r.length, "lines");
  if (x.form === "table") say(x.rows.every((row) => row.length === x.head.length) && x.rows.flat().every((c) => !c.of || (c.of.includes(c.right) && new Set(c.of).size === c.of.length && c.of.length > 1)), "a cell");
  if (x.form === "map") say(x.items.every((_, i) => x.drawing.includes("①②③④⑤⑥⑦⑧⑨⑩"[i])), "a number is not in the drawing");
  if (x.extra) say(!x.extra.some((e) => r.includes(e)), "an extra option that is right");
  say(mark(x, solution(x).right).score === 100, "its own solution is not right"); say(mark(x, []).score === 0, "an empty answer gives points");
  return bad;
}
