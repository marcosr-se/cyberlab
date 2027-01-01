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

## Who wrote it

An AI. Claude, from Anthropic, wrote the lessons, the questions and the code, and I decide what it builds. Automatic tests check that every room works and can be solved, but no expert has reviewed the lessons. If you find a mistake, [tell me](https://github.com/marcosr-se/cyberlab/issues).

## What there is

| Stage | Rooms ready |
|---|---|
| Ground rules: what is legal and what is not | 1 of 1 |
| Foundations: Linux, networks, the web, Python, cryptography, Windows | 12 of 12 |
| First attacks: a shop, its passwords, SQL injection, paths, XSS, commands, uploads, sessions, CSRF, forgotten files, a second step, what a company publishes without knowing, the map of a machine, a blind injection read in the records, a whole shop without a guide, which update goes first, and an exam | 17 of 17 |
| Systems: locking down a Linux server, throwing out somebody who is already inside, the favours that root should not do, running a scanner, reading the ones of others, WordPress, one network behind another, and an exam | 12 of 12 |
| Defence: records, SIEM, detection rules, captures, Zeek, phishing, malware, Windows logs, disk and memory forensics, incident response, the signs of each attack, a queue of forty alerts, the plan for the bad day, and an exam | 27 of 27 |
| AppSec: errors that talk, a server that goes where it is told, documents that give orders, objects from a stranger, signed tokens, APIs, CORS, GraphQL, JavaScript, a mobile app, assistants that obey an email, reading code, flaws of logic, checks on every commit, libraries, containers, threat models, and an exam | 21 of 21 |
| Enterprise: permissions in the cloud, infrastructure as code, Windows, Active Directory and a living domain, Microsoft 365, the map of a network, where each thing should live, doors, cards and radio, factories, certificates, who has which key | 24 of 24 |
| Professional: permission and method, the report, the names of the tools of a tester, risk, changes, suppliers, data, ISO 27001, recovery, getting the job, three big final cases and three mock exams (machines, one day of defence, one of code), and what to do before paying for one | 20 of 20 |

That is about 338 hours of work.

## Certifications

The first time that you open the lab, it asks **six simple questions** and tells you which certification fits you, why, what comes after it, and how long it takes with your hours. You can skip them, and your answers stay on your computer.

The page **Certifications** takes 16 exams, from Security+ and CC to CPTS and OSCP+, and shows for each point of the official programme the room where you learn it. Each one has a **short route**: only the rooms that it needs, in order. For Security+ they are 69 rooms, about 155 hours. What you would miss from the other rooms comes on a small card, and a click on the name of any room opens a reminder of two lines.

To prepare the exam itself, Security+ has the most:

- **26 exercises** like the practical part of an exam: match, put in order, fill a table, find the lines of a record, place things on a drawing. Each piece that is right gives its part of the points, and all of them work with the keyboard alone.
- **A timed test**: 90 questions in 90 minutes, from a bank of 600, with the reason of each answer and the rooms to go back to. What you miss comes back after 1, 3 and 10 days.
- **CySA+ has a timed test too**: 85 questions in 165 minutes, from a bank of 600. It has no practical exercises yet.
- **PenTest+ has one, with a hole**: 90 questions in 165 minutes, from a bank of 469. The attacks on networks, authentication, hosts and web applications (points 4.2 to 4.5) have no questions, and the real exam asks a lot about them.
- **SC-200 has one too**: 50 questions in 100 minutes, from a bank of 400, with the programme that begins on 19 January 2027. Microsoft does not say how many questions the real one has.
- **CC has one as well**: 100 questions in 120 minutes, from a bank of 400. The real one has between 100 and 125, and chooses each question by your last answer. This one does not.
- **Are you ready?** A list that says what is missing before you pay for the exam. Its margins are careful, and not a promise.

**Read this before the timed test.** An AI wrote its questions. They do not come from the real exam, and CompTIA, ISC2 and Microsoft have not reviewed or approved them. [The rules of CompTIA](https://www.comptia.org/en-us/resources/test-policies/unauthorized-training-materials/) do not authorize practice questions made with AI, and CompTIA can punish people who study with real ones. If you prefer to be safe, use only the [official sample questions](https://www.comptia.org/en-gb/certifications/security/v8/practice-questions/).

Cyberlab is an independent project: CompTIA, ISC2, Microsoft and the others have not made it, reviewed it or approved it. The names of the exams are theirs.

What to expect: the rooms explain most of what Security+, CySA+ and CC ask for. PenTest+ has its route too, 69 rooms and about 150 hours: what each tool asks, what it leaves behind and what closes it. They are not enough yet to pass with nothing else. For the practical exams of attack (CPTS, OSCP+) they are the base, and not enough alone. There is no real Windows machine here, and attacking is practised on the platforms that are made for it: the page **Practice** puts 164 of their exercises in order, most of them free.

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
