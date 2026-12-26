## Three hours without lamps

Last March Leo moved the machine of the orders one Friday at six. It was five minutes. The website came back, so he went home. On Monday the labels did not print for three hours, and the van left empty.

There was no attacker. Leo had done his part well. What was missing was everything **around** it. In **The Paper That Works** you met the six questions. Here you go with one change, the number 118, from the first word to the last paper.

This is the road, with the names that an exam uses:

| Step | Official name | It answers |
|---|---|---|
| somebody writes what and why | **change request** | is it worth it? |
| we look at what it touches | **impact analysis** | who will notice? |
| we try it on a copy, and keep what came out | **test results** | how do we know? |
| somebody with the right to do it says yes | **approval** | who answers for it? |
| we tell the people | **notice** | when, and until when? |
| it is done at its hour, and checked | **maintenance window** | does it work? |
| the papers and the ticket are finished | **documentation, closing** | what is true now? |

Each step gives something to the next one. The board cannot vote without the results of the trial, and you cannot announce an hour that nobody has approved.

[[road]]

Press **Start machine**. Today is Monday 4 October 2027, and this is the request that Leo has written:

```run
cd ~/change
ls
cat request.txt
```

The top is quite good. It has a reason, a version and a **backout plan** (the *way back*). The bottom is empty, and you are going to fill it.

## Who has to know?

A **stakeholder** is anybody who wins or loses something with the change. They are not only the ones who give orders. For each change there are four kinds:

| | Who | What we want from them |
|---|---|---|
| the **owner** | answers for the thing: here, the orders | the yes |
| whoever **does** it | Ada | the plan, and the hands |
| whoever **uses** it | the owners of the programs that need it | to be heard before, and told when |
| whoever **looks after** the rest | the ones of security, the ones who answer the telephone | not to be surprised |

`programs.csv` says who the owner of each program is. The owner is never *whoever asks for it*: Leo cannot give himself permission.

And who uses it? Leo has written the ones that he remembers, after `it touches`. Do not trust memory: ask the machine. This is one week of connections to `orders-db`:

```run
column -s, -t programs.csv
head -5 connections.csv
```

What needs another thing to work has a **dependency** on it. You know the word for libraries. Between programs it is the same, and nobody writes them in a `pom.xml`.

Take the column of the programs, and count them with `sort` and `uniq -c`, as in **First Shell**. The one that matters is almost never the one with many lines.

[[forgotten]]

## Not every change needs a meeting

If each new laptop needs a meeting, people will change things in secret. So there are three kinds:

| Kind | When | Who says yes |
|---|---|---|
| **standard** | small, done many times, with its steps written down | it was approved once, for always |
| **normal** | the rest | the board, before |
| **emergency** | waiting does more harm than the change | two or three people, by telephone. The paper is written **after**, but it is written |

The board is the **change advisory board** (**CAB**). At Lantern it is four people on Mondays at ten: Ada for the machines, Leo for the programs, Tom for the warehouse, and Nina because she owns the orders. They look at the request, ask what nobody has thought of, and see if two changes fall on the same day. It **advises**. The owner still answers for the thing.

A change is an emergency because of the harm, and not because of the hurry of whoever asks for it.

There are also **restricted activities**: things that nobody may do on certain days, or while a change is being done. Read ours:

```run
cat rules-of-changes.txt
```

Rule 2 is a **change freeze**. Rule 5 looks exaggerated until the day that somebody *also repairs one small thing*. Then something breaks, and nobody knows which of the two changes did it. A small extra thing is a new request.

[[board]]

## How long will it hurt?

**Downtime** is the time when people cannot use the thing. It is not guessed. It is added:

```run
column -s, -t plan.csv
column -s, -t windows.csv
```

Not all the minutes hurt. While the first big copy is made, the shop goes on selling. Keep two numbers apart:

```
 downtime you expect  =  the steps with the shop closed, if all goes well
 the window           ≥  that downtime  +  the way back
```

Why the way back too? Because if the last check fails, you still need time to undo it. A window without room for that is a bet.

Then, the **test results**. *We have tried it* is not a result. A result says what was tried, **with which version**, on what data, and what came out of each check, also of the way back:

```run
cat tests/1.txt
```

There are four trials. Three of them prove nothing about Tuesday morning, or whichever morning you choose: another version, a check that failed, or something that nobody tried.

And the notice, `notice.txt`. It says when, until when, what stops, and whom to call. It does not say why the disk is ill. Promise **the end of the window**, and not your best hope. If you open earlier, everybody is happy.

Tell the ones who are touched, all of them, and only them. Whoever receives forty notices a month does not read the one that matters.

Open the files with `nano request.txt` and `nano notice.txt`. Write names and hours after the two points (`:`), as they are in the tables. Do not forget to add to `it touches` the one that you have found.

[[request]]

## The list that only knows the old address

The board has said yes. Now, the **technical implications**: what moves inside the machines when you move one thing. The first one is a list.

| | Says | If something new arrives |
|---|---|---|
| **allow list** | only these may pass | it stays **out** until somebody writes it |
| **deny list** | everybody may pass, except these | it comes **in** until somebody writes it |

An allow list is safer, and it breaks more changes. It knows addresses, names or fingerprints of programs, and a change gives new ones. A machine with a new address is a stranger. With an allow list of programs, so is the new version of a program that yesterday was on the list.

You know the rules of a firewall from **The Map of a Company**. This list uses addresses, and here are their names:

```run
column -s, -t machines.csv
cat allow.txt
```

Leo has already written the lines of the new machine, below. The old ones stay, because the way back needs them. (And on the last day of the way back they are taken away. If not, whoever receives that address next year also receives its permissions.)

In the last trial, the firewall wrote what it did not let through:

```run
cat denied.log
```

Be careful. In that log there is something that you need, and there are also things that are **well** denied. The question for each line is: *did this already work with the old machine?*

[[allow]]

## What falls when you restart it

A new setting or a new version is often read only when a program starts. So almost every change ends in a restart, and restarts are not all the same:

| | What stops | Who notices |
|---|---|---|
| **reload** | nothing: the program reads its settings again. Not all of them can do it | nobody |
| **application restart** | the program that people have in front of them | whoever is using it. They are thrown out, and lose what they had not saved |
| **service restart** | a program in the background, for some seconds | the **other programs** that were asking it. Some join again by themselves, and others stay broken until you restart them too |
| **machine restart** | everything that lives on it | everybody, for minutes. It is needed for a new kernel, the heart of the system |

So before each one there are two questions: *who has something half written?*, and *who depends on this?*

[[restarts]]

The second question gives you the **order**. First, the one that needs nobody. Then, the ones that only need what is already up. To stop them, it is the other way round.

```
  start:   database ──► stock ──► shop
  stop:    shop ──► stock ──► database
```

```run
column -s, -t services.csv
```

The column `needs` says what has to be there before each one. Restart everything that hangs from `orders-db`, directly or through another one. Leave in peace what does not: a service that you do not touch does not break.

Write `order.txt` with `nano`, one name in each line.

[[order]]

## The program from 2009

The program of the labels is a **legacy application**: it is still needed, and nobody repairs it any more. Its company closed in 2016. It only speaks an old encryption, TLS 1.0, and the new machine refuses it, and does well.

There are two bad ways out. One is to switch the old encryption on for everybody. The other one is to leave the disk to die, because *we do not touch that*. The good one has four words:

1. **Isolate it.** The old encryption is accepted from one address only, the computer of the labels, and that computer talks with nothing else.
2. **Compensate.** What you cannot repair inside, you watch from outside: an alarm if it talks with anybody new. It is a *compensating* control.
3. **Try it first**, before any other thing. If a change breaks something, it will be this.
4. **Write it down.** An exception with an owner, a reason and a **last day**, and a plan to replace it.

Also write what only one person knows: that it has to be closed from its menu, that it takes two minutes to start. Nobody else can guess it.

## Forward or back?

The hour has come, and check 3 fails. There are two ways out:

- **Go back**: use the backout plan. We are as we were yesterday.
- **Fail forward**: do not go back. Repair it, and go on with the new one.

Failing forward sounds brave, and it is only right when you can say yes to three things: *we know the cause*, *the repair is small and we know how to do it*, and *there is time left for the way back if it does not work*. If one of them fails, you go back.

There is one exception. Sometimes there is **no way back any more**, because the new machine already has sales that the old one does not know. Then forward is the only road, and you want to know it **before** you open the doors.

For the time, one hour is written on the paper before beginning:

```
 last minute to decide  =  end of the window  −  minutes of the way back
```

At that minute nobody argues. *I almost have it* is what everybody says at that minute.

[[forward]]

## The drawing lies since this morning

It went well, with a fright:

```run
cat morning.log
```

Everybody wants to go for a coffee. But since 06:00 the papers of Lantern lie, and somebody will believe them on the worst night of the year. What do you update?

| Paper | Does it change? |
|---|---|
| **policy** | almost never: it says what we want. If a change goes against it, that is a talk with Vera, and not a line to correct |
| **standard** | when a number changes: a version, a length |
| **procedure** | almost always: it has steps, names and addresses |
| **network diagram** and inventory | always, if something moves, comes or goes |
| **old tickets** | never. They say what was true on that day |

To look for the old address in many files at once, give `grep` all of them. It writes the name of the file before each line:

```
grep 10.13.99.9 papers/*
```

It is a good beginning, and it is not enough. It only finds what is written exactly like that. Open the drawing with your eyes too:

```run
ls papers
cat papers/drawing.txt
```

Each paper has a number of version, and this is **version control**: when you change a paper, its number goes up. If not, there are two different drawings with a 7, and each person trusts theirs.

At last, the ticket is closed. `closing.txt` says how it ended (`done`, or `went back`), the **real** times, what was different from the plan, and what is left. The next person will plan with your real numbers. Correct the papers, and then fill in the closing.

[[papers]]

## A recipe for whoever comes after

At 06:27 Ada knew what to do with the labels because Ada knows everything. One day she will be on a plane.

A **standard operating procedure** (**SOP**) is the procedure for a job that is repeated, always done in the same way. It is the *procedure* that you already know, with the name that the exam gives it. A good one has:

- **when** it is used, and who may use it
- **before**: what to check, and whom to tell
- **the steps**, one action in each, with what you should see after it
- **if it goes wrong**: at which point you stop, and whom you call
- an **owner**, a version and a date

How do you know if it is good? Give it to somebody who has never done it, and be quiet. And there is a prize: when a change has a good SOP and has gone well many times, the board can make it a *standard* change.

[[sop]]

## What you can do now

You can take a change from the request to the closing: find who depends on it, know who says yes, add the downtime, choose the hour, repair the list that did not know the new address, restart in order, decide between forward and back, and leave papers that tell the truth.

None of this is slow. Slow was the Monday of the van.

Write your five lines in the notebook. For your portfolio, take a program of your own and write the SOP of putting a new version. Next comes **Somebody Else's Keys**: this change was made by your own people, and there are forty companies that also touch your house. (The words of this room come back all together in **The Words of the Exam**.)
