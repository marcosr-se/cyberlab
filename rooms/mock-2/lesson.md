## One day, one queue, one report

The exams of defence that people ask for in a first job are not a list of questions. **SAL1** and **BTL1** last up to 24 hours: they give you records, you investigate, and you write. This is a rehearsal of that, made here, with a case of its own. It does not copy any real exam.

There is nothing new to learn in it. What you train is to go on when nobody tells you which room it is about.

| | In this rehearsal |
|---|---|
| **Investigate** | 6 hours, with the clock running |
| **Write** | 2 hours, after a real break |
| **Allowed** | your notebook, the manuals, the earlier rooms, the internet |
| **Not allowed** | an assistant that thinks for you, and the solutions |
| **Hints** | the first one is free: it only names the rooms. Each of the others is written down, with its hour |

Read the official page of the exam that you want in the week when you pay for it. The hours, the tools and the rules change.

## Before the clock

- One page with four columns: *when (UTC)*, *what*, *which machine*, *where I saw it*.
- Another page with two lists: **accounts that I do not trust** and **machines that I do not trust**. Each time that one grows, go back and ask about the new one.
- Water, food, and the telephone in another room.

Press **Start machine**, and write the hour.

```run
cd ~/records
cat README.txt
```

You have the two languages of **Same Question, Other Words**. Use the one of your exam: `spl` for the ones with Splunk, `kql` for Microsoft.

```run
spl 'index=alerts | stats count by rule'
```

```run
kql 'Alerts | summarize count() by Rule'
```

## The queue

Between thirty and forty alerts. Do not begin with the first one. Look at them all for ten minutes, and make groups.

[[planned]]

[[other]]

## The first door

One reminder for this step. PowerShell can receive a command in Base64, after `-enc`, and it writes **two bytes for each letter**. One of them is empty. `tr -d '\0'` deletes the empty ones:

```run
echo 'aABvAGwAYQA=' | base64 -d | tr -d '\0'
```

[[domain]]

[[opened]]

[[download]]

## They want to stay

[[task]]

[[account]]

[[erased]]

## And from here, where?

If you have been on the same question for forty minutes, write what you know and go to the next one. In the real exam that decides more marks than any command.

[[hop]]

## What they took away

[[folder]]

[[mega]]

[[leaves]]

## So that tomorrow you see it at the first minute

[[hunt]]

## The evening

[[order]]

[[notes]]

**Stop the clock.** Eat, and walk. The report is written with a fresh head, and with the machine still on in case you need one more piece of evidence.

[[report]]

## The rest of the rehearsal

This case is made of records. The real exams also have what Cyberlab cannot give you: a real Splunk and a real Windows. You do not have to install anything. They run in the machines of others, and you go in with the browser:

- **Splunk**: *Boss of the SOC*, in the page *Practice*. Do one whole edition with this same clock.
- **A story from the beginning to the end, in KQL**: *KC7*, on the same page.
- **Windows from the inside**: the block of that name in *Practice*.

When you finish, write three lines in the notebook: where I lost the most time, which question I did not know how to ask, and what I did not write in the report. The next rehearsal begins with those three lines. What is left is to tell it: **Show Your Work**.
