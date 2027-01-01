## The boy who found everything

Kettle, the company that tested Lantern, has a new boy, Iker. In his first job he found nineteen flaws in four days, and the customer did not call them again. Why? He did not ask what they were afraid of. He changed the plan alone, on Wednesday. The report arrived by email, without a password, with the passwords of the customer inside.

In **Scope and Method** and in **Nobody Reads Your Exploit** you learned the page of permission, and how to write a finding. This room is the rest of what a tester does without a terminal. In the PenTest+ it is a small part of the marks (the first domain is worth 13 %), and in real life it is why customers come back.

## Which test do you want?

*Do us a pentest* can mean eight things. Each kind looks at one thing, and needs something different from the customer:

| Kind | It looks at | Before starting you need |
|---|---|---|
| **network** | machines and services, from outside or from inside | the addresses, and a place to plug in |
| **web application** | one website | accounts of each kind: customer, employee, administrator |
| **API** | a program that speaks with programs | its document, and a key for tests |
| **mobile** | the app, and the server behind it | the package of the app |
| **cloud** | the settings and the permissions of an account | an account that can read, and the rules of the provider |
| **wireless** | the Wi-Fi, from the street and from inside | which names are yours. The neighbours are **not** in the scope |
| **physical** | doors and people | the letter of authorization, and two telephones |
| **social engineering** | people | the yes of the company, and what is never used: health, family, fear for their job |

And something that the customer often cannot give you. If the shop lives in the house of a provider, its **terms of service** (ToS) say what may be tested there without asking, and what never: normally, not to push until something falls.

And before you talk about any of this, both sign the **NDA** (*non-disclosure agreement*): what you see here, you do not tell. Then comes the **MSA**, the general rules for all the jobs, and for each job a **SOW**: what, when and how much.

[[kind]]

## Guides that do different things

You know PTES, the guide of OWASP for websites and the one of NIST. These other names are in the same lists, and they are not all the same kind of thing:

| Name | What it is |
|---|---|
| **OSSTMM** | a **method** to measure the security of an operation: people, places, radio, networks. It wants facts and numbers, and no opinions |
| **CREST** | **not a method**: an organisation that examines testers and companies. *Are these people serious?* |
| **OWASP MASVS** | what a **mobile** app has to fulfil |
| **MITRE ATT&CK** | what real attackers do, with a number for each technique. A common language, and not a plan |
| **Purdue model** | the floors of a factory: where the walls go |

For thinking about threats, you know **STRIDE** from **Thinking Before Coding**: six ways in which something can go wrong. It says **what**, and not how serious.

| Letter | Name | What happens |
|---|---|---|
| **S** | spoofing | somebody pretends to be another person or machine |
| **T** | tampering | somebody changes data |
| **R** | repudiation | somebody says *it was not me*, and there is no record to prove it |
| **I** | information disclosure | somebody reads what is not for them |
| **D** | denial of service | nobody can use it |
| **E** | elevation of privilege | somebody can do more than their account allows |

One attack can touch several. Ask what the attacker **has** at the end.

Three more:

- **DREAD** gives a number to each threat. Five questions, from 0 to 10: **d**amage, **r**eproducibility (does it work every time?), **e**xploitability (is it easy?), **a**ffected users, **d**iscoverability (is it easy to find?). You add and divide by five. Two people give two different numbers, so many teams have left it.
- A **business impact analysis** (BIA) asks another question, and you read it if the customer has one: *if this stops, what happens to us, and after how many hours?* It says which processes are critical, how fast they must come back (RTO) and how much data can be lost (RPO). With it, a medium flaw in the machine of the invoices goes before a high one in the blog.
- **OCTAVE** does not begin with the program. It begins with the **company**: its own people say what matters most, what threatens it, and which risk they take first.

Iker looks at a flaw of the vouchers: damage 6, reproducibility 10, exploitability 8, affected users 5, discoverability 6.

[[dread]]

[[guides]]

## The plan that changes on Wednesday

A **test case** is one line that is written **before**: what you will try, how, and what result would be good. *Order 1042 is of Mia. With the account of Tom, ask for it. It has to answer 403.* With a list of them, two people do not try the same thing, and at the end you can also say what **was fine**.

But on Tuesday you find something bigger, or the customer calls: *forget the blog, look at the new payments*. Or two bosses of the customer expect two different tests. Then everybody sits down and agrees on the aim. To change the order of what matters is **goal reprioritization**, and it is normal. It has three steps: you say it, **the one who signed** says yes in writing, and the date goes in the notes. If the new thing is outside the page, first the page changes.

People have to know who to call, and it is written before the first day:

| When | Who with |
|---|---|
| each evening, two lines | the technical contact |
| something is on fire: a critical flaw, or somebody was there before you | the emergency contact, **now**, and by telephone |
| the SOC sees something strange. *Is it you?* | the contact who knows both sides. To answer that question is **deconfliction** |
| you find something that the law obliges you to tell | stop, do not copy it, and speak with your lawyer and your contact. It is not your decision alone |

[[change]]

## Choosing the tool, and the door

You have a list of possible flaws, and little time. For each one, before you touch anything:

1. **Is it in the page?** And do the terms of the provider allow it?
2. **Does the version really match?** Is there a patch that came without changing the number?
3. **Who wrote this program?** You read it **whole**. One that nobody can read is not used in the house of a customer. A piece in `base64` is decoded and read, and never run to see what it does. More than one *exploit* on the internet attacks whoever runs it.
4. **What does it need?** Its **dependencies**: a version of Python, a library, something installed on the other side. What is missing on **your** side is installed on your machine, in a **virtual environment** of Python, apart from the rest. Try it first on a machine of yours.
5. **What can it break?** Memory flaws make services fall. If a softer proof exists, choose the soft one. If it restarts something or creates an account, tell the contact **before**, and write it in the list of things to clean.
6. **What will they see?** If the aim is to know whether the SOC notices, you want noise little by little. If not, you do not hide.

And if it does not fit? To **customise** an exploit is to change the address, the port or the payload, and to **take out** what is not needed or breaks something. Look twice at the address where the answer goes. If it is the one of the author, you give a stranger the access to your customer. You test it again in your laboratory after each change.

When do you leave the scanner and work **by hand**? When the question is about the business: a voucher used twice, the order of another customer, three small flaws that together make a big one. No program knows what your shop must not do.

When there are two hundred findings, nobody checks them by hand. A small script reads the list, asks each machine for its real version, and writes *yes*, *no* or *look at it*. It only **asks**, and a person looks at the third pile.

The fragile systems (an old till, a scale, a machine for medicine) get a **label** before the first day: *do not touch*, or *only at 6 in the morning, with Bruno on the phone*.

And when the scanner comes back with an empty list? Do not write *all is well*. Look: did the account log in, was there a firewall in the middle, did it end before its time, was it the right range?

[[pick]]

## Before it leaves the house

The nineteen findings of Iker had one **root cause** behind eleven of them: nobody checked, in any page, whose thing was being asked for. Eleven repairs are a week. One piece of code that all the pages use is an afternoon. (The other eight still need their own.) To look for it is **root cause analysis**, and it is the most expensive thing that you sell.

For all this you make two drawings. A **low-level diagram** has the real machines, ports, accounts and arrows: *from `web-1` to `db-1`, 5432, with the account `shop`*. It is for Leo. A **storyboard** is the attack in scenes, each one with its picture or its line of a record: *1 the email, 2 the folder, 3 the password, 4 the invoices*. It is for Vera, and for not forgetting a step.

Then somebody else of the house reads it, one who was not in the job. It is the **peer review**: do the steps work, does the number match the reason, is there a name of another customer (it happens), would Vera understand the first page?

A report has more pieces than the findings:

| Piece | What it says |
|---|---|
| **executive summary** | half a page, for whoever pays |
| **scope** and **methodology** | what was looked at and what was not, when, how, which guide, which tools and versions |
| **definitions** | what *critical* means here, and the words that a reader may not know |
| **attack narrative** | the story, in order: how three small things made a big one |
| **findings** | the seven parts that you know |
| **appendices** | long lists, commands, what was left on the machines |

The shape is agreed **before**. Some customers want a document, others a sheet for their list of tickets, and a bank may ask for its own model.

And the machine that writes so well? If an **AI** helps you: no data of the customer in a service that the customer has not accepted, a person checks **each** fact (it invents versions and links with great calm), and you say that you used it.

[[report]]

## Medicine of four kinds

Whoever only knows programs recommends only programs. The same problem has four kinds of repair, and the exam asks for the one that fits:

| Kind | Examples |
|---|---|
| **technical** | the update, `PreparedStatement`, a second step, encryption, a secret that changes alone, a wall in the network |
| **administrative** | who may do what, a policy of passwords, a **secure development life cycle** |
| **operational** | courses, **job rotation**, **mandatory vacations**, logins only at **certain hours** |
| **physical** | an **access control vestibule**, cameras, a lock that reads the finger |

And look for the repair of the **way of working**, and not only of the machine. A server without updates is repaired today with an update. The **process-level** repair is that somebody has the job of doing it each month, with a date and a list. A certificate that ended on a Sunday is changed in ten minutes. **Certificate management** is an inventory with its dates, renewal by a program, and a way to revoke one the day when its key gets lost.

**Job rotation** and **mandatory vacations** look strange in a list of security. They are there for one thing: fraud that needs the same person every day. When somebody else sits in the chair for two weeks, the invoices without an owner come out.

A finger as a key has its own problem: if it is too strict, the good people stay outside (*false rejection*), and if it is too soft, a stranger comes in (*false acceptance*). A camera does not stop anybody. It tells you afterwards.

The **secure development life cycle** puts one check in each step, because each day later is more expensive:

```
 requirements ──► design ──────► code ────────► test ──────────► production
 rules            threat model   SAST, SCA      DAST, IAST       pentest, scans,
                                 reviews                         watching
```

**SAST** reads your code and **SCA** the libraries. **DAST** knocks from outside. **IAST** is an agent **inside** the program while the tests run: it sees the request and also the line of code where it arrives.

[[medicine]]

## The envelope, and the last day

A good report is a map for a thief. So it travels **encrypted**, the key goes by **another road** (the telephone), only the people on the list receive it (if somebody else asks, the contact of the customer decides), and a date says when Kettle deletes its copy. That is **secure distribution**.

As soon as the tests end, and before anybody writes a line of the report:

- first the **evidence** is saved: the records, the pictures and the notes, each one with its hash. What you delete now does not come back;
- what was left on the machines goes away: files, accounts, tasks;
- your own things too: the servers that you rented, the domains with a name like theirs, the addresses. It is to **spin down** the infrastructure. Do not simply let a domain go, because anybody can buy it the next day: keep it, pointing at nothing;

And to close the job:

- the evidence is kept as long as the page says. On the agreed day it is destroyed: the encrypted disk loses its key, or the files are overwritten, and somebody signs it;
- the customer signs that the work is done: it is the **client acceptance**. Without it, the job never ends;
- and there is a date for the **retest**.

[[last]]

[[iker]]

## What you can do now

You can say which test somebody needs, choose a guide, change a plan without surprises, and decide not to use a program. You can find the one cause behind eleven flaws, and choose a medicine that is not always a patch.

Write your five lines in the notebook. With this, and with a place where you have permission, comes the big one: **Capstone Red: Somebody Else's Network**.
