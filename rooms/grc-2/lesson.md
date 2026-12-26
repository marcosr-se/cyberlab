## Vera has a folder

In the folder of the policies of Lantern there are fourteen documents. The last one to be opened was opened in 2023, by the person who printed it. Vera, the director, asks you: *does this paper do anything?*

It is a fair question. A paper does not stop anybody. What it does is something else: it makes a thing happen **also on the day when the good person is on holiday**. If it does not do that, it is decoration.

In **Risk, Rules and Paper** you learned the words *risk*, *control* and *evidence*. Here you use them for what has no program: people, changes, suppliers and money.

First, four names that people mix. From the biggest to the smallest:

| Name | Says | Example | Who signs it |
|---|---|---|---|
| **Policy** | *what* we want, and why | Everybody comes in with a second step | the director |
| **Standard** | *how much*, exactly | The second step is an application or a key, never an SMS | whoever is responsible for security |
| **Procedure** | *how*, step by step | How to give a new person their key, in seven steps | the team that does it |
| **Guideline** | *advice* | How to choose a good name for a device | anybody who knows |

The first one changes every few years. The third one, every time that a button changes its place. That is why they do not go in the same document.

[[papers]]

## Every control has two surnames

When somebody says *we have to put a control*, almost everybody thinks of a program. There are many more, and they are named in two ways. First, **of what it is made**:

- **Technical**: a machine does it. A firewall, the encryption of a disk.
- **Operational**: people do it, every day. The guard, a course, looking at the records on Monday.
- **Managerial**: it is decided. A policy, an analysis of the risks.
- **Physical**: you can touch it. A lock, a fence, a camera.

These are the names of Security+. Others cut the cake in another way. CySA+ says *administrative* where Security+ says *managerial*. ISC2, in its CC, has only three: technical, physical and administrative. There the guard is *physical*, and the course is *administrative*.

And then, **when it acts**:

```
   before                              during          after
   ──────────────────────────────►   ─────────►   ──────────────►
   directive:    says what to do      detective:    corrective:
   deterrent:    takes away the wish    it sees it     it repairs it
   preventive:   does not let you

   compensating: takes the place of another one that you cannot have
```

CySA+ adds one more, **responsive**: it acts when the incident is already here, to stop it. For example, taking a machine off the network.

The last one is the most useful in real life. *This machine of the factory cannot be updated. So it goes alone on a network, and somebody looks at what goes in and out.*

The same thing can have two names. A camera frightens (deterrent) and sees (detective). What counts is what you want it for.

[[controls]]

## A Friday at six

Most of the days when a company stops, there is no attacker. Somebody changed something. **Change management** is the way of changing things without surprises, and it fits in six questions:

| Question | Bad answer |
|---|---|
| **Why?** | *The supplier says so* |
| **What does it touch?** What needs this to work? | *Nothing, I think* |
| **Who says yes?** The owner of the thing, not the one who does it | *I told somebody* |
| **When?** At an hour when it hurts little, and people know | *Now, I have a moment* |
| **How do we know that it has gone well?** | *If nobody calls* |
| **How do we go back?** And until what time can we? | *It will not be necessary* |

The last one is called the **backout plan**, and it is the first one that is missing. It is written before, because at four in the morning nobody thinks well.

And the paper that is left also helps you. When the alarm rings at 22:10, the first question is *did somebody change something at 22:00?*

[[change]]

## The company of somebody else

Lantern has fourteen people and forty suppliers: the bank, the cloud, the program of the salaries, the one that waters the plants. Some of them have your data, and others have your keys. **Code You Did Not Write** is about the libraries that you bring in. This is the same, with companies.

It is done in three moments:

1. **Before you sign.** What will it have of ours? What happens if it disappears tomorrow? Can it show something: a certificate, a report of an audit?
2. **In the contract.** What is not there does not exist: how long it takes to tell you about an incident, who it works with, if you may check, and **what it does with your data when it ends**.
3. **Once a year.** Is it still as it said? Does it still need the access that it was given?

The contracts have initials, and they come up in every exam:

| Initials | What it is |
|---|---|
| **NDA** | we do not tell what we see |
| **MSA** | the general rules between the two, for all the jobs |
| **SOW** | one job: what, when, how much |
| **SLA** | how well it has to work, with a number, and what happens if it does not |
| **MOU** | we want to work together. It says the wish, and normally it does not oblige |
| **DPA** | what it may do with the personal data that you give it. In Europe it is compulsory (article 28 of the GDPR) |

[[contracts]]

[[supplier]]

## How much does a risk cost?

*High*, *medium* and *low* are good for putting things in order. To ask for money you need a number, and there is a small sum for that:

```
  value of the thing  ×  part that is lost  =  SLE    what it costs once
  SLE  ×  times a year (ARO)                =  ALE    what it costs each year
```

- **SLE**, *single loss expectancy*. The part that is lost is called the *exposure factor*.
- **ARO**, *annualized rate of occurrence*. Once every four years is 0.25.
- **ALE**, *annualized loss expectancy*.

An example. The van of Lantern is worth 20,000 euros. In an accident half of it is lost, and there is one every five years: 20,000 × 0.5 = 10,000 each time, by 0.2, is **2,000 euros a year**. If somebody sells you something that avoids all the accidents for 3,000 euros a year, say no, and thank them.

[[ale]]

Be careful with this number: it looks exact, and it is born from two guesses. Use it to compare, and say where it comes from. And there are things for which it is of no use: what is the price of the health of a person?

Two more words. The **risk appetite** is how much risk a company wants to take in order to earn. The **tolerance** is how far it lets it go before somebody has to act. A bank and a company of three friends have different ones, and both can be right.

## Somebody comes to look

An **audit** compares what you say with what you do. It is not an exam of security, and it is not a pentest: they do not look for a way in. They ask for the evidence.

| | Who does it | What for |
|---|---|---|
| **internal** | somebody of the company who does not do that job | to find it before the others do |
| **external** | somebody from outside, without anything to gain | so that a customer believes it |
| **attestation** | somebody signs that it is true. In a SOC 2 report, an independent auditor signs | so that there is a name behind it |

About SOC 2 there is a question in almost every interview. **Type I** says that, on one day, the controls were well designed. **Type II** says that they worked **during months**. A photo, and a film.

How do you go through it without suffering? Do not prepare papers the week before. Each control leaves its evidence by itself: a ticket, a record, a list with a date. If you have to make it for the auditor, the control did not exist.

[[audit]]

## People are not the weakest link

You will hear that sentence. It is unfair, and it does not help. People open false emails because **opening emails is their job**. If one click destroys the company, the problem is what comes after the click.

A good programme does three things: it is short and often (ten minutes, and not a day a year), it speaks of the work of each one (accounts, about invoices; the warehouse, about the person with two coffees), and it makes it easy to **tell**.

Many companies send false emails of their own to practise. Look at the two numbers that they give, from the same company, in a year:

| | January | June | December |
|---|---|---|---|
| clicked | 24 % | 11 % | 9 % |
| told somebody | 4 % | 19 % | 46 % |
| time until the first one told | 3 h 10 min | 41 min | 6 min |

[[click]]

And never use a false email about a bonus, or about a dismissal. You win a click, and you lose the person who was going to tell you.

## One page that does something

Choose one: the policy of the devices that people take home. **The Laptop in the Taxi** is about what happens without it.

A policy that works has: what it wants and why (two lines), whom it is for, **what has to be done** (five sentences that can be checked), what to do if you cannot, who looks after it, and when it is looked at again. One page. If it needs a lawyer to be understood, nobody will do it.

[[page]]

## What you can do now

You can tell a policy from a procedure, call each control by its two surnames, ask the six questions before a change, read the initials of a contract, put a price on a risk, and look at the right number of a campaign.

None of this appears in a film, and in many companies it is half of the job. Whoever can do both halves is worth a lot.

Write your five lines in the notebook. This half goes on in **What Is This Data Worth?**, and then, in **Show Me the Evidence**, an auditor comes. The certificate that asks for it first is Security+: in the page *Certifications* you can see which points you already have.
