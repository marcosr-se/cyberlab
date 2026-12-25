## Your first customer

In stage 3 you learned to go from one machine to the next one. In **Scope and Method** and **Nobody Reads Your Exploit** you learned everything that goes before and after. Here you put it together, once, from the page with the permission to the meeting with the director.

There is no lesson, and there is no machine of ours. The network is in another platform, which has built it so that you can attack it, and says so in its rules: that is your permission.

```
  half a day                 a day and a half                    a day
 ┌────────────┐   ┌────────────────────────────────┐   ┌─────────────────────┐
 │ the page   │──►│ look · think · search · prove  │──►│ report · summary ·  │
 │ the notes  │   │ go on, and look again          │   │ what they would see │
 └────────────┘   └────────────────────────────────┘   └─────────────────────┘
        8 hours in all. A bit less than half of them are writing
```

## Choose the customer

| | Where | What it is like |
|---|---|---|
| **The free road** | [Internal](https://tryhackme.com/room/internal), and afterwards [Relevant](https://tryhackme.com/room/relevant), in TryHackMe | two jobs, with a page from the customer that says what is in and what is out. The first one hides something behind the first door |
| **The road with a real network** | [Wreath](https://tryhackme.com/room/wreath), in TryHackMe. It is Premium | three machines, one behind another, and a person who tells you about them |

(Look at the label before you begin: what is free changes.)

Do not read solutions of other people, not even *only the first step*. If you do it, write it down in the report, as if it were a tool. It is not a sin: it is a fact, and it changes what you have proved.

Read the text of the room as if a customer had sent it, and write the page:

[[page]]

## While you work

Three habits, and the third one is the one that everybody skips:

1. **The clock.** A note for each thing that you try, with its hour in UTC, also when it fails.
2. **The drawing.** When you find a machine, a user or a key, put it in the drawing. When you are stuck, the way on is almost always a line that you have not drawn: *this key, have I tried it in the other place?*
3. **Every door, twice.** When you get in with a new user, look again at everything that you had already looked at. With other eyes you see other things.

If in 90 minutes you have not written anything new, stop. Walk. Then answer these four, on paper:

- What do I **know**, and what do I only **believe**?
- Which ports, users and keys have I **not** used yet?
- What have I tried in **only one** way?
- If I were the one who built this, what would I have left here on purpose?

[[drawing]]

[[stuck]]

## The other side of your notes

This is what makes your report different from the other ones. Take your list of steps, and for each one think like Ada: **where would it have been seen?** You know the logs of the web, of the logins, of the programs and of the network from stage 4.

[[seen]]

## The report

The parts are the ones that you know: half a page for the director, how you did it, the findings with their seven parts, and what you did not try. In a network, one more part comes in: **the story**. It is a short drawing with the way from the first door to the last one, because two medium flaws together can be the whole company.

```
 the page of comments ──► a key in a file ──► the second machine ──► everything
      finding 1              finding 2            finding 3
                                 ▲
                                 └── if ONLY this one were repaired, the way would end here
```

That sentence, *the cheapest cut*, is what a director remembers.

[[story]]

[[report]]

## The meeting

The exams of the best names do not end with the report: some of them ask you to **tell it**, in fifteen minutes, to somebody who does not know what a port is. Set a clock, stand up, and record yourself with the phone:

| Minutes | What |
|---|---|
| 0 to 2 | what they asked for, and the answer, in one sentence |
| 2 to 8 | the story, with the drawing and without commands |
| 8 to 12 | the three things to do first, who does them and how long they take |
| 12 to 15 | what you did not look at, and their questions |

Then watch it. It is horrible, and it works.

[[tell]]

## What you can do now

You have done a complete job: a page, two days of notes, a way through a network, and a report that a person can use on Monday. Keep it in the notebook without the flags. It is the most valuable thing that you have done so far.

Write your five lines in the notebook. When you have rested, **The Long Exam** is the same thing with a clock that does not stop.
