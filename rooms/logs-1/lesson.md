## The morning after

It is 23 December. A colleague tells you that the server `lantern` is *a bit slow*, and that there is a user nobody knows. You have three files, and nobody else to ask.

Press **Start machine**, and start with what somebody has left written for you:

```run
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
Dec 23 00:20:41 lantern sshd[4121]: Failed password for ada from 192.0.2.7 port 51234 ssh2
└─────1───────┘ └──2──┘ └────3────┘ └───────────────────────4─────────────────────────────┘
     when       machine   program                     what happened
```

| It says | It means |
|---|---|
| `Failed password` | somebody tried and could not get in |
| `Accepted password` | somebody got in |
| `sudo: … COMMAND=` | somebody used administrator permissions, and for what |

`sshd` is the program that receives SSH logins, and the number is its PID. What a person does after logging in is started by it.

Any server on the internet receives hundreds of failed logins every day, from robots that try common names. That is noise. You are looking for something else.

## Who got in?

You need two new options of `grep`, and one symbol:

| You type | You get |
|---|---|
| `grep -c Failed auth.log` | only **how many** lines have it (*count*) |
| `grep -v Failed auth.log` | the lines that do **not** have it |
| `grep 'from 10\.' auth.log` | the lines with `from 10.` |

For `grep`, a dot alone means *any character*. A real dot is written `\.`, and the text goes between quotes. Try these two:

```run
grep -c Failed auth.log
grep 'from 10\.' auth.log
```

The second one shows the logins from the office. As you saw in **A Day in the SOC**, those addresses are inside.

[[address]]

[[account]]

Before somebody gets in, they often ask *what is there?* To make a list of what exists is called **enumeration**, and it leaves a shape in the records:

| What you see | What they are listing |
|---|---|
| `Invalid user admin`, `Invalid user test`, `Invalid user oracle`…, one try for each | the **accounts** that exist |
| many answers `404`, one after the other, for `/old`, `/backup`, `/admin`… | the **pages** of a website |
| one address that knocks at many ports | the **services** |

The most interesting line is the one that is different: the name that did not say *invalid*, or the page that answered `200`.

## Two clocks

One of the most common mistakes in an investigation is to compare two files that use different clocks. An hour of difference is enough to put the consequence before the cause.

Choose one clock for your notes, always the same one. Professionals use **UTC**. `README.txt` says which clock each file uses.

There is a second problem: a clock that is simply wrong. A machine that is ten minutes ahead writes ten minutes too many in every line, and no change of zone repairs that. So all the machines of a company ask the same source for the time, with **NTP** (*Network Time Protocol*). If one machine never fits with the others, look at its NTP first. Until it is repaired, write in your notes how far away its clock is.

[[utc]]

## Before the attack

Attackers look first and act later. If you know the address, you can look for it in **all** the other files.

The website has its own log, `access.log`. You know every word of it from **How the Web Talks**:

```
2026-12-22T17:01:59Z 192.0.2.205 GET /news 200 3805
└──── when, UTC ───┘ └ address ┘ │   │     │   └─ size
                                 │   │     └───── status
                                 │   └─────────── page
                                 └─────────────── method
```

[[file]]

## After the attack

What does somebody do when they get in? Almost always the same things, and in this order:

1. See who they are and what they may do.
2. Make sure that they can **come back**, even if you change the password.
3. Look for what they came for.

The second one is called **persistence**, and you already met it in **Windows for Linux People**. On Linux, one way is to create a user, and it takes two commands:

| Command | What it does |
|---|---|
| `useradd NAME` | creates a user |
| `usermod -aG sudo NAME` | adds it to the group `sudo`: from then on, it may do everything |

Both need administrator permissions, so `sudo` writes them down.

[[newuser]]

## Programs that run by themselves

`cron` is the clock of Linux: it has a list of **scheduled tasks**, and starts each one at its time. `crontab -e` is the command that changes your list (*edit*), and with `sudo` it changes the one of root. The log of `cron` has the user and the command:

```
Dec 23 00:30:01 lantern CRON[913]: (www-data) CMD (/usr/local/bin/rotate-photos.sh)
                                   └─ user ─┘      └────────── command ──────────┘
```

`www-data` is the user of the website. The line with `/etc/cron.hourly` is normal too: every Debian has it.

To compare lines, first take away what is always different, such as the time. `grep -o` shows **only** the part that matches (*only*). And `.*` means *anything, until the end*:

```run
grep -o 'COMMAND=.*' auth.log
```

[[persist]]

## Tell the story

A **timeline** is the most important result of an investigation. Everybody understands it, and the gaps show you what you do not know yet.

[[timeline]]

## Next time, without reading

You have found it by hand once. The second time, let a script do it. You know most of the pieces from **Make the Shell Work for You**: `for`, `if`, `$( )` and `cut`. Only three are new:

| Piece | What it does |
|---|---|
| `grep -E '[0-9.]+'` | understands more symbols (*extended*): `[0-9.]` is one digit or dot, and `+` means *one or more* |
| `sort -u` | sorts, and removes the repeated lines (*unique*) |
| `[ "$n" -ge 10 ]` | true when `n` is 10 or more (*greater or equal*) |

Together they make a list. For example, all the names that somebody tried (`[a-z0-9]` is one small letter or digit):

```run
grep -oE 'for [a-z0-9]+' auth.log | sort -u
```

## Your own detector

Think of it in two parts:

```
 1. the list of addresses that got in, each one only once
 2. for each address:  count its failures  ──►  10 or more?  ──►  print it
```

**A trap.** `from 10.0.0.1` is also the beginning of `from 10.0.0.12`. When you count, include the space that comes after the address: `"from $ip "`.

To try it, give it permission with `chmod u+x ~/brute.sh`, and then run `~/brute.sh auth.log`. It must print the address that you already know, and nothing else.

[[detector]]

## What you can do now

You can follow one attacker through several logs, put everything on one clock, and turn it into a tool that will warn you next time.

The timeline that you wrote is an excellent page for your portfolio. Write your five lines in the notebook too. Next comes **One Place for Every Log**: the same questions, for a whole company.
