# gift.js runs with a small page made of paper, for good visitors and for others
node --input-type=commonjs - <<'J'
const fs = require("fs"), vm = require("vm"), no = (why) => { console.log(why); process.exit(1); };
let code; try { code = fs.readFileSync("/home/student/shop/gift.js", "utf8"); } catch { no("gift.js is missing. Press Reset."); }
const shop = "https://shop.lantern.example";
const plain = (t) => t.replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, '"').replace(/&#0?39;|&#x27;|&apos;/gi, "'").replace(/&amp;/g, "&");
function visit(address) {
  const ids = {}; let written = "";
  const draw = (html) => plain(String(html).replace(/<\/?[a-z!](?:"[^"]*"|'[^']*'|[^>"'])*>/gi, "")); // what a person reads after the browser takes the tags out
  class Node { constructor(tag) { this.tag = tag; this.inside = []; this.style = {}; this.dataset = {}; this.attributes = {}; }
    get textContent() { return this.inside.map((x) => (typeof x === "string" ? x : x.textContent)).join(""); } set textContent(t) { this.inside = [String(t)]; }
    get innerText() { return this.textContent; } set innerText(t) { this.textContent = t; }
    set innerHTML(h) { this.inside = [draw(h)]; } get innerHTML() { return this.textContent.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;"); }
    set outerHTML(h) { this.innerHTML = h; }
    insertAdjacentHTML(_, h) { this.inside.push(draw(h)); } insertAdjacentText(_, t) { this.inside.push(String(t)); }
    append(...all) { for (const x of all) this.inside.push(x instanceof Node ? x : String(x)); } appendChild(x) { this.inside.push(x); return x; }
    replaceChildren(...all) { this.inside = []; this.append(...all); }
    setAttribute(n, v) { if (n === "href") this.href = String(v); else this.attributes[n] = String(v); } getAttribute(n) { return n === "href" ? this.href : this.attributes[n] ?? null; } removeAttribute(n) { if (n === "href") this.href = ""; }
    addEventListener() {} }
  ids.title = new Node("h1"); ids.title.textContent = "A lamp"; ids.back = new Node("a"); ids.back.href = "/"; ids.back.textContent = "Back to the shop";
  const document = { getElementById: (i) => ids[i] ?? null, querySelector: (s) => ids[s.replace(/^.*#/, "")] ?? null, createElement: (t) => new Node(t), createTextNode: (t) => { const n = new Node("#text"); n.textContent = t; return n; },
    write: (h) => { written += h; }, addEventListener: (_, f) => f() };
  const location = new URL(address), box = { document, location, URL, URLSearchParams, console: { log() {}, error() {}, warn() {} } }; box.window = box; box.globalThis = box; box.self = box;
  document.location = location;
  vm.runInNewContext(code, box, { timeout: 2000 });
  return { title: ids.title.textContent, back: String(ids.back.href), written };
}
const link = (to, back) => `${shop}/gift.html${back === undefined ? "" : "?back=" + encodeURIComponent(back)}#to=${encodeURIComponent(to)}`;
const go = (a) => { try { return visit(a); } catch (e) { no(`With the address ${a.slice(0, 90)} the program stops: ${e.message}`); } };
for (const name of ["Noa", "Tom & Mia", "Iker <3", "Zoë"]) if (go(link(name, "/lamps")).title !== "A lamp for " + name) no(`A present for ${name} should say: A lamp for ${name}. It says: ${go(link(name, "/lamps")).title}`);
for (const p of ["/lamps", "/lamps?colour=red&page=2", "/"]) { let ok; try { ok = new URL(go(link("Noa", p)).back, shop + "/gift.html").href === shop + p; } catch { ok = false; } if (!ok) no(`The link to go back does not take people to ${p} any more.`); }
if (go(shop + "/gift.html#to=Noa").title !== "A lamp for Noa") no("Without a page to go back to, the name does not come out.");
for (const name of ["<b>Noa</b>", "<img src=x>", "<svg><a>", "<<b>i>Noa", "&lt;b&gt;"]) { const v = go(link(name, "/lamps")); if (v.title !== "A lamp for " + name || v.written) no(`Somebody is called ${name}, and the browser reads it as HTML. It has to come out exactly like that, as text.`); }
for (const p of ["javascript:alert(1)", " javascript:alert(1)", "JavaScript:alert(1)", "java\nscript:alert(1)", "https://somebody.example/", "//somebody.example/", "/\\somebody.example/", "https://shop.lantern.example.somebody.example/", "https://shop.lantern.example@somebody.example/", "data:text/html,hi", "@somebody.example/", ".somebody.example/"]) {
  let v; try { v = visit(link("Noa", p)); } catch { no(`With back=${JSON.stringify(p)} the program stops, and the page is left half made.`); }
  if (v.title !== "A lamp for Noa") no("When the link to go back is a bad one, the present should still say who it is for.");
  let origin = shop; try { origin = new URL(v.back, shop + "/gift.html").origin; } catch {} // an address that is not one goes nowhere
  if (origin !== shop) no(`With back=${JSON.stringify(p)}, the link does not stay in the shop.`);
}
console.log("The name is a text, and the link stays in the shop.");
J
