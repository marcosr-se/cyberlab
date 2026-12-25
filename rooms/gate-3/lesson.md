## The exam of the systems

There is no lesson. Lantern has bought a small **glass foundry**, with its server inside. Nobody has looked after it for years, and last night something happened there. Tomorrow it joins the network of the company, so today is the day to look.

**The rules:**

- Your notebook, the list of commands and the earlier rooms are allowed.
- The first hint only says which rooms to look at.
- After 20 minutes without moving forward, open another hint. If you need several solutions, it is not a failure: it tells you which room to repeat.
- It takes about five hours, in two or three days: half here, and half outside. If you stop the machine, the next one is different, so write down what you did and not only what you found.

Press **Start machine**. Begin with the paper that explains what everything is for:

```run
cat README.txt
```

On a real server, somebody works while you repair. It is the same here: each check looks first at whether **everybody can still do their work**.

## The doors

What answers from outside, and how does one come in? There are four things to close, and all of them are in `README.txt`, if you read it slowly.

[[doors]]

## The way up

Imagine that somebody has the account of the intern. Go through your list, the one that you wrote in **Climbing to Root II**. There are **six** ways to become root, and you have repaired one of each before. The check does not tell you where they are. It tells you how many are left.

[[up]]

## Last night

The four records of `/var/log/foundry` are from the night before you arrived:

```run
ls -l /var/log/foundry
head -3 /var/log/foundry/calls.log
```

In `calls.log` there is the time, to whom, at which port, how many seconds, and how many bytes went out and came in. In `programs.log`, who started each program, and from which one.

[[came]]

[[way]]

[[call]]

## Will they come back?

Before they left, they made sure that they did not need to climb again.

[[back]]

[[close]]

## Now without a lesson, and without us

The other half of the exam is not ours, and nobody will tell you what there is inside. In TryHackMe, choose **two** of these three. They are for beginners, and they do not say how it is done:

- [LazyAdmin](https://tryhackme.com/room/lazyadmin)
- [Agent Sudo](https://tryhackme.com/room/agentsudoctf)
- [Startup](https://tryhackme.com/room/startup)

(Look at the label before you begin. If one is not free any more, choose another easy one of Linux with the label **Free**.)

The rules are the ones of a real exam: a clock, your notes, and no written solutions of other people. If after 90 minutes you have not moved, close it and go on another day. In the notebook, write each thing that you try, with the hour. You will need it for the next question.

[[outside]]

## Tell somebody

[[report]]

## What you can do now

You have received a server that nobody understood, and you hand over one that only does what it has to. You know who was there, how they climbed, and why they cannot come back. And you have looked at two machines that nobody had explained to you.

Those are three different jobs: administrator, defender and tester. In a small company, they are the same person.

Write your five lines in the notebook. If a part has cost you two hints or more, repeat its room this week. Then, three roads: **A Day in the SOC** if you have not done stage 4 yet, the code of stage 5, or, when you have written your first report, a whole network in **Capstone Red: Somebody Else's Network**.
