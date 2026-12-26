// The one rule of the lab: nobody needs a command that has not been taught before.
// `commands` in room.json says what each room teaches. This finds every command and option that a lesson, a question,
// a hint or a solution uses, and says which ones are not taught in that room or in the ones before it.
import { PROMPT } from "../content.js";

// Written with one dash but read as one word: "find -name", "nmap -sV".
const WHOLE = new Set(["find", "nmap", "openssl", "java", "tshark", "pwsh", "yara", "ps", "nc", "exiftool"]);
// Parts of the shell itself, taught as ideas in bash-1.
const WORDS = /^(?:do|then|else|if|while|!|done|fi|time|\(|\{)\s+/;
const SKIP = new Set(["spl", "kql", "python", "java", "yaml", "json", "html"]);

// "grep -vc x a.txt | wc -l" → [["grep", ["-v", "-c"]], ["wc", ["-l"]]]
export function parse(text) {
  const plain = text.replace(/'[^']*'|"(?:[^"$]|\$(?!\())*"/g, (q) => (/^.\s*-/.test(q) ? "" : q.replace(/[|;&<>()]/g, "_").replace(/\s+/g, "_")));
  return plain.split(/\|\|?|&&|;|\$\(|\)|`|\n/).flatMap((part) => {
    let s = part.trim().replace(PROMPT, "");
    while (WORDS.test(s)) s = s.replace(WORDS, "");
    const [name, ...rest] = s.split(/\s+/);
    if (!name) return [];
    if (name === "sudo" && rest.length && !rest[0].startsWith("-")) return [["sudo", []], ...parse(rest.join(" "))];
    const options = rest.filter((w) => /^--?[A-Za-z0-9]/.test(w)).flatMap((w) => {
      if (/^-\d+$/.test(w)) return ["-N"];
      if (w.startsWith("--") || WHOLE.has(name) || /^[A-Z][a-z]+-/.test(name)) return [w.replace(/=.*/, "")];
      if (name === "cut" || name === "head" || name === "tail" || name === "strings") return [w.slice(0, 2)]; // -d, -f2 -n14
      return [...w.slice(1)].filter((c) => /[A-Za-z]/.test(c)).map((c) => `-${c}`);
    });
    return [[name, options]];
  });
}

export const code = (md) => [...md.matchAll(/^```(\w*)\n([\s\S]*?)^```/gm)].filter((m) => !SKIP.has(m[1])).map((m) => m[2])
  .concat([...md.replace(/^```[\s\S]*?^```/gm, "").matchAll(/`([^`\n]+)`/g)].map((m) => m[1].replaceAll("\\|", "|")));

function learn(known, room) {
  for (const [usage, , kind] of room.commands) if (kind !== "code") for (const [name, options] of parse(usage)) {
    if (!known.has(name)) known.set(name, new Set());
    for (const o of options) known.get(name).add(o);
  }
  return known;
}

export function untaught(rooms, texts) {
  const byId = new Map(rooms.map((r) => [r.id, r])), names = learn(new Map(), { commands: rooms.flatMap((r) => r.commands) }), found = [];
  const before = (r, seen = new Set()) => { for (const n of r.needs) if (byId.has(n) && !seen.has(n)) { before(byId.get(n), seen); seen.add(n); } return seen; };
  for (const r of rooms) {
    const known = [...before(r)].reduce((k, id) => learn(k, byId.get(id)), new Map());
    learn(known, r);
    for (const [where, md] of texts(r)) for (const snippet of code(md)) for (const [name, options] of parse(snippet)) {
      if (!names.has(name)) continue; // a file, a word, something that is not a command
      if (!known.has(name)) found.push(`${r.id} ${where}: ${name}   (${snippet.trim().slice(0, 70)})`);
      else for (const o of options) if (!known.get(name).has(o)) found.push(`${r.id} ${where}: ${name} ${o}   (${snippet.trim().slice(0, 70)})`);
    }
  }
  return [...new Set(found)];
}

// What the student types in a lesson: the lines of a ```run block and what follows a prompt.
export const typed = (lesson) => [...lesson.matchAll(/^```(\w*)\n([\s\S]*?)^```/gm)]
  .flatMap(([, lang, body]) => (lang === "run" ? [body] : body.split("\n").filter((l) => PROMPT.test(l)))).map((s) => "```\n" + s + "\n```").join("\n");

export const taskTexts = (r) => r.tasks.flatMap((t) => [["ask", t.ask], ...(t.hints ?? []).map((h, i) => [`hint ${i + 1}`, h]), ["solution", t.solution ?? t.model]].map(([k, v]) => [`${t.id} ${k}`, v]));
