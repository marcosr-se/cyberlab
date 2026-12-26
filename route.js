// The short way to one certification: the rooms of its programme, the ones that teach a tool that those use, and nothing else.
// What a skipped room would have taught comes in two forms: a command with its description, and a reminder of two lines.
import { parse, code, typed, taskTexts } from "./tools/taught.js";

const teaches = new WeakMap(); // room object → Map(command → Map(option or "" → [usage, what it does]))
function lessonsOf(room) {
  if (!teaches.has(room)) {
    const m = new Map();
    for (const [usage, what, kind] of room.commands) if (kind !== "code") for (const [name, options] of parse(usage)) {
      if (!m.has(name)) m.set(name, new Map());
      for (const o of ["", ...options]) if (!m.get(name).has(o)) m.get(name).set(o, [usage, what]);
    }
    teaches.set(room, m);
  }
  return teaches.get(room);
}
const uses = new WeakMap(); // room object → every [command, option] that the student needs in it
function usesOf(room, names) {
  if (!uses.has(room)) {
    const found = new Map();
    for (const [name, options] of code([...taskTexts(room).map(([, text]) => text ?? ""), typed(room.text)].join("\n")).flatMap(parse))
      if (names.has(name)) for (const o of ["", ...options]) found.set(`${name} ${o}`, [name, o]);
    uses.set(room, [...found.values()]);
  }
  return uses.get(room);
}

// rooms: all the built ones, in the order of the map. base: the rooms that teach a whole tool, and not one option of it.
export function shortRoute(rooms, cert, base) {
  const byId = new Map(rooms.map((r) => [r.id, r])), names = new Set(rooms.flatMap((r) => [...lessonsOf(r).keys()]));
  const before = (r, seen = new Set()) => { for (const n of r.needs) if (byId.has(n) && !seen.has(n)) { before(byId.get(n), seen); seen.add(n); } return seen; };
  const inside = new Set(["rules", ...cert.points.flatMap(([, ids]) => ids.split(" "))].filter((id) => byId.has(id))), cards = {};
  const has = (id, [name, o]) => lessonsOf(byId.get(id)).get(name)?.has(o);
  for (let again = true; again;) {
    again = false;
    for (const id of [...inside]) {
      const r = byId.get(id), earlier = rooms.filter((x) => before(r).has(x.id)).map((x) => x.id), lost = new Map();
      for (const need of usesOf(r, names)) {
        if (has(id, need) || earlier.some((e) => inside.has(e) && has(e, need))) continue;
        const teacher = earlier.find((e) => has(e, need));
        if (!teacher) continue; // the test of the one rule already looks for these
        if (base.includes(teacher) || r.mode.includes("G")) { inside.add(teacher); again = true; } // an exam asks for whole rooms, and not for a card
        else { const card = lessonsOf(byId.get(teacher)).get(need[0]).get(need[1]); lost.set(card[0], card); }
      }
      cards[id] = [...lost.values()];
    }
  }
  const list = rooms.filter((r) => inside.has(r.id));
  return { rooms: list.map((r) => r.id), hours: list.reduce((a, r) => a + r.hours, 0), cards: Object.fromEntries(Object.entries(cards).filter(([, c]) => c.length)) };
}
