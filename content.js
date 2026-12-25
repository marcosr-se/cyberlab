// Loads rooms from disk and splits each lesson into text and tasks.
import fs from "node:fs";
import path from "node:path";
import { marked, Marked } from "marked";

const DIR = path.join(import.meta.dirname, "rooms");
const md = (s) => s && marked.parse(s);

// In a lesson, the reader can send an example to the terminal: every line of a ```run block, and whatever
// follows a prompt such as "student@target:~$ " in an example session.
export const PROMPT = /^(?:[\w-]+@[\w-]+:[^$#]*[$#]|PS [^>]*>) /;
const escape = (s) => s.replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[c]);
const button = (s) => `<button type="button" class="try" data-cmd="${escape(s)}">${escape(s)}</button>`;
const lessons = new Marked({ renderer: { link({ href, tokens }) { // another website opens apart: the lesson and its machine stay here
  return `<a href="${escape(href)}"${/^https?:/.test(href) ? ' target="_blank" rel="noreferrer"' : ""}>${this.parser.parseInline(tokens)}</a>`;
}, code({ text, lang }) {
  const lines = text.split("\n").map((l) => {
    const prompt = l.match(PROMPT)?.[0] ?? "", rest = l.slice(prompt.length);
    return rest.trim() && (lang === "run" || prompt) ? escape(prompt) + button(rest) : escape(l);
  });
  return `<pre><code>${lines.join("\n")}</code></pre>`;
} } });

// "## Title" starts a step, and a line with only [[task-id]] is where that question appears.
export function readLesson(text) {
  const [, ...parts] = text.split(/^## (.+)$/m), steps = [];
  for (let i = 0; i < parts.length; i += 2)
    steps.push({ title: marked.parseInline(parts[i]), blocks: parts[i + 1].split(/^\[\[([\w-]+)\]\]$/m)
      .map((part, j) => (j % 2 ? { task: part } : { html: lessons.parse(part) })).filter((b) => b.task || b.html.trim()) });
  return steps;
}

export const catalog = () => JSON.parse(fs.readFileSync(path.join(DIR, "catalog.json"), "utf8"));

export function loadRooms() {
  return catalog().rooms.filter((c) => fs.existsSync(path.join(DIR, c.id, "room.json"))).map((c) => {
    const dir = path.join(DIR, c.id);
    return { ...c, commands: [], ...JSON.parse(fs.readFileSync(path.join(dir, "room.json"), "utf8")), dir,
      steps: readLesson(fs.readFileSync(path.join(dir, "lesson.md"), "utf8")) };
  });
}

// The exercises of other platforms: the ones that each lesson links to, and the blocks of rooms/practice.json.
const PLATFORMS = { "portswigger.net": "PortSwigger", "tryhackme.com": "TryHackMe", "pwn.college": "pwn.college", "academy.hackthebox.com": "HTB Academy", "www.offsec.com": "OffSec", "kc7cyber.com": "KC7", "bots.splunk.com": "Splunk" };
export function outside() {
  const item = (title, url, price) => ({ title, url, price, by: PLATFORMS[new URL(url).hostname] }), seen = new Set();
  const once = (items) => items.filter((i) => !seen.has(i.url) && seen.add(i.url));
  const blocks = JSON.parse(fs.readFileSync(path.join(DIR, "practice.json"), "utf8")).blocks, built = new Set(loadRooms().map((r) => r.id));
  return catalog().rooms.flatMap((r) => {
    const lesson = built.has(r.id) ? fs.readFileSync(path.join(DIR, r.id, "lesson.md"), "utf8") : "";
    const links = once([...lesson.matchAll(/\[([^\]]+)\]\((https:[^)]+)\)/g)].map(([, title, url]) => item(title, url, "free")).filter((i) => i.by && new URL(i.url).pathname.split("/").filter(Boolean).length > 1));
    return [...(links.length ? [{ id: r.id, after: r.id, title: r.title, items: links }] : []),
      ...blocks.filter((b) => b.after === r.id).map((b) => ({ ...b, items: once(b.items.map((i) => (item(...i)))).map((i) => ({ ...i, by: i.by ?? "GitHub" })) }))];
  });
}

export const normalise = (s) => String(s).trim().replace(/\s+/g, " ").toLowerCase();
export const kind = (t) => (t.check ? "check" : t.model ? "explain" : "answer");

// `live` holds the answers the running machine generated for itself.
export function isCorrect(task, answer, live = {}) {
  if (typeof answer !== "string" || !answer.trim()) return false;
  const right = task.key ? [live[task.key]] : task.answers;
  return right.some((a) => a !== undefined && normalise(a) === normalise(answer));
}

// What the answer looks like, so that nobody loses a point because of the format. It never says how long a word is:
// with that, some answers can be guessed.
const SHAPES = [[/^FLAG\{/, "FLAG{…}"], [/^[a-e]$/i, "One letter"], [/^\d+$/, "A number"], [/^\d+(\.\d+){3}$/, "An address: 0.0.0.0"],
  [/^[0-9a-f]{64}$/i, "64 characters"], [/^[\d-]*[T ]?\d\d:\d\d(:\d\d)?Z?$/, (a) => a.replace(/\d/g, "0")], [/^\S+@\S+$/, "An email address"],
  [/^\//, "The whole path: /…"], [/^[\w-]+\.[a-z]{2,4}$/, "Something with a dot: ….…"]];
export function shape(task, live = {}) {
  const right = String((task.key ? live[task.key] : task.answers?.[0]) ?? ""), found = SHAPES.find(([re]) => re.test(right))?.[1] ?? "";
  return typeof found === "function" ? found(right) : found;
}

// What the browser may see: hints one by one, and the solution only when the task is finished.
export function publicTask(task, p = {}, review = false, live = {}) {
  return { id: task.id, side: task.side ?? "learn", points: task.points, ask: md(task.ask), kind: kind(task), shape: shape(task, live),
    done: !!p.done, earned: p.earned ?? 0, revealed: !!p.revealed, text: p.text ?? "",
    hintsTotal: review ? 0 : task.hints?.length ?? 0,
    hints: (review ? [] : task.hints ?? []).slice(0, p.hints ?? 0).map(md),
    solution: p.done ? md(task.model ?? task.solution) : undefined };
}

export function shuffle(list) {
  const a = [...list];
  for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [a[i], a[j]] = [a[j], a[i]]; }
  return a;
}
