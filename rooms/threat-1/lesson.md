## The cheapest flaw

This room has no machine. You need paper, a pencil and an hour and a half.

Think of two rooms that you have done. In **Not Your Invoice**, the shop never asked *is this invoice yours?* In **Hash Day**, somebody chose a fast hash years ago. Nobody typed anything wrong. In both cases, a question was missing **before** the program was written.

| Where you find the flaw | What the repair costs |
|---|---|
| on paper | an eraser |
| while you write the program | an afternoon |
| when people already use it | a bad night, and a letter to every customer |
| in forty locks, on forty mountains | a van, and weeks of driving |

A **threat** is something bad that somebody could do, or that could happen. To look for threats before you build is called **threat modelling**.

Here is the case for the whole room:

> Lantern has forty weather stations, all of them far from everything. Each one has a key, and the technicians carry a box with forty keys. The company wants an app: the technician stands in front of the door, presses *Open* on the phone, and the lock opens.

Nobody has written a line yet. It is the best moment.

## Four questions

Adam Shostack, who has written one of the best-known books about this, puts all the work into four questions:

| | The question | What you have at the end |
|---|---|---|
| 1 | What are we building? | a drawing |
| 2 | What can go wrong? | a list of threats |
| 3 | What are we going to do about it? | a decision for each threat |
| 4 | Did we do it well? | a check, and a date to look again |

Almost everybody starts with number 3: *let's use the fingerprint!* It may be a good idea, but nobody can say it yet, because nobody has said what it is against.

## One: the drawing

Boxes are the things that do something or keep something. Arrows are the data that travels, and each one says **what** it carries:

```
 technician                                                   station, on a mountain
┌─────────┐   1  "open station 7"   ┌──────────┐   3  "open"     ┌──────────┐
│  phone  │ ──────────────────────► │          │ ──────────────► │   lock   │
│  (app)  │ ◄────────────────────── │          │ ◄────────────── │          │
└─────────┘   2  "done" or "no"     │  server  │   4  "closed"   └──────────┘
                                    │  (Java)  │
 office                             │          │                 ┌──────────┐
┌─────────┐   5  "Nora may open 7"  │          │   6  the list   │ database │
│ browser │ ──────────────────────► │          │ ◄─────────────► │          │
└─────────┘                         └──────────┘                 └──────────┘
```

- The server and the database are in the same locked room of the company. Only the server talks to the database.
- The database keeps who may open each door.
- The lock is in a metal box beside the door. It tells the server if the door is open or closed.

It must fit on one page, and take ten minutes. If it does not fit, you are drawing the program, and not the idea.

## The borders of trust

Remember the drawing of **Between Browser and Server**, with a line in the middle: on one side your computer, on the other side the server. That line has a name. It is a **trust boundary**, a border of trust.

There is a border where data goes from **somebody I do not control** to **somebody who believes it**. To find them, take the arrows one by one and ask two things:

| Arrow | Who could write this data? | Who believes it? | Border? |
|---|---|---|---|
| 1. phone → server | anybody, with the app or with `curl` | our server | **yes** |
| 5. browser → server | anybody who opens that page | our server | **yes** |

Look at the first column of answers. It does not say *who should write it*. It says *who could*.

A border is not a flaw. It is a place where somebody has to check, and the flaws are at the borders where nobody does.

[[border]]

## Two: what can go wrong?

An empty page is hard. So people use a list of six words, called **STRIDE** because of its initials. It was invented at Microsoft in 1999. As questions, they are simple:

| | Word | The question | You have already seen it |
|---|---|---|---|
| **S** | Spoofing | Can somebody pretend to be another person, or another program? | `curl` said that it was the app of the cinema, in **Between Browser and Server** |
| **T** | Tampering | Can somebody change data that they should not change? | the price of the ticket, in the same room |
| **R** | Repudiation | Can somebody do it, and then say *it was not me*? | the opposite, in **What Happened Last Night**: the log proved it all |
| **I** | Information disclosure | Can somebody read what is not for them? | the invoice of Omar, in **Not Your Invoice** |
| **D** | Denial of service | Can somebody stop it, so that nobody can use it? | the hospital, in **Rules of Engagement** |
| **E** | Elevation of privilege | Can somebody do more than they are allowed to do? | a guest wrote `role=staff` and got the coffee, in **How the Web Talks** |

Take each border, and ask the six questions. Some will have no good answer, and that is normal: the list is there so that you do not forget to ask.

[[letters]]

## A defence covers a letter, not everything

*We use HTTPS, so it is safe.* You know from **Hashes, Keys and Certificates** what HTTPS does: nobody on the way can read the conversation or change it, and the certificate says that the server is the real one. That is a lot, but it is not everything.

So for each defence, ask: **against which threat?** And then: **which ones are still there?**

Take the table of passwords. HTTPS protects a password on the road. If somebody steals the **table**, HTTPS does nothing. There, each password is kept as a hash, with two things more:

| | Against what |
|---|---|
| a **salt**: some random text, different for each person, mixed with the password before the hash | without it, two people with the same password have the same hash, and one list made before opens them all |
| a **slow** hash, such as Argon2id, bcrypt or PBKDF2 | MD5 and SHA-256 are fast, so a thief can try millions of passwords each second |

Base64 does not count: it is another way of writing, and anybody can read it back.

[[cover]]

## Write them down

A threat is useful when somebody else can understand it a month later. This form works well:

```
 Somebody …            who, and where they are
 can …                 what they do
 so that …             what is lost
```

For arrow 5, for example: *Somebody who finds the page of the office can try passwords all night, so that in the end they decide who opens the doors* (S).

Write no solutions yet. When you write a solution, you stop looking for problems.

[[three]]

## Three: what are we going to do?

There are always more threats than days. First, put them in a row. Give each one two numbers from 1 to 3, and multiply them:

```
                        damage
 likelihood      1 small    2 serious    3 very bad
 ──────────      ───────    ─────────    ──────────
 3 easy             3           6            9        ◄── start here
 2 maybe            2           4            6
 1 rare             1           2            3
```

These numbers are not science. They are for talking: if you say 2 and a colleague says 9, one of you has seen something that the other has not. That conversation is the useful part.

Then there are only four answers:

| Answer | What it means | With the doors |
|---|---|---|
| **Avoid** | do not build the dangerous part | nobody needs to open two doors at the same time, so the app cannot do it |
| **Reduce** | put a defence, so that it is harder or hurts less | the app asks for a PIN before it opens |
| **Transfer** | somebody else carries a part of it | an insurance pays for what is stolen |
| **Accept** | live with it, and write down who has decided it | a strong person with a saw can cut the lock. With the key of today, too |

To accept is a decision. To forget is not.

[[answer]]

[[budget]]

## Stories of people who do not wish you well

Teams often describe a program with **user stories**: *As a technician, I want to open the door with my phone, so that I do not carry forty keys.*

A **misuse story** has the same form, and the person who tells it is the wrong one:

| As… | I want to… | so that… |
|---|---|---|
| somebody who has been fired | go on opening doors | I can take the instruments |
| a technician in a hurry | lend my account to a friend | he can do my work |
| a visitor with a code for one entry | send it from two phones at the same moment | two of us get in |

You know the last one from **Twice at the Same Time**. And look at the second one: that person is not an enemy. Many threats come from people who only want to finish early.

## From a story to a test

A story alone protects nothing. Turn it into a **requirement**, a sentence that says what the program must do. A good one can be tried, and the answer is *yes* or *no*:

```
 STORY         as somebody who has been fired, I want to go on opening doors
                  │
                  ▼
 REQUIREMENT   when the office removes a person, their next request gets a "no",
               even if the app was already open
                  │
                  ▼
 TEST          log in as Nora · remove Nora · ask for a door as Nora · expect "no"
```

You have used tests like that one in this whole course: they are the button that you press after each repair.

[[testable]]

[[misuse]]

## Four: one page that somebody will read

Nobody reads forty pages. This is all that the team keeps, in the same place as the code:

```
 DOORS BY PHONE · threat model, version 1 · 14 January 2027
 Ada (server), Bruno (app), Carla (office)

 WHAT WE BUILD   the drawing of today. Borders: the phone, the office, the lock.

 THREAT                          ANSWER   REQUIREMENT                             WHO
 1  fired, and still opens       reduce   removed → next request gets a "no"      Ada
 2  lost phone, with the app     reduce   a PIN before each door                  Bruno
 3  "it was not me"              reduce   each try leaves who, when and door      Ada
 4  a list of empty stations     avoid    the app does not show it                Bruno
 5  somebody cuts the lock       accept   the same as with the key of today       Carla

 NOT LOOKED AT YET   the company that makes the lock
 LOOK AGAIN          when the drawing changes, and on 14 July at the latest
```

Look at the line *not looked at yet*. It is the most honest one on the page, and the one that people forget.

## Did we do it well?

Four quick checks for the page:

1. Does each border of the drawing have at least one threat?
2. Does each threat have an answer, and a name beside it?
3. Does each *reduce* have a test that somebody has really written?
4. Can a person who was not in the meeting understand it?

And now the truth: **a threat model is never complete.** It does not say that there are no more flaws. It says what you have looked at, and what you have decided. Somebody will think of something that you did not see, and then you add a line.

It also gets old. The page talks about the drawing of that day. When the drawing changes, you ask the four questions again, but only about what is new.

[[change]]

## What you can do now

You can take an idea that is not built yet, draw it, find where the trust is, and leave a page with decisions that somebody can check.

Try it with a program of your own: a practice from university is perfect. One drawing, three threats and one page. It is one of the best things that a programmer can put in a portfolio, because very few do it.

Write your five lines in the notebook. Two rooms go on from here. **Scope and Method** is about testing a program that already exists, and that belongs to somebody else: it also needs **From CVE to Decision**. And **Security in the Pipeline** makes a computer try your requirements on every change of the code.
