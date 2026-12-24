// What you have done, what you still remember and what is due today. No files or network here.
const DAY = 86_400_000;
export const STEPS = [2, 7, 30]; // days until each review

export const roomProgress = (all, id) => (all[id] ??= { tasks: {}, reviews: [], review: null, note: "" });

export const bucket = (p, review) => (review ? p.review?.tasks : p.tasks);

export function useHint(p, task, review) {
  const t = (bucket(p, review)[task.id] ??= {});
  t.hints = Math.min((t.hints ?? 0) + 1, task.hints?.length ?? 0);
}

export function finish(p, room, task, { review = false, revealed = false, text, now = new Date() } = {}) {
  const t = (bucket(p, review)[task.id] ??= {});
  if (!t.done) {
    const left = revealed ? 0 : 1 - 0.2 * (t.hints ?? 0);
    Object.assign(t, { done: true, revealed, earned: Math.round(task.points * left), at: now.toISOString() });
  }
  if (text !== undefined) t.text = text;
  if (review) return finishReview(p, room, now);
  if (!p.completedAt && room.tasks.every((x) => p.tasks[x.id]?.done)) p.completedAt = now.toISOString();
}

export const reviewTasks = (room) => room.tasks.filter((t) => t.review);

export function startReview(p) { p.review ??= { tasks: {} }; }

function finishReview(p, room, now) {
  const tasks = reviewTasks(room);
  if (!tasks.every((t) => p.review.tasks[t.id]?.done)) return;
  const ok = !tasks.some((t) => p.review.tasks[t.id].revealed);
  p.reviews.push({ at: now.toISOString(), ok });
  p.review = null;
}

export function dueAt(p) {
  if (!p?.completedAt) return null;
  const passed = p.reviews.filter((r) => r.ok).length, last = p.reviews.at(-1);
  if (passed >= STEPS.length) return null;
  return new Date(Date.parse(last?.at ?? p.completedAt) + (last && !last.ok ? STEPS[0] : STEPS[passed]) * DAY).toISOString();
}

export function level(p) {
  if (!p?.completedAt) return Object.values(p?.tasks ?? {}).some((t) => t.done) ? "started" : "new";
  const passed = p.reviews.filter((r) => r.ok).length;
  return passed >= STEPS.length ? "solid" : passed ? "solo" : "seen";
}
