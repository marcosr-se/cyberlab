## A small favour

It is Thursday. Nina, who sells, writes to Leo:

> *Could you send me the table of customers? I only want to see which lamps sell best in each province. No hurry, but today.*

Leo is a nice person. He takes out the whole table, 11,000 people with everything, and puts it in an email. It takes him two minutes.

Now there are four copies: the one in the shop, the one in Leo's *Sent* folder, the one in Nina's mailbox, and the one that Nina saves on her desktop to open it with a spreadsheet. In March nobody remembers three of them. And nobody has done anything bad.

Data does not get lost only because somebody steals it. It also gets lost because **it is copied without anybody thinking what it is**. This room is about thinking it: what it is worth, whose it is, how it is given without giving everything, how long it is kept, and where it is.

## Four boxes

You cannot protect everything in the same way. It would cost too much, and people would look for a way round. So a company puts its data into a few boxes, and each box has its rules. That is **classification**:

| Box | If a stranger reads it… | For example | Its rules |
|---|---|---|---|
| **Public** | nothing happens. It was for them | the catalogue, the opening hours | none to read it. But who may **change** it? |
| **Internal** | it is a bit of a nuisance | the list of telephones, the rota | only people of the company |
| **Confidential** | customers, workers or the business are harmed | customers, salaries, prices of the suppliers | only whoever needs it, encrypted, and it is written down who looks |
| **Secret** | the company may not get up again | the key that signs the payments, the design of the new lamp | names, not groups. It never leaves its place |

Three ideas, and you have most of it:

- **Four boxes are enough.** With nine, nobody knows where anything goes, and everything ends in the one in the middle.
- **The box is the one of the worst thing inside.** A sheet with the opening hours and one salary is confidential.
- **The box is written on the thing**: in the name, at the foot of the page, in a label of the program. If you have to ask, it does not work.

And look at the first line again. A price in the catalogue is public, and if somebody changes it from 90 to 9 you have a problem. Reading is only one of the three letters that you know from **Rules of Engagement**.

[[boxes]]

## Whose is it?

*It is the data of the computer people.* No. The computer people look after the machine. Three jobs are mixed here, and every exam asks for them:

| | Does | At Lantern |
|---|---|---|
| **Owner** | decides: which box, who may see it, until when. Answers for it | the head of sales, for the customers |
| **Custodian** | does it: copies, permissions, encryption | Ada |
| **User** | uses it, by the rules | Nina, Leo |

The law has two more names, and they are not the same thing. The company that decides **what the data is used for** is the *controller* (in Spain, *responsable*). The one that works with it because the first one asks is the *processor* (*encargado*). If Lantern pays a company to send its emails, Lantern is the first one, and it cannot say *it was them*.

So the first question of Thursday was not *how do I take out this table?*. It was *who can say yes?* And that is not Leo.

[[owner]]

## Give the answer, not the table

Nina did not want the customers. She wanted a **number for each province**. Almost always, whoever asks for a table wants an answer.

These are the ways of giving less. From the one that hides the most to the one that hides the least:

| | What you do | It is good for |
|---|---|---|
| **Aggregate** | *Lugo: 214 lamps*. Only sums | statistics, decisions |
| **Invent** (synthetic data) | people who do not exist, with the same shape | testing programs, courses |
| **Tokenise** | `Elena` becomes `c_81f3`. The table that joins them is in another place, locked | following the same customer without knowing who it is |
| **Mask** | `ES** **** **** **** 4417` | that a person recognises something without seeing all of it |

Two of them are mixed up a lot. The **token** is another value: nothing in `c_81f3` brings you to Elena, unless you have the table. The **mask** is the real value with a part covered: below, the whole one is still there.

Bank cards have their own rules, called **PCI DSS**, and they are a good example of both. On a screen, at most the first digits, which say the bank, and the last four. And the three digits on the back **are never kept** after the payment, not even encrypted. If a shop keeps them *so that next time is easier*, somebody has a big problem.

[[less]]

Now repair what Leo sent:

[[columns]]

## Is she still there?

*We have taken out the names, so it is anonymous.* It is the most repeated sentence of this job, and it is almost always false. There are two very different things:

- **Pseudonymous**: the name has changed, but **somebody can go back**. For whoever can do it, it is still personal data, and the whole law is still there. A token is this.
- **Anonymous**: nobody can go back, not even you, not even joining it with other things. Then the law of personal data does not touch it. It is very hard.

Two ways of being wrong. The first one: a fast hash of the telephone number, *because a hash has no way back*. You know from **Hash Day** what one does then: try them all.

[[phone]]

The second one: a group that is too small. No names here, and look:

| | Province | Age | Customers | Spent on average |
|---|---|---|---|---|
| **A** | Lugo | 30-39 | 48 | 61 € |
| **B** | Lugo | 40-49 | 52 | 74 € |
| **C** | Soria | 30-39 | 17 | 58 € |
| **D** | Soria | 80-89 | 1 | 1,940 € |

In statistics, a group with fewer than a certain number of people, for example ten, is not published: it is joined with the one beside it.

[[small]]

## It has to die one day

You know from **Risk, Rules and Paper** that data is kept only for the time that is necessary. How long is that? It is not decided by whoever has the disk. It is a table, and it is called the **retention schedule**:

| Data | How long | Because |
|---|---|---|
| invoices and accounts | 6 years, from the last entry in the books | the *Código de Comercio*, article 30 |
| video of the cameras at the door | 1 month at most, unless it shows an attack on people or things | the *Ley Orgánica 3/2018*, article 22 |
| the CV of somebody who was not chosen | 1 year | Lantern decided it, and says so to the person |
| carts that nobody paid for | 30 days | Lantern decided it |

There are two kinds of lines: the ones of a law, and the ones that the company decides and is able to explain. *Just in case* is not a line.

Two things are always forgotten:

1. **The copies.** You delete Elena today, and she is in the copy of last night. It is normal: write how long a copy lives, and if you have to bring one back, delete her again.
2. **Stopping.** If there is a trial or an investigation, nothing about it is deleted, although it is its day. It is called a **legal hold**.

Today is 25 January 2027:

[[keep]]

## Where is it, exactly?

*In the cloud* is not a place. A disk is always in a country, and that country has laws, and judges. That is **data sovereignty**.

Inside the European Economic Area (the 27, with Iceland, Norway and Liechtenstein) personal data moves without any more papers. To go outside, there has to be a reason that the law accepts. The two that you will see:

```
  The country is on the list          ──►  go ahead, as if it were here
  of the European Commission               Japan, Switzerland, the United Kingdom, Brazil…
  (an "adequacy decision")                 United States: ONLY the companies that are
                                           on the list of the Data Privacy Framework

  It is not on the list               ──►  a contract with the clauses of the Commission,
                                           and looking at whether they can keep it there
```

And the detail that is worth an exam: **looking is also moving**. If the disk is in Frankfurt, and somebody opens the table from an office in a country that is not on the list, the data has gone out.

[[place]]

## And while it is moving

The last idea is a table that you already have in your head, in pieces:

| Data | Where | What protects it |
|---|---|---|
| **at rest** | a disk, a copy, a phone | encryption of the disk or of the file, permissions |
| **in transit** | a network | TLS |
| **in use** | the memory, a screen, a spreadsheet | who may open it, masks, and closing it afterwards |

The third one is the hard one, because to use it you have to open it. And it is where Nina's desktop was.

[[nina]]

## Where it was checked

Read on 25 December 2026. For something serious, go to the text.

| What | Where |
|---|---|
| pseudonymous and anonymous, controller and processor | GDPR, 2016/679: article 4 and recital 26 |
| countries | GDPR, articles 44 to 46, and the page *Adequacy decisions* of the European Commission |
| 6 years, 1 month | BOE: *Código de Comercio*, article 30, and *Ley Orgánica 3/2018*, article 22.3 |
| cards | PCI Security Standards Council: PCI DSS 4.0.1, and its questions about masks and about the three digits |

## What you can do now

You can put data in its box, say who decides about it, give an answer instead of a table, notice when *anonymous* is not true, say until when it is kept, and ask where it is.

Next time that somebody asks you for *the table, today*, you will need two minutes too: one to ask what for, and one to send three columns.

Write your five lines in the notebook. In **Show Me the Evidence** somebody comes to look at whether all of this is true.
