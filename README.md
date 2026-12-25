<img src="assets/cover.png" alt="Cyberlab: attack it, repair it, catch it">

# `>cyberlab_`

Learn cybersecurity from zero on your own computer: short lessons, machines that you are allowed to break, and a terminal in the browser.

<img src="assets/screenshot.png" alt="A room: the lesson on the left, the terminal on the right, and a line below it that explains the last error">

Most platforms teach you to get in. Here a room usually asks for more:

1. **Attack** a small machine, made for that lesson.
2. **Fix** it. The lab uses the machine normally first, and then attacks it, to see if your repair works.
3. **Detect** it: find the attack in the records that it left.

It is made for people who have **never opened a terminal**:

- **Nothing is used before it is taught.** The rooms go one after another, and an automatic test checks that no question, hint or solution needs a command that you have not met yet.
- **The terminal helps you.** One click writes an example. A line below tells you where you are and what an error means, and a list keeps every command that you have learnt.
- **Three hints for each question**, and then the solution.
- **It comes back.** Each room returns after 2, 7 and 30 days, without the lesson, to see what you remember.

It is in English, written with simple words. It expects that you can program a little: the applications that you repair are in Java, and Python is taught from the beginning.

## What there is

| Stage | Rooms ready |
|---|---|
| Ground rules: what is legal and what is not | 1 of 1 |
| Foundations: Linux, networks, the web, Python, cryptography, Windows | 12 of 12 |
| First attacks: a shop, its passwords, SQL injection, paths, XSS, commands, uploads, sessions, CSRF, forgotten files, a second step, what a company publishes without knowing, the map of a machine, a blind injection read in the records, a whole shop without a guide, which update goes first, and an exam | 17 of 17 |
| Systems: locking down a Linux server, throwing out somebody who is already inside, and the favours that root should not do | 3 of 10 |
| Defence: records, SIEM, detection rules, captures, phishing, forensics, incident response | 13 of 13 |
| AppSec: errors that talk, a server that goes where it is told, documents that give orders, objects from a stranger, signed tokens, APIs, assistants that obey an email, reading code, flaws of logic, checks on every commit, libraries, containers, threat models | 14 of 14 |
| Enterprise: permissions in the cloud, the directory of a company | 3 of 6 |
| Professional: permission and method, the report, risk and rules | 3 of 7 |

That is about 142 hours of work today. The rooms that are missing appear in the lab as planned.

## Install

You need:

- [Docker Desktop](https://www.docker.com/products/docker-desktop/), or Docker Engine 28 or later on Linux.
- [Node.js](https://nodejs.org) 22 or later.
- About 6 GB of disk. The machines are built on your computer, so the first one takes several minutes.

```sh
git clone https://github.com/marcosr-se/cyberlab.git
cd cyberlab
npm ci
npm start
```

Then open http://localhost:5180. After the first time, a double click on `Open Cyberlab.command` (Mac) or `Open Cyberlab.cmd` (Windows) does it all.

I use it on a Mac with an Apple chip, and GitHub [starts and solves every room](https://github.com/marcosr-se/cyberlab/actions/workflows/rooms.yml) on Linux, with both kinds of processor. It is written to work on Windows too, but nobody has tried the rooms there yet: if something fails, [tell me](https://github.com/marcosr-se/cyberlab/issues).

## Is it safe?

The machines are vulnerable on purpose, so the lab closes them off:

- They have no internet, and they cannot reach your computer or your home network.
- Nobody else can reach them. The website of a room opens only on your computer.
- They cannot see your files, and they disappear when you turn them off.

`npm run verify` proves it on your own computer. Never publish their ports, and never copy their code to a real server.

**Use what you learn only on machines that are yours, or with written permission.** The first room is about that.

## Your progress

It is in `progress.json`, inside the folder of the lab, with your notes. Nothing leaves your computer. To make a copy, copy that file.

## Add a room

[tools/ROOMS.md](tools/ROOMS.md) explains how to write one. In short: a row in `tools/catalog.txt`, a folder in `rooms/` with the lesson and the questions, and a folder in `images/` with the machine.

| Command | What it does |
|---|---|
| `npm test` | the quick tests, without Docker |
| `npm run verify` | starts each room that has changed, types its examples, solves it and checks that the lab is closed off |
| `python3 tools/catalog.py tools/catalog.txt` | rebuilds the list of rooms |

The solutions are in this repository, in `rooms/*/room.json`. Looking there before trying only spoils it for you.

## License

[MIT](LICENSE). The fonts have their own free licenses, in `public/fonts`.

---

Made by [`>mr_`](https://github.com/marcosr-se)
