## The morning after

It is 23 December. A colleague tells you that the server `lantern` is *a bit slow*, and that there is a user nobody knows. You have three files, and nobody else to ask.

Press **Start machine**, and start with what somebody has left written for you:

```
cd ~/evidence
cat README.txt
wc -l *.log
```

Investigating is not reading everything. It is asking a small question, finding the answer, and letting it take you to the next question:

```
 who got in? ──► when? ──► what did they do before? ──► and after? ──► can they come back?
```

## The log of logins

`auth.log` has one line for each login and each use of `sudo`:

```
Dec 23 00:20:41 lantern sshd[4121]: Failed password for mia from 203.0.113.7 port 51234 ssh2
└─────1──────┘  └──2──┘ └────3────┘ └────────────────────────4─────────────────────────────┘
     when        machine   program                      what happened
```

| It says | It means |
|---|---|
| `Failed password` | somebody tried and could not get in |
| `Accepted password` | somebody got in |
| `sudo: … COMMAND=` | somebody used administrator permissions, and for what |

Any server on the internet receives hundreds of failed logins every day, from robots that try common names. That is noise. You are looking for something else.

Two options of `grep` that will help: `-v` keeps the lines that do **not** match, and `-c` counts them.

[[address]]

[[account]]

## Two clocks

One of the most common mistakes in an investigation is to compare two files that use different clocks. An hour of difference is enough to put the consequence before the cause.

Choose one clock for your notes, always the same one. Professionals use **UTC**.

[[utc]]

## Before the attack

Attackers look first and act later. If you know the address, you can look for it in **all** the other files.

[[file]]

## After the attack

What does somebody do when they get in? Almost always the same things, and in this order:

1. See who they are and what they may do.
2. Make sure that they can **come back**, even if you change the password.
3. Look for what they came for.

The second one is called **persistence**, and you already met it in **Windows for Linux People**.

[[newuser]]

`cron` is the clock of Linux: it runs programs at the time that you say. Its log has the user and the order:

```
Dec 23 00:30:01 lantern CRON[913]: (www-data) CMD (/usr/local/bin/rotate-photos.sh)
```

[[persist]]

## Tell the story

A **timeline** is the most important result of an investigation. Everybody understands it, and the gaps show you what you do not know yet.

[[timeline]]

## Next time, without reading

You have found it by hand once. The second time, let a script do it.

A new check for your `if`: `-ge` means *greater than or equal*.

[[detector]]

## What you can do now

You can follow one attacker through several logs, put everything on one clock, and turn it into a tool that will warn you next time.

The timeline that you wrote is an excellent page for your portfolio. Write your five lines in the notebook too.
