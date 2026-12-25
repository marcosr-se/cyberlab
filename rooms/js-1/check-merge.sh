# merge has to go on joining as before, and nobody else may change by it
cp /home/student/shop/prefs.js /dev/null 2>/dev/null || { echo "prefs.js is missing. Press Reset."; exit 1; }
node --input-type=commonjs - <<'J'
const no = (why) => { console.log(why); process.exit(1); };
let merge; try { ({ merge } = require("/home/student/shop/prefs.js")); } catch (e) { no("prefs.js does not start: " + e.message.split("\n")[0]); }
if (typeof merge !== "function") no("prefs.js has to give a function called merge, as before.");
const base = () => ({ language: "en", colours: { page: "white", text: "black" }, letters: true, size: 12 }), same = (a, b) => JSON.stringify(a) === JSON.stringify(b);
const good = [['{"language":"es"}', { language: "es", colours: { page: "white", text: "black" }, letters: true, size: 12 }],
  ['{"colours":{"page":"gold"}}', { language: "en", colours: { page: "gold", text: "black" }, letters: true, size: 12 }],
  ['{"letters":false,"size":0}', { language: "en", colours: { page: "white", text: "black" }, letters: false, size: 0 }], ["{}", base()]];
for (const [sent, want] of good) { let got; try { got = merge(base(), JSON.parse(sent)); } catch (e) { no(`With ${sent}, which is honest, merge stops: ${e.message}`); }
  if (got instanceof Map) no("merge gives a Map now, and the rest of the shop reads prefs.colours.page. Give an object, as before.");
  const sorted = (o) => o && typeof o === "object" ? Object.fromEntries(Object.keys(o).sort().map((k) => [k, sorted(o[k])])) : o;
  if (!same(sorted(got), sorted(want))) no(`With ${sent}, merge gives ${JSON.stringify(got)}. Before it gave ${JSON.stringify(want)}.`); }
const lola = { name: "Lola" };
const bad = [['{"__proto__":{"admin":true}}', "__proto__"], ['{"colours":{"__proto__":{"admin":true}}}', "__proto__, one level below"], ['{"constructor":{"prototype":{"admin":true}}}', "constructor, and prototype inside"], ['{"colours":{"constructor":{"prototype":{"admin":true}}}}', "constructor, one level below"]];
for (const [sent, name] of bad) { let got = {}; try { got = merge(base(), JSON.parse(sent)); } catch {}
  const all = lola.admin; delete Object.prototype.admin; const mine = got && got.admin;
  if (all) no(`Somebody sends ${name}, and Lola is an admin.`);
  if (mine) no(`Somebody sends ${name}. Lola is safe, but who sends it is an admin.`); }
console.log("Each one changes only their own preferences.");
J
