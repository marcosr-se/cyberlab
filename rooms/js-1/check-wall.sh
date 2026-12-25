# The page is read as a browser would read it: the three marks, and what the policy lets in and out
node --input-type=commonjs - <<'J'
const fs = require("fs"), crypto = require("crypto"), H = "/home/student/shop/", CDN = "https://cdn.brightwidgets.example";
const no = (why) => { console.log(why); process.exit(1); };
let page; try { page = fs.readFileSync(H + "pay.html", "utf8"); } catch { no("pay.html is missing. Press Reset."); }
page = page.replace(/<!--[^]*?-->/g, "");
const attributes = (tag) => Object.fromEntries([...tag.matchAll(/([\w-]+)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s>"']+))/g)].map((m) => [m[1].toLowerCase(), m[2] ?? m[3] ?? m[4]]));
const has = (tag, name) => new RegExp(`\\s${name}(?=[\\s=>])`, "i").test(tag);
const scripts = [...page.matchAll(/<script\b(?:"[^"]*"|'[^']*'|[^>"'])*>/gi)].map((m) => ({ tag: m[0], ...attributes(m[0]) }));
for (const f of ["cart.js", "pay.js"]) if (!scripts.some((s) => s.src === "/js/" + f)) no(`The page does not bring /js/${f} any more, and it needs it.`);
if (!/<form id="pay-form"[^]*name="card"[^]*name="cvc"/.test(page)) no("The form of payment has changed. Press Reset, or put it back.");
for (const f of ["slider.min.js", "chat.js", "stats.js", "map.js"]) {
  const mine = scripts.filter((s) => s.src === `${CDN}/${f}`);
  if (mine.length !== 1) no(`${f} has to be in the page once, with its address as it was.`);
  const s = mine[0], good = fs.readFileSync(H + "approved/" + f), now = fs.readFileSync(H + "now/" + f);
  if (!s.integrity) no(`${f} has no integrity: the browser runs whatever comes.`);
  const marks = [...s.integrity.matchAll(/(?:^|\s)(sha(256|384|512))-([^\s?]+)/g)];
  if (!marks.length) no(`The integrity of ${f} is not written like the one of slider.min.js: sha256-, and then the hash. The browser ignores what it does not understand.`);
  const size = Math.max(...marks.map((m) => +m[2])), strong = marks.filter((m) => +m[2] === size);
  const fits = (data) => strong.some((m) => m[3] === crypto.createHash(m[1]).update(data).digest("base64"));
  if (!good.equals(now) && fits(now)) no(`The mark of ${f} is the one of the file with the guest inside. Take it from approved.`);
  if (!fits(good)) no(`The mark of ${f} is not the one of the approved file: the browser would refuse the good one too.`);
  if (!has(s.tag, "crossorigin")) no(`${f} comes from another website, and has no crossorigin. Without it the browser cannot compare, and refuses the file.`);
  if ((s.crossorigin ?? "anonymous") !== "anonymous" && s.crossorigin !== "") no(`In ${f}, crossorigin should say anonymous.`);
}
const metas = [...page.matchAll(/<meta\b(?:"[^"]*"|'[^']*'|[^>"'])*>/gi)].map((m) => ({ at: m.index, ...attributes(m[0]) })).filter((m) => /^content-security-policy$/i.test(m["http-equiv"] ?? ""));
if (!metas.length) no("The page has no policy.");
if (metas[0].at > page.search(/<script\b/i)) no("The policy is below a script. It only counts for what comes after it.");
const allows = (kind, url) => metas.every((m) => {
  const rules = {}; for (const r of (m.content ?? "").trim().split(/\s*;\s*/)) { const [n, ...v] = r.split(/\s+/); if (n && !(n.toLowerCase() in rules)) rules[n.toLowerCase()] = v; }
  const list = rules[kind] ?? rules["default-src"]; if (!list) return true;
  const u = new URL(url);
  return list.some((v) => v === "*" || (v === "'self'" && u.origin === "https://shop.lantern.example") || (v === "https:" && u.protocol === "https:")
    || (() => { const h = v.replace(/^https:\/\//, "").replace(/\/.*$/, ""); return h === u.host || (h.startsWith("*.") && u.host.endsWith(h.slice(1))); })());
});
const inline = metas.every((m) => { const r = (m.content ?? "").split(";").map((x) => x.trim().split(/\s+/)); const l = (r.find((x) => x[0].toLowerCase() === "script-src") ?? r.find((x) => x[0].toLowerCase() === "default-src") ?? []); return !l.length || l.includes("'unsafe-inline'"); });
if (!allows("script-src", "https://shop.lantern.example/js/pay.js")) no("The policy stops the programs of the shop itself. 'self' has its quotes inside.");
if (!allows("script-src", CDN + "/chat.js")) no("The policy stops the three widgets. script-src needs the address of who makes them too.");
if (allows("script-src", "https://somebody.example/x.js")) no("The policy lets programs in from any place.");
if (inline) no("The policy lets programs run that are written inside the page.");
for (const [k, how] of [["connect-src", "a request"], ["img-src", "the address of a photo"]]) if (allows(k, "https://somebody.example/c")) no(`A program could still send the cards to another website, with ${how}.`);
console.log("Each file has its mark, and the page only speaks with the shop.");
J
