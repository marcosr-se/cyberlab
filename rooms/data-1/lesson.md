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

Other companies use other names:

| Word | What it usually means |
|---|---|
| **Sensitive** | anything that harms somebody if it comes out. All above *internal* |
| **Private** | it is about a person |
| **Restricted** | only for named people. Often the top box, our *secret* |
| **Critical** | another question: *what if it is **missing**?* The stock of the warehouse is no big secret, and without it no van leaves |
| **Confidential, secret, top secret** | the scale of governments, from less to more harm to the country |

[[boxes]]

## What kind of thing is it?

The box says how much it hurts. The **data type** says which rules come with it. When a law or a contract gives the rules, it is **regulated** data.

| Type | At Lantern | Take care |
|---|---|---|
| **Financial** | accounts, invoices, salaries | fraud, and the years that the law says |
| **Health** | who is off sick, an allergy | a *special category* of the GDPR: forbidden, except for a few reasons. The boss needs *back on Friday*, not the illness. In the United States: **PHI** |
| **Children** | the drawing competition of Christmas | more protection, and often a parent has to say yes |
| **Legal** | contracts, the letters of Olga, the lawyer | what a lawyer and her client tell each other is protected (**privilege**). If you pass it on, you can lose that |
| **Intellectual property** | what the company has invented or created | four kinds, below |

| Intellectual property | Protects | How |
|---|---|---|
| **Patent** | an invention | **everybody can read it**, and in exchange nobody may copy it for about 20 years |
| **Trademark** | a name, a logo | you register it, and renew it |
| **Copyright** | a text, a photo, the code of Leo | it is born with the work. It does not protect the idea |
| **Trade secret** | a recipe, a list of prices | nobody knows it, until somebody tells it |

And look at the shape. A table with columns is **structured** data: easy to search, and one rule protects a whole column. Emails, photos, contracts and recordings are **unstructured**. A card number in a photo is very hard to find.

[[kinds]]

## Whose is it?

*It is the data of the computer people.* No. The computer people look after the machine. Several jobs are mixed here, and every exam asks for them:

| | Does | At Lantern |
|---|---|---|
| **Owner** | decides: which box, who may see it, until when. Answers for it | the head of sales, for the customers |
| **Steward** | looks after the **meaning**: is it correct, has it a label, is *Lugo* written in only one way? | one person in sales |
| **Custodian** | looks after the **machine**: copies, permissions, encryption | Ada |
| **Operator** | works on it each day, by a procedure: types the orders | whoever answers the telephone |
| **User** | uses it, by the rules | Nina, Leo |

The law has two more names, and they are not the same thing. The company that decides **what the data is used for** is the *controller* (in Spain, *responsable*). The one that works with it because the first one asks is the *processor* (*encargado*). If Lantern pays a company to send its emails, Lantern is the first one, and it cannot say *it was them*.

And if that company keeps the addresses in the data centre of a third one? That is a **subprocessor**. It needs our written permission **before**, and a contract with the same duties. If it fails, our processor answers to us.

So the first question of Thursday was not *how do I take out this table?*. It was *who can say yes?* And that is not Leo.

[[owner]]

[[chain]]

## Give the answer, not the table

Nina did not want the customers. She wanted a **number for each province**. Almost always, whoever asks for a table wants an answer.

These are the ways of giving less. From the one that hides the most to the one that hides the least:

| | What you do | It is good for |
|---|---|---|
| **Aggregate** | *Lugo: 214 lamps*. Only sums | statistics, decisions |
| **Filter** | only the rows and columns that the job needs. The rest does not leave | almost every request |
| **Invent** (synthetic data) | people who do not exist, with the same shape | testing programs, courses |
| **Tokenise** | `Elena` becomes `c_81f3`. The table that joins them is in another place, locked | following the same customer without knowing who it is |
| **Mask** | `ES** **** **** **** 4417` | that a person recognises something without seeing all of it |
| **Transpose** | `4417` becomes `7144`: the same characters in another order | stopping an eye that passes, and nobody else |

The last three have a family name, **obfuscation**: to make data hard to understand on purpose. It is not encryption, which needs a key to come back.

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

## From birth to the bin

The **data life cycle** has five steps. Here is the list of salaries of January:

```
 CREATION ───► MANAGEMENT ───► DISTRIBUTION ───► RETENTION ───► DISPOSAL
 accounts      kept, used,     the bank gets     years, by      made impossible
 makes it,     and who may     names, accounts   the table      to read, and
 and labels    see it is       and amounts.      of the next    written down
 it at once    looked at       Nothing else      step
               again
```

In *management* there is a decision that people forget, **data placement**: which box may live where. The rule of Lantern:

| Box | May live in | Its **disposal** |
|---|---|---|
| internal | the shared folder, any laptop of the company | delete it. Paper, to the shredder |
| confidential | the folder of its team, never a desktop or a private phone | the disk is wiped before it leaves the house. If it was always encrypted, destroying its key is enough |
| secret | one machine, with names | the disk is destroyed. If another company does it, it gives a **certificate of destruction** |

[[life]]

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

**Geofencing** is another thing: a rule that **you** put, by where the **device** is. The program of the stock opens inside the warehouse, and not two streets away. Sovereignty is a law, and it is there even if you do nothing.

[[place]]

## When the person writes to you

The person whom the data is about is the **data subject**, and she can ask for things. The company checks that it is her, and has **one month** to answer (two more, if it is difficult and it says so).

| They say | Its name | You |
|---|---|---|
| *what do you have about me?* | **access** | give a copy |
| *my street is wrong* | **rectification**, or data correction | correct it, also at the processor |
| *delete me* | **erasure**, the *right to be forgotten* | delete, except what a law makes you keep |
| *do not use it until we know who is right* | **restriction of processing** | **keep it, and do not use it** |
| *stop using it for this* | **objection**, to prevent processing | advertising: stop, always. Other uses: stop, unless you show a stronger reason |
| *a machine has said no to me* | **automated decision** | if it is serious, such as a loan, she can ask for a person |

And how do they say yes?

- **Opt-in**: nothing happens **until** she says yes. The consent of the GDPR is this one: a box that is already ticked is not a yes.
- **Opt-out**: it happens **until** she says no. It is common in the laws of the United States.

For a website or an app, a parent says yes for a **child**. Until which age? The GDPR says 16, and a country may go down to 13. Spain says **14**, and there is a proposal to raise it to 16. In the United States, **COPPA** says 13.

And sometimes a **legal order** comes. A **court order** is signed by a judge. A **subpoena** is the American paper that makes you hand over documents, or come and speak, and often a lawyer of the case signs it. For both:

1. It goes to **Olga**, today. She checks that it is real: *urgent, from the police* is also a classic lie.
2. Nothing about it is deleted: legal hold.
3. You hand over what it asks for, and not the whole table. You write down what, when and to whom.

If the court is outside the European Union, that paper alone is usually not enough to send personal data.

[[letters]]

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

Read on 25 and 26 December 2026. For something serious, go to the text.

| What | Where |
|---|---|
| pseudonymous and anonymous, controller and processor | GDPR, 2016/679: article 4 and recital 26 |
| what a person can ask, one month, children, subprocessors | GDPR, articles 8, 12, 16 to 22 and 28. The 14 years: *Ley Orgánica 3/2018*, article 7 |
| courts from outside | GDPR, article 48 |
| countries | GDPR, articles 44 to 46, and the page *Adequacy decisions* of the European Commission |
| 6 years, 1 month | BOE: *Código de Comercio*, article 30, and *Ley Orgánica 3/2018*, article 22.3 |
| cards | PCI Security Standards Council: PCI DSS 4.0.1, and its questions about masks and about the three digits |

## What you can do now

You can put data in its box, say what kind it is and who decides about it, follow it from birth to the bin, give an answer instead of a table, notice when *anonymous* is not true, say until when it is kept, ask where it is, and answer the person it is about.

Next time that somebody asks you for *the table, today*, you will need two minutes too: one to ask what for, and one to send three columns.

Write your five lines in the notebook. In **Show Me the Evidence** somebody comes to look at whether all of this is true.
