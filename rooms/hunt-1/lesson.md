## Looking when nothing rings

Until now, there was always an alert or a victim. But rules only find what somebody has imagined before. **Threat hunting** starts at the other end: *let us suppose that somebody is already inside. What would I see?*

```
 alert  ──► I investigate                    (they tell me)
 idea   ──► I look ──► I find something, or I learn what is normal       (I go and look)
```

A hunt starts with a **hypothesis**, a sentence that can be wrong:

> *If somebody had left a program on one of our computers, it would start by itself, and it would not be on the others.*

Press **Start machine**, and test it.

```run
cd ~/hunt
head -4 startup.csv connections.csv
```

| File | One line for each… |
|---|---|
| `startup.csv` | program that starts by itself on a computer, with its publisher (the company that made it) |
| `connections.csv` | time that a computer called a place on the internet |

## Stacking: what is rare?

In a company, computers look like each other. If you pile up equal things and count them, what is strange ends up at the bottom:

```
 40  ██████████████████████  /usr/bin/nm-applet
 23  █████████████           /usr/bin/nextcloud
  1  ▌                       ???                      ◄── look here
```

This is called **stacking**, and you already know the end of the chain: `sort | uniq -c | sort -n`. Without the `r`, the smallest numbers go first.

Two things are in the way:

- The first line has the names of the columns. `tail -n +2 FILE` shows the file from line 2 on.
- Each line starts with the name of a computer, so no two lines are equal. Keep only the others, with the `cut` of **Make the Shell Work for You**. It can keep several pieces: `-f1,4` is the first and the fourth.

Rare does not mean bad: somebody has to be the only designer. It means that it is worth two minutes.

[[rare]]

## A common language: ATT&CK

If you say *it copied itself into the start of the session*, and I say *it had persistence*, are we talking about the same thing?

**MITRE ATT&CK** is a public catalogue of what attackers do, taken from real cases. It has two main levels, and reports add a third one:

| Word | It answers | Example |
|---|---|---|
| **Tactic** | *what for?* | Persistence: to be able to come back |
| **Technique** | *how?* | `T1136`: by creating an account |
| **Procedure** | *how exactly, this time?* | the group ran `net user helper7 /add` on each server at 02:00 |

Reports, tools and job offers use these numbers. You do not have to learn them by heart. You have to know how to look for them. The complete catalogue is at `attack.mitre.org`, and here you have ten techniques:

```run
head -4 attack.csv
```

The tactic *Stealth* was part of *Defense Evasion* until 2026. You will still see the old name.

A number with a point, such as `T1136.001`, is a **sub-technique**: a more exact *how*. It is still general. A procedure has the names and the hours of one case.

Three tactics happen when somebody is already inside:

| Tactic | What for | What you may see |
|---|---|---|
| **Discovery** | to learn what there is | `whoami /groups`, `net view`, `net group "domain admins" /domain` (who rules here?), `nltest /domain_trusts` (which other domains trust this one?) |
| **Credential Access** | to steal passwords | a program that reads where Windows keeps the logins |
| **Lateral Movement** | to go to the next machine | logins from one office computer to another |

*Reconnaissance* is also looking around, but from outside, **before** they get in.

[[masquerade]]

[[autostart]]

Put your cases on the big table of ATT&CK, with one colour for each square: many cases, dark; none, white. It is a **heat map**, and ATT&CK has a free program for painting it, the **Navigator**. Do it twice: once with what the attackers of your sector do, and once with what your rules can see. Where the first one is dark and the second one is white, there is your next hunt. To put a threat on that table is called **threat mapping**.

## The heartbeat

A program that waits for instructions has to ask from time to time: *is there anything for me?* As it is behind your firewall, nobody can call it from outside: it has to make the call itself. This is called **beaconing**, and it looks like a heartbeat:

```
 a person    │▌▌ ▌      ▌          ▌▌▌▌            ▌  ▌
 a program   │▌    ▌    ▌    ▌    ▌    ▌    ▌    ▌    ▌
             └──────────────────────────────────────────► time
```

Good programs do it too: the mail program, the updates. So the rhythm is only half of the answer. The other half is **where** it calls.

You already suspect one computer: the one with the strange program. Its line in `startup.csv` says which one it is. Start with its connections.

[[beacon]]

## Do it for the forty

By hand you have looked at one computer. A program can look at all of them. Here is the first half. Type `nano ~/beacon.py`, copy this program and paste it there:

```python
import sys
from datetime import datetime

calls = {}                                # (computer, destination) -> list of times
for line in open(sys.argv[1]):
    if line.startswith("time"):           # the first line only has the names
        continue
    when, computer, destination, size = line.strip().split(",")
    seconds = datetime.strptime(when, "%Y-%m-%dT%H:%M:%SZ").timestamp()
    calls.setdefault((computer, destination), []).append(seconds)

for (computer, destination), times in calls.items():
    print(computer, destination, len(times))
```

What is new:

| Piece | What it does |
|---|---|
| `split(",")` | cuts at the commas, and not at the spaces |
| `strptime(…).timestamp()` | turns a date into a number of seconds, so that you can subtract |
| `calls.setdefault(key, [])` | the list of that key, or a new empty one. It is `computeIfAbsent` in Java |
| `.append(seconds)` | adds one to the list |
| `calls.items()` | goes through the keys and the values at the same time |

The key of this dictionary is a pair, like the machine and the port in **Small Tools, Big Help**.

Save it, and run it. You will see each pair, and how many times it called:

```run
python3 ~/beacon.py connections.csv
```

## Is it regular?

Now the second half. For each pair you have `times`, a list of seconds that is already in order. A heartbeat always waits the same between one call and the next, so you need the **gaps**. Put the list next to itself, moved one place:

```python
times      = [1000, 1301, 1599]
times[1:]  = [1301, 1599]                 # from position 1 to the end

for a, b in zip(times, times[1:]):        # a, b = 1000, 1301   and then   1301, 1599
    print(b - a)                          # 301   and then   298
```

`zip` walks through two lists at the same time. Instead of printing each gap, keep it in a list: it starts as `gaps = []`, and grows with `.append( )`.

A list of numbers can answer questions: `sum(gaps)`, `min(gaps)` and `max(gaps)`. And the `&&` of Java is written `and`.

In your program, change the last line: print the pair only if it is regular. With `connections.csv`, it must print only one line, the pair that you found by hand.

[[tool]]

## A hunt of your own

You have tested one idea. `attack.csv` has many more.

[[hypothesis]]

## Does the alarm work?

You hunted and found nothing. Is the house clean, or is the alarm broken? There is a way to know: somebody does, on purpose and with permission, a small and harmless piece of a technique, and you look if the alert rings. It is called **breach and attack simulation** (**BAS**):

| Program | How it works |
|---|---|
| **Atomic Red Team** | a free library of very small tests. Each one is for one technique of ATT&CK, and it says how to clean up afterwards |
| **Caldera** | free, of MITRE. It joins several steps and does them alone, as an adversary would |

The result is a list: *technique, did we see it, in how many minutes*. The white squares of your heat map become red or green. As always: on a machine for tests, with permission, and after telling the ones who watch.

## What you can do now

You can start with an idea and no alert, find what is rare, recognise a heartbeat, and name what you find in the language of the profession.

Write your five lines in the notebook. From now on, write the ATT&CK number in your notes when you know it. Next comes **Safe Dissection**: what to do with a program that you do not trust.
