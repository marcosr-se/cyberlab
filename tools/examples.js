// Follows a lesson as a student does: types its examples in a real terminal, in order, and the solution of each question
// where the question appears. `npm run verify` uses it, and leaves what the terminal showed in tools/seen/<room>.log
import fs from "node:fs";
import path from "node:path";
import { PROMPT, kind, normalise } from "../content.js";
import { parse } from "./taught.js";

const ANSI = /\x1b\][^\x07\x1b]*(?:\x07|\x1b\\)|\x1b\[[0-9;?<>=]*[ -/]*[@-~]|\x1b[()][A-Z0-9]|\x1b[=>78M]|[\x07\x0f]/g;
const READY = /(?:^|\n)(?:[^\n]*[\w-]+@[\w-]+:[^\n]*[$#]|PS [^\n]*>|>>>) $/;
const ERROR = /command not found|no such file|(?:^|: )cannot (?:access|open|stat|find)|(?<!\()permission denied|(?<!no )syntax error|invalid option|unrecognized|not recognized|^usage:|could not resolve|broken pipe|traceback|not permitted|quitting!/i;
// A command that only shows files can show a record that speaks of an error. There, only what the tool or the shell says about itself counts.
const SHOWS = /^(?:cat|head|tail|column|grep) [^|;&<>`$]*$/;
export function failure(command, shown, lesson = "") {
  const own = SHOWS.test(command) && new RegExp(`^(?:-?bash|${command.split(" ")[0]}): `);
  return shown.split("\n").slice(1).find((l) => ERROR.test(l) && (!own || own.test(l)) && !lesson.includes(l.trim()));
}
// Programs that wait for somebody, and the key that leaves them.
const LEAVE = [[/^cryptsetup (?:open|luksRemoveKey|erase) /, "\x03"], [/^(?:less|man) |\| *less(?: -\w+)*$/, "q"], [/^nano /, "\x18"], [/^(?:cat|nc .*)$/, "\x03"], [/^ssh /, "\x03"]];

export const clean = (s) => s.replace(ANSI, "").replace(/\r+\n/g, "\n").replace(/[^\n]*\r(?!\n)/g, "");

export function typist(stream, { patience = 30_000 } = {}) {
  let out = "";
  stream.on("data", (d) => {
    out += d;
    if (String(d).includes("\x1b[6n")) stream.write("\x1b[1;1R"); // "where is the cursor?": a real terminal answers
  });
  const wait = (ms) => new Promise((r) => setTimeout(r, ms));
  const until = async (ready, ms) => { for (const t = Date.now(); !ready() && Date.now() - t < ms;) await wait(60); return ready(); };
  const back = () => READY.test(clean(out));
  return {
    ready: () => until(back, patience),
    async type(command) {
      const leave = LEAVE.find(([re]) => re.test(command))?.[1];
      out = "";
      stream.write(command + "\r");
      let asked = 0;
      const done = () => {
        if (/password[^\n]*:\s*$/i.test(clean(out)) && asked < 3) { asked++; const seen = out; out = ""; stream.write("harbour\r"); out = seen + "\n"; }
        return back();
      };
      let ended = await until(done, leave ? 2000 : /^guard /.test(command) ? 180_000 : patience); // a scanner needs its time
      const shown = clean(out);
      if (!ended) for (const key of [leave ?? "\x03", "n", "\x03", "\x04"]) { stream.write(key); if ((ended = await until(back, 1500))) break; }
      if (command === "python3") { stream.write("\x04"); out = ""; await until(back, 2000); } // the lesson goes on in the shell
      return { shown, ended: ended && (leave !== undefined || READY.test(shown)) };
    },
  };
}

// The lesson as a list of things to do, in order: { prompt, command } for an example, { task } where a question goes, and
// { file, text } when the lesson opens nano and then shows the program to write in it.
export function script(lesson) {
  let lang = null, file, text;
  return lesson.split("\n").flatMap((l) => {
    const fence = l.match(/^```(\w*)/);
    if (fence) {
      lang = lang === null ? fence[1] : null;
      const written = lang === null && text ? [{ file, text }] : [];
      if (written.length) file = undefined;
      text = undefined;
      return written;
    }
    if (lang !== null && (text || (file && (l.startsWith("#!") || lang === "python")))) { text = (text ?? "") + l + "\n"; return []; }
    if (lang === null) file = l.match(/`nano (\S+)`.*paste/)?.[1] ?? file;
    if (lang === null) return /^\[\[([\w-]+)\]\]$/.test(l) ? [{ task: l.slice(2, -2) }] : [];
    const prompt = l.match(PROMPT)?.[0] ?? "", command = l.slice(prompt.length);
    if (!command.trim() || !(prompt || lang === "run")) return [];
    file = command.match(/^nano (\S+)$/)?.[1];
    return [{ prompt, command }];
  });
}

// The commands of a solution that can be typed as they are. The ones with a gap, such as <address> or PORT, are left out.
export function solution(task, names) {
  if (/`ssh /.test(task.solution)) return []; // the rest happens on another machine
  const text = task.solution ?? "", blocks = [...text.matchAll(/^```(\w*)\n([\s\S]*?)^```/gm)].filter((m) => m[1] !== "python").flatMap((m) => m[2].split("\n"));
  return [...blocks, ...[...text.replace(/^```[\s\S]*?^```/gm, "").matchAll(/`([^`\n]+)`/g)].map((m) => m[1])]
    .filter((c) => c.trim().includes(" ") && names.has(parse(c)[0]?.[0]) && !/^ssh |…|:$/.test(c) && !/<[^>|]+>|\b[A-Z]{3,}\b(?!['"._])/.test(c.replace(/'[^']*'|"[^"]*"/g, (q) => (/<[^>]+>/.test(q) ? "<gap>" : ""))));
}

// The Python program of a solution, when the question says "Write `name.py`" or "Finish `name.py`".
export function program(task) {
  const text = task.solution?.match(/^```python\n(\S[\s\S]*?)^```/m)?.[1], file = task.ask.match(/(?:Write|Finish) `([\w-]+\.py)`/)?.[1];
  return text && file ? { file, text } : null;
}

export async function follow(room, live, names, open, options) {
  const lesson = fs.readFileSync(path.join(room.dir, "lesson.md"), "utf8"), tabs = {}, wrong = [], doubts = [];
  let log = `${room.title} (${room.id})\n`, typed = 0;
  const type = async (where, command, what) => {
    if (!tabs[where.label]) {
      const { stream } = await open(where, 120, 40);
      tabs[where.label] = { stream, ...typist(stream, options) };
      await tabs[where.label].ready();
    }
    const { shown, ended } = await tabs[where.label].type(command);
    typed++;
    log += `\n--- ${what} [${where.label}]\n${shown.slice(0, 6000)}\n`;
    const error = failure(command, shown, lesson);
    return { shown, problem: !ended ? `did not end: ${command}` : error ? `${command} → ${error.trim()}` : "" };
  };
  for (const { task: id, prompt, command, file, text } of script(lesson)) {
    const save = (p) => type(room.terminals[0], `echo ${Buffer.from(p.text).toString("base64")} | base64 -d > ${p.file}`, `writing ${p.file}`);
    if (file) { await save({ file, text }); continue; }
    if (!id) {
      const { problem } = await type(room.terminals.find((t) => prompt.startsWith(t.label)) ?? room.terminals[0], command, "example");
      if (problem) wrong.push(problem);
      continue;
    }
    const task = room.tasks.find((t) => t.id === id);
    if (kind(task) !== "answer") continue;
    const right = task.key ? [live[task.key]] : task.answers, commands = solution(task, names), code = program(task);
    if (code) { await save(code); if (!commands.some((c) => c.includes(code.file))) commands.push(`python3 ${code.file}`); }
    let all = "";
    // A solution with a gap to fill, or in several steps, cannot work or show the answer by itself.
    const whole = code ? true : !/<[^>]+>|…|[A-Z]{3,}[/`]|and then|```(?:java|python)|password/.test(task.solution);
    const where = room.terminals.find((t) => t.side === task.side) ?? room.terminals.find((t) => task.side === "detect" && t.container === "target") ?? room.terminals[0];
    for (const c of commands) { const { shown, problem } = await type(where, c, `solution of ${id}`); all += shown; if (problem) (whole ? wrong : doubts).push(`${id}: ${problem}`); }
    if (commands.some((c) => /^cd [^&]+$/.test(c))) await type(where, "cd -", `back from ${id}`);
    if (whole && commands.length && !right.some((a) => normalise(all).includes(normalise(a)))) doubts.push(`${id}: the answer (${right[0]}) is not on the screen`);
  }
  for (const t of Object.values(tabs)) t.stream.destroy();
  return { typed, wrong, doubts, log: log + (doubts.length ? `\nDOUBTS\n${doubts.join("\n")}\n` : "") };
}
