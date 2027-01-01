## The only thing that they keep

The five nights of **Scope and Method** have ended. You found real flaws in the shop of Lantern Supplies. Tomorrow you go home, and nobody will remember how clever you were. Only one thing stays there: the **report**.

```
 five nights ──► your notes ──► the report ──► somebody repairs it
                                    │
                      if this is bad, the five nights were for nothing
```

It is also the part that most people do badly, so it is a good one to learn.

Press **Start machine**. Everything is in one folder:

```run
cd ~/job
ls
cat page.txt
```

| File | What it is |
|---|---|
| `page.txt` | the permission that you know, in short |
| `notes` | a file for each night, as Iris and you wrote them. Nobody has tidied them |
| `report.md` | an empty report, for you |

## Two readers

A report is not written for you, or for other people who know about security. It has two readers, and they are very different:

```
              ┌──► VERA, the director      has five minutes, and decides
              │                            "What can happen to me? What do I do now?"
 one report ──┤
              │                            has a whole Monday, and repairs
              └──► BRUNO, the programmer   "Where? How do I see it? Is it gone now?"
```

Vera reads half a page, and after it she closes the file. Bruno starts where Vera stops. None of them was there with you at night.

[[readers]]

## First, what do you really know?

Read the notes before you write anything. In `less`, the space bar goes on and `q` leaves:

```run
less notes/night-1.txt
```

There are five files. `cat notes/*` shows all of them, one after the other.

While you read, put each thing in one of these piles:

| Pile | The notes say | Where it goes |
|---|---|---|
| **Proven** | we did this, and we saw that | a finding |
| **Perhaps** | *could it be…?*, and nobody tried | the last section, as something to look at |
| **Not true** | it looked like a flaw, and later we saw that it was not | the last section, with the reason |
| **Not ours** | a machine that is not on the page | never a finding |
| **Nothing** | the tea | nowhere |

One wrong finding is enough: if Bruno loses a morning with something that does not exist, he will not believe the others.

Each hour in the notes is there for a reason. Something that you read at 21:00 can be explained by a line of 21:30.

[[proved]]

[[stranger]]

## A finding has seven parts

This one is from another job of Kettle: the weather station of **When Errors Talk**. Read it as if you were the programmer, and you had never heard of it:

```
### The page of the visits shows the inside of the program when it fails

**Severity:** Low. CVSS-B gives 6.9, because anybody can do it from home. But
what they read does not open any door: it only helps to look for one.

**Where:** http://station.lantern.example/visit?day=

**Steps:**

1. Without logging in, open /visit?day=14. It shows the hour of the visit.
2. Write a word in the place of the number: /visit?day=soon
3. The page shows the names of the classes, and the name of a page of the team.

**What is lost:** a stranger learns how the program is made, and which pages exist.

**Repair:** in the method failed(), write the exception only in the log, and give the
visitor a short text with a reference. If the day is not a number, answer 400.

**How to check the repair:** repeat step 2, and expect a 400 without names of
classes. Then open day 14: it has to work as before.
```

| Part | The question that it answers |
|---|---|
| Title | what happens? |
| Severity | how fast do I have to run, and why? |
| Where | where do I look? |
| Steps | how do I see it with my own eyes? |
| What is lost | why should I care? |
| Repair | what do I change? |
| How to check the repair | how do I know that it is gone, and that I have not broken anything? |

The last one is the part that people forget. You know it well: it is the button that you press after each repair in this course.

## Say what happens

Most bad reports are not wrong. They are **empty**: they use big words, and nobody knows what to do with them. Compare:

| Before | After | What has changed |
|---|---|---|
| *Security misconfiguration in the error handling* | *The page of the visits shows the inside of the program when it fails* | it says what somebody can see |
| *An attacker could potentially compromise all the data* | *With `test1` we read an invoice of `test2`. The numbers go one after the other, so the rest can be read too* | what you did, and then what could be done |
| *It is recommended to improve the validation* | *If the day is not a number from 1 to 31, answer 400* | Bruno can write it on Monday |
| *Bruno forgot to check the values* | *The page does not check the values* | it is about the page, and not about a person |

A trick for the title: imagine that somebody shouts it in a corridor. If the people who hear it turn round, it is a good title.

[[title]]

## Where does the number come from?

You know **CVSS** from **From CVE to Decision**: a mark from 0 to 10. There, somebody had already calculated it. Now you are that person.

It is a list of small questions, and each answer is a letter. These are the invoices:

```
 CVSS:4.0 /AV:N/AC:L/AT:N/PR:L/UI:N /VC:H/VI:N/VA:N /SC:N/SI:N/SA:N
          └─── how easy is it? ───┘ └─ lost here ─┘ └ lost behind ─┘     ──►  7.1 High
```

| | The question | The worst answer | The others |
|---|---|---|---|
| **AV** | From where can it be done? | `N`: through the network, from anywhere | `A` only from the same network · `L` already inside the machine · `P` touching it |
| **AC** | Is there a defence to get past first? | `L`: no | `H` yes |
| **AT** | Does it need something that the attacker does not control, such as two things in the same instant? | `N`: nothing | `P` yes |
| **PR** | Which account does it need? | `N`: none | `L` a normal one · `H` one of an administrator |
| **UI** | Does another person have to do something? | `N`: nobody | `P` only use the page as always · `A` accept or open something |
| **VC VI VA** | In this program: can they read? change? stop it? | `H`: all, or what matters most | `L` a part · `N` nothing |
| **SC SI SA** | The same, in **other** systems that are behind | `H` | `L` · `N` |

Be careful with the `N`. In the first five questions it means that **nothing is needed**, and that is bad. In the last six it means that **nothing is lost**, and that is good.

So the invoices are: from anywhere, no defence, nothing special, with a normal account, without anybody's help. And somebody reads what matters most.

You do not calculate the mark by hand. FIRST has a calculator on its website, `first.org/cvss/calculator/4.0`: you press the answers and it gives you the number. With only these letters, the mark is called **CVSS-B**, where the B means *base*.

You will still receive many vectors of version **3.1**. Most letters are the same, with four differences:

| In 3.1 | What it means |
|---|---|
| `C`, `I`, `A` | what is lost: read, change, stop |
| `S:U` or `S:C` (**Scope**) | `C`, *changed*: the harm leaves the program with the flaw and reaches something that another one protects, such as the machine below. In 4.0, `SC`, `SI` and `SA` say this |
| `UI:R` | a person has to help |
| no `AT` | what depends on luck goes in `AC:H` |

Two flaws with the same number can lose different things. Read the letters: for a page of opening hours, `A:H` is worse than `C:H`.

The base is the same for everybody. Two more groups change it:

- **Environmental**: **your** house. For example, your firewall lets only a few machines reach it.
- **Temporal** in 3.1, **Threat** in 4.0: what happens in the world, such as a public exploit.

[[vector]]

## The number is not the reason

These are the marks that the calculator gives:

| Flaw | CVSS-B | | What the number does not know |
|---|---|---|---|
| the console of the team opens with the password of the manual | 9.3 | Critical | that it is repaired in five minutes |
| any customer reads the invoices of the others | 7.1 | High | that Vera asked about exactly this |
| the page that shows the inside of the program | 6.9 | Medium | that nobody gets anything with it alone |
| a voucher works twice | 2.3 | Low | that each time the shop pays 20 euros |

Look at the last two. For the number, an ugly page of errors is much worse than losing money every night. And with the voucher, if you answer that the money of the accounts is *what matters most* (`VI:H`), the 2.3 becomes a 6.0.

The number is not wrong. It only talks about the flaw, and you know the shop. So write three things:

```
 **Severity:** Medium. CVSS-B gives 2.3, because … We say Medium because …
               └─┬──┘  └───────────┬────────────┘ └────────┬────────────┘
             your word        the number              your reason
```

If your word is not the word of the number, say why. If somebody does not agree, there is a sentence to talk about, and not only a number to believe.

## Steps for somebody who was not there

The best test for your steps is simple: a person who does not know anything follows them, and sees the same as you.

| Bad | Why | Good |
|---|---|---|
| *Change the id and you see it* | which id? as whom? see what? | *Log in as `test1`. Ask for the invoice 7012, which belongs to `test2`. It opens* |
| *Send it twice* | one after the other? | *Send it in two requests at the same time* |
| *As the picture shows* | the picture will get lost | the text says it, and the picture proves it |

Finish with what **should** have happened. Without it, Bruno cannot know if what he sees is the flaw or the normal thing.

**And there is something that must not travel.** A report is sent by email, printed and left in a meeting room. So it never has:

- **whole passwords**, not even old ones. Say where it was: *the password of the manual*. In a command that you copy, write `password=…`;
- **data of real people**. In your notes there is a customer who knows nothing about you. To prove the flaw, `test1` and `test2` are enough.

## Write the first one

The report is a text file with a few marks. They are called **Markdown**, and they are the same ones that GitHub uses:

| You write | It becomes |
|---|---|
| `## Findings` | a title. With more `#`, a smaller one |
| `**Where:**` | letters in bold |
| `1.` at the beginning of a line | a list with numbers |
| `` `/invoice` `` | the letters of a program |

In `report.md` there are three empty forms. First decide in which order the findings go: the most serious one is the first, because some people only read one. Then look for the place of **the invoices**, and write that one. You can write in English or in Spanish, but leave the names of the parts as they are.

```run
nano report.md
```

You know how to save and leave: Control+O, Enter and Control+X. Two more will help you today:

| Keys | What they do |
|---|---|
| Control+K | cuts the whole line. Several times, and it cuts several lines |
| Control+U | pastes all that you have cut, where the cursor is |

They are the way to change the place of a finding.

The notes and the report do not fit in one screen. Open this same page again in another window of your browser, and put the two side by side: in one you read the notes, and in the other you write.

[[one]]

## The other two

Now that you know the form, write the other two findings. Some advice before each one:

- **The console.** Bruno already knows it, because you called him that same night. That is right: something this serious does not wait for the report. It is in the report anyway, with its two repairs: what to do **today**, and what to do so that it does not happen in the next shop.
- **The voucher.** It is the hardest one to explain, because it does not work always. Say it. If you hide it, Bruno will try once, he will not see it, and he will close your finding.

## Half a page for Vera

The summary goes first in the file, and it is written last. When you write it, you already know what is important.

```
 1  the worst thing, in one sentence        what can happen, and to whom
 2  the rest, shorter                       in the same order as the findings
 3  what to do, and when                    today, this month, later
 4  what is well done, if it is true        they will trust you more
```

Vera does not need to know how a flaw works. She needs to know what happens to her customers and to her money. Compare:

> **Before:** *During the assessment, a critical default credentials issue and an IDOR (CVSS 7.1) were identified in the application.*
>
> **After:** *Anybody can enter the page of your team, with a password that is in the public manual. From there they can see your customers and change the prices.*

The second one has no technical word, and it is **more** exact. Three rules help:

1. No names of pages, codes, letters or tools. If you need to explain a word, you do not need the word.
2. At most 150 words.
3. Nobody is guilty. *The shop does not check* is enough.

## What you did not find

The last section is short, and it is the most honest one. It says:

- **What looks like a flaw and is not**, with the reason. The scanner will repeat it next week, and somebody will be afraid again.
- **What you did not have time to try.** If you say nothing, Vera will think that it is safe.
- **What was not in the page**, so nobody has looked at it.

Then read everything again as somebody who wants to laugh at you, and look for what must not travel. You know how:

```
grep -i password report.md
grep @ report.md
```

The word *password* can be there. A password cannot. When you are happy with it, press the button. It does not give a mark to your English: it looks for the parts, the order, and the facts that can be checked in your notes.

[[whole]]

## Compare the writing

A program can count the words of a summary, but it does not know if Vera understands it. For that you need a person, and today it is you.

[[summary]]

## The meeting

Two days later you are in front of Vera and Bruno. Everybody has read their part. Bruno has already repaired the console, and he is a little angry, because it was his program.

There is a question that directors always ask at the end. There is no perfect answer, but there are very bad ones, and *yes* is the worst.

[[safe]]

## When you receive one

Next year another company tests the shop, and this time you work at Lantern. The report arrives on a Monday. It has five findings, and Bruno has two free days. A **review** of a report is not to read it. It is to decide.

First, look at the report itself. What was in the page, and what did nobody look at? Which findings are proven, and which ones only come from a scanner? Can you repeat the steps?

Then, for each finding, four questions:

| Ask | It goes up if… |
|---|---|
| Is it real **here**? | you have repeated it |
| Who can do it? | anybody, from home, without an account |
| What is lost? | it is what the shop lives on, or data of people |
| Whose is it? | it is ours. If not, we tell the owner |

You have done it already with one flaw, in **From CVE to Decision**. The number of the report only says where to begin looking. This is what you have found out this morning:

| | The report says | You have checked |
|---|---|---|
| **A** | *Critical*: a library of the shop is old | only its version was read. Debian has already put the repair in ours |
| **B** | *Medium*: a voucher can be used twice | true, with an account. 20 euros each time, and it is one line of code |
| **C** | *High*: the program of the mail is old | the mail belongs to MailBoat |
| **D** | *High*: a page gives the addresses of the customers | true, from home and without an account |
| **E** | *Low*: an error shows the names of the classes | true, and nothing can be done with it alone |

[[triage]]

At the end, each line has a **person**, a **date** and a **second look**. If somebody decides not to repair one, that is written too, with a signature: it is a risk that the company accepts, and not something that was forgotten.

## The same thing, every month

One report is a photo. The directors also want the film: *are we better than in spring?* Four things go on that page:

| On the page | What it says |
|---|---|
| **scorecard** | one line for each team or system, with a mark and an arrow: better, the same, worse |
| **top risks** | the five or ten that matter most, and not the ones with the highest number |
| **mean time to remediate** | from the day when a flaw is found to the day when it is repaired. It is one more **MTTR**, so write the whole name |
| **outside the date** | how many are later than was promised |

Be careful with the average. If you repair a hundred easy ones in one day, it looks wonderful, and the difficult one is still there since March. So the oldest one that is open goes next to it. And only count again what a second scan has seen repaired.

## What you can do now

You can turn a messy folder of notes into a report that two very different people can use. You can defend a severity with a sentence, and you know what must stay out. And when you receive one, you can decide what is done first.

Keep this report. Without the names, it is one of the best pages that you can show when you look for a job: many people can attack, and few can explain it.

Write your five lines in the notebook. Next comes **Risk, Rules and Paper**: the invoices that you saw belong to real people, and there are laws about that. Some of them count in hours.
