## Six hours, three evenings

Meridian sells maps and compasses. Since this month, Lantern looks after its machines, and Lantern is you. There are three of them:

```
        customers                                    the printers · the updates · the bank
            │                                                  ▲
 ───────────┼──────────────────── the street ──────────────────┼──────────
            ▼                                                  │
      ┌───────────┐   port 22    ┌────────────┐                │
      │    web    │─────────────►│   files    │────────────────┘
      │ the shop  │              │ the papers │
      └─────┬─────┘              └─────┬──────┘
            │        ┌────────┐        │
            └───────►│  logs  │◄───────┘
       the records   └────────┘   the records, and the copy of the night
```

This is the final exam of the defender. It teaches nothing new. You need what you have learned, in the order that you decide.

| Act | What happens | About |
|---|---|---|
| **1. Before** | you prepare the house, and nothing has happened yet | two hours |
| **2. The case** | somebody has been inside | two hours |
| **3. The answer** | you put them out, and you tell it | two hours |

**The rules:**

- Your notebook, the list of commands and the earlier rooms are allowed.
- The first hint only asks you a question. After 20 minutes without moving, open it.
- **Your answers stay.** But when you stop the machine and start it again, names, addresses and hours are new. So stop at the end of an act, and not in the middle.

In the lab you have two tabs. `student@target` is your desk, with the records of the three machines. `root@target` is the machine `files` itself. The other two are there too, but they only open and close their doors: their records are on your desk.

Press **Start machine**.

## Act 1: what can this house tell you?

```run
cd ~/meridian/1-before
cat README.txt
column -s, -t inventory.csv
```

Before you trust an alarm, ask what feeds it. An inventory says what there **should** be. The folder `records` says what there is.

[[missing]]

[[silent]]

Now the clocks. Two of the machines write in UTC, and the third one does what it wants. Before anything happens, find out by how much. On the day of the case you will not have the patience.

[[clock]]

## Act 1: close what is open

Go to the tab `root@target`. It is the machine `files`, where the papers of the customers are:

```
root@target:~# cat README.txt
```

Three things are open, and you have repaired one of each before. `README.txt` says what each person needs. It also says what you must **not** touch yet, and why. Read that part twice: somebody has written down a danger, and has decided to live with it until December.

[[harden]]

## Act 1: two rules that do not cry wolf

Back to your desk. In `rules` there are two days of programs. On the normal day nothing happened. On the other day, a colleague played the part of a stranger:

```run
cd ~/meridian/1-before/rules
sigma-try shell.yml
```

You see the problem. That rule is right, and in a week nobody will read it.

- `shell.yml` is written. Make it quiet, with an exception as small as you can.
- `pack.yml` does not exist. Before somebody takes the papers out, they pack them: `tar` with something of `/srv/files/`. The copy of the night does the same, and it is allowed.

[[rules]]

Think about your second exception. It trusts whatever `nightly.sh` starts. Until an hour ago, anybody on that machine could write inside `nightly.sh`. A rule is as good as the machine under it.

**End of the first act.** This is a good place to stop until another day. Write in the notebook what is still open, and who knows it.

## Act 2: a customer calls

Three weeks later. Hugo has repaired the record that had stopped, and nobody has dared to touch the clock.

```run
cd ~/meridian/2-case
cat README.txt
cat calendar.txt
```

(If you have started the machine again since act 1, find the minutes of the clock again. It is another number.)

Take a sheet with three columns: *when, in UTC*, *what*, *where I saw it*. You have eleven days, seven files and a lot of noise. Every server on the internet has robots at the door, all day. A robot that does not get in is weather, and not a case.

[[since]]

[[how]]

## Act 2: from web to files

The website has no papers of customers. If somebody writes to a customer with their name and address, the stranger did not stay on `web`.

[[second]]

[[much]]

You have also seen somebody who works at night, makes an account, packs a folder and writes in a file of keys. And somebody who comes in at night, with a password, from a hotel. If you put those two in your report, one innocent person will have a very bad Monday.

What saved them? A calendar that somebody had written **before**. Say it in your report: it is cheap, and it works.

**End of the second act.** Before you stop, write ten lines: the hours in UTC, the account on each machine, the addresses, the folder, the bytes. That is a handover, and tomorrow you are the colleague who receives it.

## Act 3: before you touch anything

> If you have started the machine again since act 2, the case has other names. `~/meridian/3-answer/handover.txt` tells you the new one in a few lines. If not, leave it closed: it has the answers of act 2.

It is Thursday morning. In the tab `root@target`, let the three weeks pass on the machine too:

```
root@target:~# three-weeks-later
```

What they left is there now, and it is running. What leaves the company leaves once each night, so you have some hours. Your hand is already going to the keyboard. Stop it.

[[order]]

## Act 3: out, and without a way back

First, your evidence: a folder in `/root` with the program and its hash. Then close.

You need two lists. One is in `README.txt`: whom this machine may call. The other one, you make it yourself, from what they did with `sudo` on `files`. Nobody will tell you its names here.

Hugo, Pablo and the shop go on working while you do it. Only the program whose key was taken has to wait for a new one.

[[out]]

You have taken out what you know. They could do everything on this machine for days, so in the report you will ask for a new one, made from zero.

## Act 3: next time, the machine answers first

Nobody was looking at those nights. An alarm for *this machine has called an address for the first time* is easy. What is missing is somebody who answers at three in the morning.

You have a week of those alerts, and a `playbook.py` that only rings. On Wednesday the shop changes something, and it calls many new places in a few minutes:

```run
cd ~/meridian/3-answer
cat playbook.py
cat ours.csv
replay
```

| Piece | What it does |
|---|---|
| `do.block(address, 30)` | forbids the calls to that address, for thirty minutes |
| `do.wake("text")` | rings the phone. The same text rings only once an hour |
| `do.last_hour` | how many times it has blocked in the last hour |

[[playbook]]

## Act 3: two numbers and one page

An attack that is over is still two numbers: how long it took you to see it, and how long to stop it. The second one you have on your own sheet, from the call until your wall. The first one is the one that hurts:

[[time]]

And there is a clock that is not yours. You know it from **The Worst Morning**: what left has names of people.

[[law]]

Now close the terminal. Iris, the director, has ten minutes and does not know what SSH is.

[[report]]

## What you can do now

You have received a company, you have prepared it, you have found in eleven days of noise the few lines that count, you have put somebody out in the right order, and you have told it to two people who are not technicians. That is the whole job of a defender, and you have done it alone.

Save the report and the two rules for your portfolio. They are yours, and there is no real company in them. How many hints did you open, and of which act? Repeat the rooms of that act, and not the others.

Write your five lines in the notebook. If you have not yet been on the other side, that exam is **Capstone Red: Somebody Else's Network**. And if you have, what is left is to tell it: **Show Your Work**.
