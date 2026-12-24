## Looking when nothing rings

Until now, there was always an alert or a victim. But rules only find what somebody has imagined before. **Threat hunting** starts at the other end: *let us suppose that somebody is already inside. What would I see?*

```
 alert  ──► I investigate                    (they tell me)
 idea   ──► I look ──► I find something, or I learn what is normal       (I go and look)
```

A hunt starts with a **hypothesis**, a sentence that can be wrong:

> *If somebody had left a program on one of our computers, it would start by itself, and it would not be on the others.*

Press **Start machine**, and test it.

```
cd ~/hunt
head -4 startup.csv connections.csv
```

## Stacking: what is rare?

In a company, computers look like each other. If you pile up equal things and count them, what is strange ends up at the bottom:

```
 40  ██████████████████████  /usr/bin/nm-applet
 23  █████████████           /usr/bin/nextcloud
  1  ▌                       ???                      ◄── look here
```

This is called **stacking**. You already know how to do it: `sort | uniq -c | sort -n`. With `sort -n`, without the `r`, the smallest numbers go first.

`tail -n +2` leaves out the first line, the one with the names of the columns.

Rare does not mean bad: somebody has to be the only designer. It means that it is worth two minutes.

[[rare]]

## A common language: ATT&CK

If you say *it copied itself into the start of the session*, and I say *it had persistence*, are we talking about the same thing?

**MITRE ATT&CK** is a public catalogue of what attackers do, taken from real cases. It has two levels:

| Word | It answers | Example |
|---|---|---|
| **Tactic** | *what for?* | Persistence: to be able to come back |
| **Technique** | *how?* | `T1136`: by creating an account |

Reports, tools and job offers use these numbers. You do not have to learn them by heart. You have to know how to look for them. The complete catalogue is at `attack.mitre.org`, and here you have a small piece.

[[masquerade]]

[[autostart]]

## The heartbeat

A program that waits for orders has to ask from time to time: *is there anything for me?* As it is behind your firewall, it has to make the call itself. This is called **beaconing**, and it looks like a heartbeat:

```
 a person    │▌▌ ▌      ▌          ▌▌▌▌            ▌  ▌
 a program   │▌    ▌    ▌    ▌    ▌    ▌    ▌    ▌    ▌
             └──────────────────────────────────────────► time
```

Good programs do it too: the mail program, the updates. So the rhythm is only half of the answer. The other half is **where** it calls.

[[beacon]]

## Do it for the forty

By hand you have looked at one computer. A program can look at all of them. Create `~/beacon.py` with this, and finish it:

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
    # times is a list like [1000.0, 1301.0, 1599.0, …], already in order.
    # Is it regular? If it is: print(computer, destination)
```

Two new things:

- `timestamp()` turns a date into a number of seconds, so that you can subtract.
- `calls.setdefault(key, [])` gives you the list of that key, and creates an empty one the first time. It is `computeIfAbsent` in Java.

To subtract each time from the next one, put the list next to itself, moved one place:

```python
times      = [1000, 1301, 1599]
times[1:]  = [1301, 1599]                 # from position 1 to the end
zip(times, times[1:])  →  (1000, 1301), (1301, 1599)
```

[[tool]]

[[hypothesis]]

## What you can do now

You can start with an idea and no alert, find what is rare, recognise a heartbeat, and name what you find in the language of the profession.

Write your five lines in the notebook. From now on, write the ATT&CK number in your notes when you know it.
