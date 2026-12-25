// Everything that touches Docker. Only containers and networks labelled cyberlab=1 are ever removed.
import { spawn } from "node:child_process";
import { createHash } from "node:crypto";
import fs from "node:fs";
import http from "node:http";
import os from "node:os";
import path from "node:path";

export const ROOT = import.meta.dirname;
export const LABEL = "cyberlab=1";
export const WEB_PORT = 8088;
const IMAGES = path.join(ROOT, "images");
const NETS = { front: "10.13.37", back: "10.13.38" }; // each one is an isolated /24
const ATTACKBOX = { name: "attackbox", image: "attackbox", ips: { front: 5 } };

export function docker(args, { input, timeout = 60_000, onLine } = {}) {
  return new Promise((resolve) => {
    const p = spawn("docker", args, { stdio: ["pipe", "pipe", "pipe"] });
    let out = "", err = "";
    const timer = setTimeout(() => { err += "\ntimed out"; p.kill("SIGKILL"); }, timeout);
    const feed = (d) => onLine && String(d).split("\n").filter((l) => l.trim()).forEach((l) => onLine(l));
    p.stdout.on("data", (d) => { out += d; feed(d); });
    p.stderr.on("data", (d) => { err += d; feed(d); });
    p.stdin.on("error", () => {});
    p.on("error", (e) => { clearTimeout(timer); resolve({ code: -1, out, err: e.message }); });
    p.on("close", (code) => { clearTimeout(timer); resolve({ code: code ?? -1, out, err }); });
    p.stdin.end(input ?? "");
  });
}

async function must(args, opts) {
  const r = await docker(args, opts);
  if (r.code !== 0) throw new Error(`docker ${args[0]} failed: ${r.err.trim().slice(-600)}`);
  return r.out.trim();
}

// The machines are closed off with a kind of network that exists since Docker 28.
export const oldDocker = (version) => (Number.parseInt(version, 10) < 28 ? `Your Docker is version ${version}. The lab needs 28 or later to close off its machines: update Docker.` : "");

export async function dockerReady() {
  const r = await docker(["version", "-f", "{{.Server.Version}}"], { timeout: 5000 });
  return r.code === 0 && { error: oldDocker(r.out.trim()) };
}

export function hashOf(dirs, base = IMAGES) {
  const h = createHash("sha256");
  for (const d of dirs) {
    const files = fs.readdirSync(d, { recursive: true, withFileTypes: true })
      .filter((f) => f.isFile() && f.name !== ".DS_Store")
      .map((f) => path.join(f.parentPath, f.name)).sort();
    for (const f of files) h.update(path.relative(base, f) + "\0").update(fs.readFileSync(f));
  }
  return h.digest("hex").slice(0, 16);
}

// An image is rebuilt only when its files change, so the lab keeps working offline.
export async function ensureImage(name, onLine) {
  const dirs = [path.join(IMAGES, name)];
  if (name !== "base" && name !== "attackbox") {
    await ensureImage("base", onLine);
    dirs.push(path.join(IMAGES, "base"));
  }
  const hash = hashOf(dirs), tag = `cyberlab/${name}`;
  const have = await docker(["image", "inspect", "-f", '{{index .Config.Labels "cyberlab.hash"}}', tag]);
  if (have.code === 0 && have.out.trim() === hash) return;
  onLine?.(`Building ${tag} (only the first time)…`);
  await must(["build", "--progress=plain", "-t", tag, "--label", `cyberlab.hash=${hash}`, path.join(IMAGES, name)],
    { timeout: 30 * 60_000, onLine });
}

export async function stopAll() {
  const ids = (await must(["ps", "-aq", "--filter", `label=${LABEL}`])).split("\n").filter(Boolean);
  if (ids.length) await must(["rm", "-f", ...ids]);
  const nets = (await must(["network", "ls", "-q", "--filter", `label=${LABEL}`])).split("\n").filter(Boolean);
  if (nets.length) await must(["network", "rm", ...nets]);
}

export const ipOf = (net, host) => `${NETS[net]}.${host}`;

export function networkArgs(net) {
  // --internal: no way out to the internet or to your home network.
  // isolated: the bridge gets no address, so the machines cannot reach the computer that hosts them either.
  return ["network", "create", "--internal", "--subnet", `${NETS[net]}.0/24`, "--label", LABEL,
    "-o", "com.docker.network.bridge.gateway_mode_ipv4=isolated", `cyberlab-${net}`];
}

// `firewall` lets a machine change the rules of its own network card, and nothing else. Only the rooms about firewalls use it.
// `trace` lets its root look inside the programs of that same machine, as the root of any server can.
export function runArgs({ name, image, ips, memory = "512m", firewall = false, trace = false }) {
  const [net, host] = Object.entries(ips)[0];
  return ["run", "-d", "--init", "--name", `cyberlab-${name}`, "--hostname", name, "--label", LABEL,
    "--network", `cyberlab-${net}`, "--ip", ipOf(net, host), "--network-alias", name, "--memory", memory, "--pids-limit", "512",
    ...(firewall ? ["--cap-add", "NET_ADMIN"] : []), ...(trace ? ["--cap-add", "SYS_PTRACE"] : []), `cyberlab/${image}`];
}

const machines = (m) => [...m.targets, ...(m.attackbox ? [ATTACKBOX] : [])];

// Starts a room and returns its answers: they are generated inside the machines, different on every start.
export async function startRoom(room, onLine) {
  const m = room.machine, all = machines(m);
  for (const image of new Set([...all.map((x) => x.image), ...(m.web ? ["attackbox"] : [])])) await ensureImage(image, onLine);
  await stopAll();
  onLine?.("Creating the isolated network…");
  for (const net of new Set(all.flatMap((x) => Object.keys(x.ips)))) await must(networkArgs(net));
  for (const x of all) {
    onLine?.(`Starting ${x.name}…`);
    await must(runArgs(x));
    for (const [net, host] of Object.entries(x.ips).slice(1))
      await must(["network", "connect", "--ip", ipOf(net, host), "--alias", x.name, `cyberlab-${net}`, `cyberlab-${x.name}`]);
  }
  if (m.web) {
    // An internal network cannot publish ports, so a tiny forwarder shows the target's website to your browser.
    const [net, host] = Object.entries(m.targets.find((t) => t.name === m.web).ips)[0];
    await must(["run", "-d", "--init", "--name", "cyberlab-gateway", "--label", LABEL, "--memory", "64m",
      "-p", `127.0.0.1:${WEB_PORT}:8088`, "cyberlab/attackbox",
      "socat", "TCP-LISTEN:8088,fork,reuseaddr", `TCP:${ipOf(net, host)}:80`]);
    await must(["network", "connect", "--ip", ipOf(net, 250), `cyberlab-${net}`, "cyberlab-gateway"]);
  }
  const answers = {};
  for (const t of m.targets) Object.assign(answers, await collectAnswers(t.name));
  return answers;
}

export function parseAnswers(text) {
  return Object.fromEntries(text.split("\n").filter((l) => l.includes("=")).map((l) => {
    const i = l.indexOf("=");
    return [l.slice(0, i), l.slice(i + 1)];
  }));
}

async function collectAnswers(name) {
  const c = `cyberlab-${name}`;
  for (let i = 0; i < 60; i++) {
    if ((await docker(["exec", c, "test", "-e", "/run/lab/ready"], { timeout: 5000 })).code === 0)
      return parseAnswers(await must(["exec", c, "sh", "-c", "cat /run/lab/answers 2>/dev/null; rm -f /run/lab/answers"]));
    await new Promise((r) => setTimeout(r, 500));
  }
  const logs = await docker(["logs", "--tail", "20", c]);
  throw new Error(`${name} did not start: ` + (logs.err + logs.out).slice(-600));
}

// Runs a script by piping it in, so it never sits on a machine the student can read.
export function runScript(where, file, user) {
  return docker(["exec", "-i", ...(user ? ["-u", user] : []), `cyberlab-${where}`,
    ...(file.endsWith(".py") ? ["python3", "-"] : ["bash", "-s"])], { input: fs.readFileSync(file), timeout: 180_000 });
}

// A check is one script, or several from different machines: all of them must say yes.
export async function runCheck(room, check) {
  let r;
  for (const c of [check].flat()) {
    r = await runScript(c.where, path.join(room.dir, c.script), c.user);
    if (r.code !== 0) return r;
  }
  return r;
}

// ---- terminal: Docker Engine API over its local socket ----
export function socketPath() {
  const h = process.env.DOCKER_HOST;
  if (h?.startsWith("unix://")) return h.slice(7);
  if (process.platform === "win32") return "//./pipe/docker_engine";
  const home = path.join(os.homedir(), ".docker/run/docker.sock");
  return fs.existsSync(home) ? home : "/var/run/docker.sock";
}

function api(method, url, body) {
  return new Promise((resolve, reject) => {
    const data = body ? JSON.stringify(body) : "";
    const req = http.request({ socketPath: socketPath(), method, path: url,
      headers: { Host: "docker", "Content-Type": "application/json", "Content-Length": Buffer.byteLength(data) } }, (res) => {
      let s = "";
      res.on("data", (d) => (s += d));
      res.on("end", () => res.statusCode < 300 ? resolve(s.trim() ? JSON.parse(s) : {}) : reject(new Error(s)));
    });
    req.on("error", reject);
    req.end(data);
  });
}

export async function openTerminal({ container, user }, cols, rows) {
  const home = user === "root" ? "/root" : `/home/${user}`;
  const { Id } = await api("POST", `/containers/cyberlab-${container}/exec`, {
    AttachStdin: true, AttachStdout: true, AttachStderr: true, Tty: true, User: user, WorkingDir: home,
    Env: ["TERM=xterm-256color", "LANG=C.UTF-8", `HOME=${home}`, `USER=${user}`], Cmd: ["bash", "-l"] });
  const resize = (c, r) => api("POST", `/exec/${Id}/resize?h=${r}&w=${c}`).catch(() => {});
  const stream = await new Promise((resolve, reject) => {
    const body = JSON.stringify({ Detach: false, Tty: true });
    const req = http.request({ socketPath: socketPath(), method: "POST", path: `/exec/${Id}/start`,
      headers: { Host: "docker", "Content-Type": "application/json", "Content-Length": Buffer.byteLength(body),
        Connection: "Upgrade", Upgrade: "tcp" } });
    req.on("upgrade", (_res, socket, head) => { if (head.length) socket.unshift(head); resolve(socket); });
    req.on("response", (res) => { res.resume(); reject(new Error(`Docker answered ${res.statusCode}`)); });
    req.on("error", reject);
    req.end(body);
  });
  resize(cols, rows);
  return { stream, resize };
}
