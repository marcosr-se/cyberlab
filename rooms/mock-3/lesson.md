## One program, one day, one audit

There are exams where you do not attack a machine from outside. They give you its code. In the **OSWE** you have 48 hours for it, and then a report. In a job, it is called an audit, or a code review.

This is a rehearsal, with a program and a month of records of its own. It does not copy any real exam. There is one thing that is new, and on purpose: it is **not in Java**. It is in Python, about two hundred lines, without any framework. In an exam nobody asks you which language you like.

| | In this rehearsal |
|---|---|
| **Read, repair and investigate** | 7 hours, with the clock running |
| **Write** | 3 hours, on the next day |
| **Allowed** | your notebook, the manual of Python, the earlier rooms |
| **Not allowed** | an assistant that reads the code for you, a scanner, and the solutions |
| **Hints** | the first one is free: it only names the rooms. Each of the others is written down, with its hour |

Read the official page of your exam in the week when you pay for it. The hours and the rules change.

Press **Start machine**, and write the hour.

```run
cd ~/audit
cat README.txt
```

There is no website to open. `quay-visit` calls the program directly, and shows you the status and the page:

```run
quay-visit GET '/trips?sort=price'
```

```run
quay-visit POST /login 'name=alba&password=alba-7Kp'
```

Copy the `card=…` that comes back, up to the `;`. With it you are Alba:

```
quay-visit -c 'card=alba.…' GET '/ticket?id=301'
```

If you stop the machine, copy your `app.py` first in your notebook. The next one begins from zero.

## First, all of it

```run
less quay/app.py
```

The first hour is for reading, without touching anything. There are **eight flaws**, one in each of eight doors, and next to each one there is something that looks like a protection.

If a word of Python is strange to you, write it down and go on. Two that you will need: `form.get("sort", "day")` is what the visitor sent in `sort`, or `day` if they sent nothing. And `f"… {sort}"` puts the text of a variable inside another text, as the `+` of Java.

[[map]]

## What can be read

`nano quay/app.py`, one repair, one visit. The check does not tell you which ones are left: only how many.

[[read]]

## What can be changed

If you have been on the same one for forty minutes, leave it marked and go to the next one.

[[write]]

## What happened in November

The program has been on the internet for a month with its eight flaws. The record has this shape:

```run
head -4 access.log
```

In an address, `%7B` is `{`, `%7D` is `}`, `%5B` is `[` and `%5D` is `]`.

[[reader]]

[[read-count]]

## The stranger

[[borrowed]]

[[old]]

[[chain]]

## So that it does not come back

[[test]]

**Stop the clock.** Sleep in the middle.

## The next day

[[audit]]

## The rest of the rehearsal

An exam of this kind also has things that are not here: programs of thousands of lines, in PHP, C# or JavaScript, and a debugger. To train that, choose a small free project in a language that you do not know, and do with it only the first hour of this room: the map. **Capstone Code: Real World** tells you how to go on, and how to warn its authors.

For the web without the code, the blocks about the web of the page *Practice* are the best rehearsal of the **CWES**.

Write three lines in the notebook: which door took you the most time, which protection convinced you when it should not have, and what was missing in your report. If you are thinking of paying for one of these exams, read **Before You Pay** first. And what is left is to tell it: **Show Your Work**.
