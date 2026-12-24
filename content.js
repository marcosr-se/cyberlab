// Loads rooms from disk and splits each lesson into text and tasks.
import fs from "node:fs";
import path from "node:path";
import { marked } from "marked";

const DIR = path.join(import.meta.dirname, "rooms");
const md = (s) => s && marked.parse(s);

export const catalog = () => JSON.parse(fs.readFileSync(path.join(DIR, "catalog.json"), "utf8"));

export function loadRooms() {
  return catalog().rooms.filter((c) => fs.existsSync(path.join(DIR, c.id, "room.json"))).map((c) => {
    const dir = path.join(DIR, c.id);
    const lesson = fs.readFileSync(path.join(dir, "lesson.md"), "utf8");
    return { ...c, ...JSON.parse(fs.readFileSync(path.join(dir, "room.json"), "utf8")), dir,
      // A line with only [[task-id]] is where that question appears.
      blocks: lesson.split(/^\[\[([\w-]+)\]\]$/m).map((part, i) => i % 2 ? { task: part } : { html: md(part) })
        .filter((b) => b.task || b.html.trim()) };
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

// What the browser may see: hints one by one, and the solution only when the task is finished.
export function publicTask(task, p = {}, review = false) {
  return { id: task.id, side: task.side ?? "learn", points: task.points, ask: md(task.ask), kind: kind(task),
    done: !!p.done, earned: p.earned ?? 0, revealed: !!p.revealed, text: p.text ?? "",
    hintsTotal: review ? 0 : task.hints?.length ?? 0,
    hints: (review ? [] : task.hints ?? []).slice(0, p.hints ?? 0).map(md),
    solution: p.done ? md(task.model ?? task.solution) : undefined };
}
