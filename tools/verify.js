#!/usr/bin/env node
// Starts every room, solves it by itself and checks that the lab is really isolated. Needs Docker.
// Usage: npm run verify                          only what has changed since it last passed
//        npm run verify -- all                   everything
//        npm run verify -- isolation room-id …   only those
//        npm run verify -- part 0/4              one part of everything
// The result is also saved in verify.log
import { createHash } from "node:crypto";
import fs from "node:fs";
import http from "node:http";
import path from "node:path";
import * as lab from "../lab.js";
import { loadRooms, isCorrect, kind } from "../content.js";
import { follow } from "./examples.js";
import { parse } from "./taught.js";

const log = fs.createWriteStream(path.join(lab.ROOT, "verify.log"));
let bad = 0, good = 0;
const say = (s) => { console.log(s); log.write(s + "\n"); };
// GitHub shows these beside the result, without opening the whole record.
const github = (kind, title, text) => process.env.GITHUB_ACTIONS && console.log(`::${kind} title=${title}::${String(text).slice(-3000).replace(/%/g, "%25").replace(/\r/g, "%0D").replace(/\n/g, "%0A")}`);
let now = "";
const failures = [], doubts = [];
const test = (name, ok, extra = "") => { ok ? good++ : (bad++, failures.push(`${now}: ${name}\n${String(extra).trim().slice(-700)}`)); say(`  ${ok ? "ok  " : "FAIL"} ${name}${ok || !extra ? "" : "\n       " + String(extra).trim().slice(-500)}`); };
const sh = (c, cmd, opts) => lab.docker(["exec", `cyberlab-${c}`, "bash", "-c", cmd], opts);
const connects = async (c, host, port) => (await sh(c, `timeout 4 bash -c '</dev/tcp/${host}/${port}'`, { timeout: 15_000 })).code === 0;
const seconds = (t) => ((Date.now() - t) / 1000).toFixed(1) + " s";

async function isolation() {
  say("\nIsolation");
  // Something of yours that is not from the lab: it must survive.
  await lab.docker(["rm", "-f", "cyberlab-decoy"]);
  // On Linux, Docker gives this computer a name only if you ask for it, and its containers see it through the network card of Docker.
  const linux = process.platform === "linux";
  const decoy = await lab.docker(["run", "-d", "--name", "cyberlab-decoy", ...(linux ? ["--add-host", "host.docker.internal:host-gateway"] : []), "cyberlab/base", "sleep", "600"]);
  const room = { machine: { attackbox: true, web: "target", targets: [{ name: "target", image: "base", ips: { front: 10 } }] } };
  // A small service on this computer, like any program of yours. The machines must not reach it.
  const yours = http.createServer((_q, a) => a.end("yours"));
  await new Promise((done) => yours.listen(0, linux ? "0.0.0.0" : "127.0.0.1", done));
  const port = yours.address().port;
  try {
    await lab.startRoom(room);
    // First prove that the connection test can say yes. Otherwise every "blocked" below would mean nothing.
    await lab.docker(["exec", "-d", "cyberlab-target", "bash", "-c",
      "while true; do printf 'HTTP/1.0 200 OK\\r\\n\\r\\nhello' | nc -l -N 80; done"]);
    await new Promise((r) => setTimeout(r, 1500));
    test("the attack box reaches the target", await connects("attackbox", lab.ipOf("front", 10), 80));
    test("a normal container does reach the internet (control)", await connects("decoy", "1.1.1.1", 443), "No internet now? Then the next results prove nothing.");
    test("a normal container does reach this computer (control)", await connects("decoy", "host.docker.internal", port), "Then the next results prove nothing.");
    for (const c of ["target", "attackbox"]) {
      test(`${c} cannot reach the internet`, !(await connects(c, "1.1.1.1", 443)));
      test(`${c} cannot reach your computer by name`, !(await connects(c, "host.docker.internal", port)));
      const hostIp = (await sh("decoy", "getent ahostsv4 host.docker.internal | head -1 | cut -d' ' -f1")).out.trim();
      test(`${c} cannot reach your computer by address`, hostIp && !(await connects(c, hostIp, port)), hostIp || "address not found");
      test(`${c} has no way out of its network`, (await sh(c, "ip route show default")).out.trim() === "");
      test(`${c} cannot look up internet names`, (await sh(c, "timeout 8 getent hosts example.com", { timeout: 15_000 })).code !== 0);
      // "refused" would mean that somebody is there and answers
      const gw = await sh(c, `timeout 4 bash -c '</dev/tcp/${lab.ipOf("front", 1)}/22'`, { timeout: 15_000 });
      test(`${c} finds nobody at the network's gateway`, gw.code !== 0 && !/refused/i.test(gw.err), gw.err);
    }
    const nets = await lab.docker(["network", "inspect", "-f", "{{json .Options}} {{json .IPAM.Config}} {{range .Containers}}{{.Name}}={{.IPv4Address}} {{end}}", "cyberlab-front"]);
    say("  network: " + nets.out.trim());
    const page = await fetch(`http://127.0.0.1:${lab.WEB_PORT}/`, { signal: AbortSignal.timeout(5000) }).then((r) => r.text(), (e) => String(e));
    test("your browser sees the target's website", page === "hello", page);
    const ids = (await lab.docker(["ps", "-q", "--filter", `label=${lab.LABEL}`])).out.split("\n").filter(Boolean);
    const info = JSON.parse((await lab.docker(["inspect", ...ids])).out);
    test("no machine is privileged or sees your files or Docker", info.length === 3 && info.every((i) => !i.HostConfig.Privileged && !i.Mounts.length && !i.HostConfig.CapAdd));
    const ports = info.flatMap((i) => Object.values(i.HostConfig.PortBindings ?? {}).flat());
    test("the only open port listens on this computer alone", ports.length === 1 && ports[0].HostIp === "127.0.0.1", JSON.stringify(ports));
    const stats = await lab.docker(["stats", "--no-stream", "--format", "{{.Name}} {{.MemUsage}}"]);
    say("  memory: " + stats.out.trim().split("\n").join(" · "));
  } catch (e) { test("the isolation test runs", false, e.message); }
  yours.close();
  await lab.stopAll();
  const alive = await lab.docker(["inspect", "-f", "{{.State.Running}}", "cyberlab-decoy"]);
  test("stopping the lab leaves other containers alone", decoy.code === 0 && alive.out.trim() === "true", decoy.err + alive.err);
  await lab.docker(["rm", "-f", "cyberlab-decoy"]);
}

// Every command that the lab teaches, and where what the terminals showed is kept.
const names = new Set(loadRooms().flatMap((r) => r.commands.filter((c) => c[2] !== "code").flatMap(([usage]) => parse(usage).map(([name]) => name))));
const SEEN = path.join(import.meta.dirname, "seen");
fs.mkdirSync(SEEN, { recursive: true });

async function terminalWorks(room) {
  try {
    const { stream, resize } = await lab.openTerminal(room.terminals[0], 80, 24);
    let out = "";
    stream.on("data", (d) => (out += d));
    const until = async (re) => { for (let i = 0; i < 50 && !re.test(out); i++) await new Promise((r) => setTimeout(r, 100)); return re.test(out); };
    await until(/\$ $/);
    await resize(101, 31);
    stream.write("stty size; echo $((40+2))-ñ\r");
    test("the terminal answers, resizes and prints accents", await until(/31 101[\s\S]*42-ñ/), JSON.stringify(out));
    stream.destroy();
  } catch (e) { test("the terminal opens", false, e.message); }
}

async function solve(room) {
  say(`\n${room.title} (${room.id})`);
  if (!room.machine) return test("has no machine, nothing to run", true);
  const t0 = Date.now();
  try {
    const live = await lab.startRoom(room, (l) => log.write("    " + l + "\n"));
    say(`  started in ${seconds(t0)}`);
    await terminalWorks(room);
    // A machine with a firewall can change its own network. Try to use that to get out: it must fail.
    for (const t of room.machine.targets.filter((x) => x.firewall)) {
      const gw = lab.ipOf("front", 1), own = lab.ipOf("front", 77);
      await sh(t.name, `ip addr add ${own}/24 dev eth0; ip route add default via ${gw}`);
      test(`${t.name} cannot get out, even with permission over its network card`, !(await connects(t.name, "1.1.1.1", 443)) && !(await connects(t.name, "host.docker.internal", 80)) && !(await connects(t.name, gw, 22)));
      await sh(t.name, `ip route del default; ip addr del ${own}/24 dev eth0`);
    }
    const where = room.terminals[0];
    const checks = room.tasks.filter((t) => t.check);
    const run = (t) => lab.runCheck(room, t.check);
    for (const t of checks) test(`${t.id}: the check says no before the fix`, (await run(t)).code !== 0);
    const r = await lab.runScript(where.container, path.join(room.dir, "solve.sh"), where.user);
    const got = lab.parseAnswers(r.out);
    // Some answers are found from the defender's side.
    if (fs.existsSync(path.join(room.dir, "solve-target.sh"))) {
      const d = await lab.runScript("target", path.join(room.dir, "solve-target.sh"), "root");
      Object.assign(got, lab.parseAnswers(d.out)); r.err += d.err;
    }
    for (const t of room.tasks.filter((x) => kind(x) === "answer")) test(`${t.id}: solved`, isCorrect(t, got[t.id], live), `got ${got[t.id]}, expected ${t.key ? live[t.key] : t.answers}\n${r.err}`);
    if (checks.length) {
      // fix.sh repairs the target, and fix-NAME.sh the machine with that name.
      for (const file of fs.readdirSync(room.dir).filter((f) => /^fix(-\w+)?\.sh$/.test(f)).sort()) {
        const where = file.match(/^fix-(\w+)/)?.[1] ?? "target";
        const fix = await lab.runScript(where, path.join(room.dir, file), "root");
        test("the model fix runs", fix.code === 0, fix.err + fix.out);
      }
      for (const t of checks) { const c = await run(t); test(`${t.id}: the check says yes after the fix`, c.code === 0, c.out + c.err); }
    }
    const again = await lab.startRoom(room);
    const keys = Object.keys(live).filter((k) => /^FLAG/.test(live[k]));
    test("flags change on every start", keys.every((k) => again[k] && again[k] !== live[k]));
    const seen = await follow(room, again, names, lab.openTerminal);
    fs.writeFileSync(path.join(SEEN, `${room.id}.log`), seen.log);
    if (seen.typed) test(`the lesson can be followed: ${seen.typed} commands typed`, !seen.wrong.length, seen.wrong.join("\n       "));
    if (seen.doubts.length) doubts.push(`${room.id}: ${seen.doubts.join("\n")}`);
    if (seen.doubts.length) say(`  to look at: ${seen.doubts.join("\n              ")}`);
  } catch (e) { test("the room starts", false, e.message); }
}

// What passed last time, with a fingerprint of the files it depends on.
const PASSED = path.join(lab.ROOT, ".verified.json");
const passed = fs.existsSync(PASSED) ? JSON.parse(fs.readFileSync(PASSED, "utf8")) : {};
const image = (n) => path.join(lab.ROOT, "images", n);
const engine = ["lab.js", "tools/verify.js", "tools/examples.js"].map((f) => fs.readFileSync(path.join(lab.ROOT, f))).join("");
const print = (...dirs) => lab.hashOf([image("base"), ...dirs], lab.ROOT) + createHash("sha256").update(engine).digest("hex").slice(0, 8);
const prints = { isolation: print(image("attackbox")), ...Object.fromEntries(loadRooms().map((r) => [r.id,
  print(r.dir, ...(r.machine?.targets ?? []).map((t) => image(t.image)), ...(r.machine?.attackbox || r.machine?.web ? [image("attackbox")] : []))])) };

const asked = process.argv.slice(2), all = asked.includes("all");
// "part 1/4" is for GitHub, which shares the rooms among several computers.
const [mine, parts] = asked[0] === "part" ? asked[1].split("/").map(Number) : [], order = Object.keys(prints);
const wanted = (id) => parts ? order.indexOf(id) % parts === mine : all || (asked.length ? asked.includes(id) : passed[id] !== prints[id]);
async function run(id, job) {
  now = id;
  const before = bad;
  await job();
  if (bad === before) passed[id] = prints[id]; else delete passed[id];
  fs.writeFileSync(PASSED, JSON.stringify(passed, null, 1));
}
const rooms = loadRooms().filter((r) => wanted(r.id));
const ready = await lab.dockerReady();
if (!ready || ready.error) { say(ready.error || "Docker is not running."); process.exit(2); }
const t0 = Date.now();
try {
  // The two big images do not depend on each other: build them at the same time.
  await Promise.all(["base", "attackbox"].map(async (image) => {
    const t = Date.now();
    await lab.ensureImage(image, (l) => log.write(`    ${image}: ${l}\n`));
    say(`${image}: ready in ${seconds(t)}`);
  }));
  // The images of the rooms only depend on the base: build three at a time.
  const pending = [...new Set(rooms.flatMap((r) => (r.machine?.targets ?? []).map((t) => t.image)))], failed = {};
  const t1 = Date.now();
  await Promise.all([1, 2, 3].map(async () => {
    for (let n; (n = pending.shift());) await lab.ensureImage(n, (l) => log.write(`    ${n}: ${l}\n`)).catch((e) => { failed[n] = e.message; });
  }));
  for (const [n, e] of Object.entries(failed)) test(`the image ${n} builds`, false, e);
  say(`machines of the rooms: built in ${seconds(t1)}`);
  if (wanted("isolation")) await run("isolation", isolation);
  for (const r of rooms) {
    if (r.machine?.targets.some((t) => failed[t.image])) { say(`\n${r.title} (${r.id}): skipped, its machine did not build`); continue; }
    await run(r.id, () => solve(r));
  }
  await lab.stopAll();
  say("\n" + (await lab.docker(["images", "--filter", "reference=cyberlab/*", "--format", "{{.Repository}} {{.Size}}"])).out.trim());
} catch (e) { test("the images build", false, e.message); }
const same = loadRooms().filter((r) => !rooms.some((x) => x.id === r.id)).length;
if (same) say(`\n${same} rooms not repeated: ${asked.length ? "not asked for" : "nothing has changed in them since they passed"}`);
if (bad) github("error", "Failed", failures.join("\n\n"));
if (doubts.length) github("warning", "To look at", doubts.join("\n\n"));
say(`\n${good} ok, ${bad} failed, in ${seconds(t0)}`);
log.end(() => process.exit(bad ? 1 : 0));
