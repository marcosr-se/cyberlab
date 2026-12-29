## The other half of the job

This room has no machine. It has paper, and it is more interesting than it looks.

The report of Kettle is on the table of Vera, the director of Lantern Supplies. She has called Olga, who is a lawyer, and she has also called you:

> *Olga knows the law, but she does not know what a hash is. You know what a hash is. I need the two of you at the same table.*

Companies have a name for this work: **GRC**, *governance, risk and compliance*. In simple words: who decides, what can go wrong, and which rules we have to follow. It is also a way into security for a junior who can talk to both sides.

```
 RISK         ──►  CONTROL       ──►  EVIDENCE       ──►  AUDIT
 what can we       what do we do      how do we show      somebody else
 lose?             about it?          that we do it?      comes to look
```

> **Read this first.** This room is a summary for a programmer, and not legal advice. The dates, the numbers and the articles were checked on **24 December 2026**. The list of the pages is at the end. Laws change, so before you use a date of this room at work, look at it again.

## Four words that people mix

Take the file of users of **Hash Day**. Four different sentences talk about it:

| Word | The sentence |
|---|---|
| **Flaw** | the records are fast and have no salt |
| **Risk** | somebody could steal the file, and open the email of our customers with the same passwords |
| **Control** | each record has its own salt and many rounds, and the common passwords are not accepted |
| **Evidence** | the count of last Monday: 251 slow records, and no fast ones |

A flaw is about a program. A risk is about **people and money**, so it always says who loses what. A control is what you do. And the evidence shows that you really do it.

[[words]]

## One table for all the risks

In **Thinking Before Coding** you made a page with the threats of one program. A company does the same with everything that it has, and it calls it the **risk register**. It is only a table, but it is the one that the director looks at:

**Risk register · Lantern Supplies · 25 January 2027**

| Risk | L x D | Answer | Control | Who | Until | Evidence |
|---|---|---|---|---|---|---|
| Somebody steals the file of users and opens the email of our customers | 2 x 3 = 6 | reduce | slow records with salt | Ada | 26 February | the count of old records, each Monday |
| The computer that sells burns, and nobody can buy for a week | 1 x 3 = 3 | reduce | a copy each night, in another building | Carla | 29 January | the last time that we recovered a real file |
| Somebody parks in front of the door, and the van is late | 3 x 1 = 3 | accept | nothing | Vera | – | – |

L is the likelihood and D the damage, from 1 to 3. There are four answers: **avoid** (we stop doing it), **reduce** (a control), **transfer** (an insurance pays a part) and **accept** (we live with it, and somebody signs). These three columns are the important ones:

- **Who.** One person, with a name. *The team* is nobody.
- **Until.** A date. Without it, a risk lives in the table for ever.
- **Evidence.** How will we know that it is done, and that it is still done in June?

[[register]]

To be sure that no kind of risk is missing, sort them into **categories**. The names change from one company to another, and these are common:

| Category | The question | At Lantern |
|---|---|---|
| **strategic** | are we going in the wrong direction? | everybody buys lamps in one big website, and not in ours |
| **operational** | what can stop the work of every day? | the computer that sells burns |
| **financial** | what can cost us money directly? | a customer does not pay for 4,000 lamps |
| **legal**, or of *compliance* | which rule can we break? | we keep data that we should have deleted |
| **technical** | what can fail in the machines and the programs? | a library with a flaw |
| **reputational** | who will stop trusting us? | a bad story in the newspaper |

One risk can be in two of them. The table is for finding the empty row: a register with twelve technical risks and nothing else was written by a technician, alone.

## The wheel does not stop

A register that is written once is a photo of last year. The work is a circle, the **risk management lifecycle**:

```
   ┌─► IDENTIFY ───► ASSESS ─────► TREAT ──────► MONITOR ──┐
   │   what could    how likely,   one of the    is it     │
   │   happen?       how bad?      four answers  still so? │
   └───────────────────────────────────────────────────────┘
      again: each quarter, after a big change, after an incident
```

The last line is the **review**. And everybody whom the risk touches is a **stakeholder**, with a different part:

| | Who | With the computer that sells |
|---|---|---|
| **is asked** | whoever does the work, and knows what really happens | Carla, who makes the copies |
| **decides** | the owner of the risk, with a budget | Vera |
| **is told** | whoever has to live with it | the people who answer the telephone |

When you assess, count also what **already works**: these are the **current mitigations**. Score each risk twice:

```
  the computer that sells burns
  with nothing                    L 2 x D 3 = 6   the inherent risk
  today: the machine is new       L 1 x D 3 = 3   the current mitigation already helps
  with a copy in another building L 1 x D 1 = 1   what you buy with the new control
```

Without the line in the middle, you pay for a control that you already have, or you believe in one that nobody has tested. So next to each one, write when it was last tried.

What is left after the controls is the **residual risk**, and it is never zero. Ada cannot accept it alone: Vera signs. That is **management oversight**: the directors do not repair anything, but they look at the numbers, ask, and answer for what they accepted.

## The number that warns you

Every Monday Ada has these four numbers:

| | Number | This week | The line |
|---|---|---|---|
| **A** | visits to the shop | 41,000 | goal: 40,000 |
| **B** | repairs finished on their date | 96 % | goal: 95 % |
| **C** | serious flaws open for more than 30 days | 7 | call Vera at 5 |
| **D** | laptops without updates for a month | 2 | call Vera at 4 |

They are of two families:

- **KPI**, *key performance indicator*: **are we doing our work well?** It has a goal that you want to reach.
- **KRI**, *key risk indicator*: **is the danger growing?** It has a **threshold**, a line. Crossing it makes somebody act *before* the bad day.

And numbers are shown in three ways:

| | Who reads it | When | What it is |
|---|---|---|---|
| **Dashboard** | Ada and her team | all day | a screen that changes by itself |
| **Score card** | whoever leads each department | each month | goal, result, and a colour |
| **Report** | Vera and the directors | each quarter, or after something serious | what it means, in words, and what they have to decide |

[[kri]]

## Evidence: show me

*Do you have copies?* Everybody says yes. *Show me the last file that you recovered from one*, and then there is a silence.

| The control | This is not evidence | This is |
|---|---|---|
| a customer only sees their own invoices | *we have repaired it* | the test of every week, with its date: as `test1`, ask for an invoice of `test2`, and get a 404 |
| a copy each night | the bill of the company that keeps the copies | the day when somebody recovered a file, and how long it took |
| the team knows how to recognise false emails | a photo of the course | how many people warned about the last strange email, and how fast |

Good evidence has three things:

1. **A date.** *It works* is always about one day.
2. **It shows the result**, and not the intention.
3. **It is made by the work itself**: a log, a list, a test. If somebody has to write it by hand the night before, it is a story.

You already know how to make evidence. Every log and every test of this course is one.

[[evidence]]

## Somebody comes to look

An **audit** is when a person who has not done the work compares three things: what the rule says, what the paper says, and what really happens. They do not look at everything. They ask for ten names at random, and want to see those ten.

```
 the paper     "whoever leaves loses their account on the same day"
                    │
 the question       └─► "show me Marta, Pablo and Lola, who left this year"
                             │
 what happens                └─► Pablo left in March, and he logged in on Tuesday
```

Two names appear in many job offers:

| | In one line |
|---|---|
| **ISO/IEC 27001** | an international standard: how a company looks after its security, as a system and every year. If the audit goes well, there is a **certificate** |
| **SOC 2** | it comes from the accountants of the United States: an auditor writes a **report** about the controls of a company that keeps the data of others. Type 1 looks at one day, and type 2 at several months |

Neither of them says *this company is safe*. They say that somebody has looked at certain things, on certain dates.

## Is it about a person?

Now the rules. The most important one for a programmer is the **GDPR** (in Spain, **RGPD**), the European law for personal data. It touches every company that keeps something about people, even the smallest one.

**Personal data** is any information about a person whom somebody can identify, **directly or indirectly** (article 4). The word *indirectly* is the one that surprises programmers:

```
 "Elena, Paseo del Viento 12"   ──────────────────►  Elena    personal
 "customer 4417 bought a lamp"  ──►  the table  ──►  Elena    personal too
 "we sold 312 lamps"            ──►  nobody                   not personal
```

So a number, the address of a computer in a log or a cookie can be personal data. The question is not *is there a name here?*. It is *can somebody get to a person from here?*

[[personal]]

## What it asks from your code

The law has 99 articles. For the person who writes the program, most of it comes down to a few sentences of article 5:

| The law says | In your program |
|---|---|
| only for a purpose that you have explained | the email for the invoice is not for advertising |
| **only what is necessary** | why does a shop of lamps ask for the date of birth? |
| only for the time that is necessary | something deletes it, without anybody having to remember |
| correct | a customer can change their address |
| protected | the owner of the invoice is checked, and the passwords are slow |
| and you can **demonstrate** it | evidence, once more |

The second one is the best friend of a programmer. What you do not keep, nobody can steal, and you never have to tell anybody about it.

And a common mistake: to copy the real database to your laptop, *only to try something*. Now there are two places to protect, and one of them travels by train. For tests, invent the people.

## Seventy-two hours

One day it happens. The law calls it a **personal data breach**: the data has been lost, changed, or seen by somebody who should not see it. It does not need a hacker: an email to the wrong person is enough.

```
 a breach ──► write it down, ALWAYS: what happened, what it caused, what you do
                  │
                  ▼
        could it harm the people? ── unlikely ──►  only in your own record,
                  │                                with the reason
                 yes
                  ▼
        tell the authority: in 72 HOURS at most
                  │
                  ▼
        is the risk for them HIGH? ── yes ──►  tell the people too,
                                               soon and with simple words
```

In Spain the authority is the **AEPD**, the *Agencia Española de Protección de Datos*. It has a free questionnaire, *Asesora Brecha*, which helps you to decide.

These are articles 33 and 34, and the clock has its own rules:

- It starts when the company **knows** it: when it is reasonably sure that personal data has been touched. A strange email is a reason to look, and to look **now**. It is not yet to know.
- It counts **hours**. Nights, Sundays and Christmas are included.
- You do not need to know everything. You tell what you have, and the rest later. If you arrive late, you have to say why.

> You may read that the 72 hours are now 96, and only for the serious cases. It is a proposal of the European Union, called *Digital Omnibus*. In October 2026 the governments agreed on what they want, and the Parliament has not voted yet. On 24 December 2026, the law still says **72**.

[[clock]]

[[whom]]

## Not every breach goes to the AEPD

Look at the drawing again. The first line is always the same: write it down. But if harm is unlikely, it ends there. What makes it unlikely is almost always something that somebody did **before**: they encrypted, they had a copy, or they never kept that data.

[[quiet]]

That is why your work and the work of Olga are the same work. She fills in the form in a day. If the records are slow and have salt, the form is much shorter.

[[facts]]

## When many people depend on you: NIS2

The second rule is not about data. It is about services that cannot stop: light, water, trains, hospitals. It is a European directive, and its name is **NIS2**.

| | |
|---|---|
| **Who** | companies of certain sectors: energy, transport, banks, health, water, internet and its services, public administration, post, waste, chemicals, food, factories of some products… |
| **How big** | as a general rule, from 50 workers, or with more than 10 million euros, both of sales in a year and of balance. Some are always in, even if they are small, such as the ones that look after the names of the internet |
| **What** | manage the risks, and the directors answer for it. And tell when there is a serious incident |

It has three clocks, and the third one does not start with the others:

```
 you know it
     │
     ├── 24 hours ──►  a first warning: could it be on purpose?
     │
     └── 72 hours ──►  the notification: how serious is it?
                            │
                            └── one month ──►  the final report: the cause, the repairs
```

**And in Spain, today?** A directive is an instruction for the countries: each one has to write its own law. Spain has not finished:

| Date | What has happened |
|---|---|
| 17 October 2024 | the last day that the countries had |
| 14 January 2025 | the government approves a draft, the *Ley de Coordinación y Gobernanza de la Ciberseguridad* |
| 8 July 2026 | the European Commission takes Spain to the Court of Justice, with Ireland, France and the Netherlands |
| **24 December 2026** | we do not find the new law in the BOE. The older rules, from 2018 and 2021, are still in force, and they touch fewer companies |

So the hours of the drawing come from the directive. To whom you tell it, and the fines, will be in the Spanish law. The teams that help are already there: **INCIBE-CERT** for companies and citizens, and **CCN-CERT** for the public administrations.

[[month]]

## When you work for the state: ENS

The **Esquema Nacional de Seguridad** is Spanish, and this one is in force: Royal Decree 311/2022. It is for **all the public administrations**. And also for the private companies that give them a service: if you sell a program to a town hall, it is for you. So a company of five people can be inside only because of one customer.

First you look at how bad an incident would be. There are five questions, and the answer to each one is low, medium or high:

| | If it fails… |
|---|---|
| confidentiality | somebody reads it |
| integrity | somebody changes it |
| availability | nobody can use it |
| authenticity | it is not from the person who it says |
| traceability | nobody knows who did it |

You know the first three from **Rules of Engagement**. The **worst** answer of the five decides the category of the whole system:

| Category | The worst answer | How you show that you follow it |
|---|---|---|
| **BÁSICA** | low | you look at it yourself, and sign it |
| **MEDIA** | medium | an audit from outside, and a certificate |
| **ALTA** | high | the same, with more controls |

After that, there is an audit at least every two years.

[[category]]

## When you sell something with a program inside: CRA

The newest one is the **Cyber Resilience Act**. It is for whoever **makes and sells** products with a digital part: a lock with an app, a camera, a toy, a program that you install. The product has to be safe when it is sold, and to receive repairs afterwards.

```
 10 December 2024         11 September 2026             11 December 2027
 it begins to exist  ──►  the duty to TELL begins  ──►  everything else
```

We are between the last two dates. Since September, a manufacturer who learns that somebody **is already using** a flaw of its product has to say so: a warning in 24 hours, the details in 72, and a final report at most 14 days after there is a repair. It is done once, on a platform of ENISA, the European agency for cybersecurity.

You know that idea from **From CVE to Decision**: it is the difference between a flaw that exists and a flaw of the KEV list. It is a regulation, and not a directive. So it works in all the countries as it is, without waiting for a Spanish law.

## Which one touches us?

| | It is about | It touches | The clock |
|---|---|---|---|
| **GDPR** | data of people | everybody who keeps some | 72 hours, to the AEPD |
| **NIS2** | services that many people need | certain sectors, from a certain size | 24 hours, 72 hours and one month |
| **ENS** | the systems of the public administrations | them, and the companies that work for them | – |
| **CRA** | products with a digital part | who makes them and sells them | 24 hours, 72 hours and 14 days |

One company can have several at the same time. And a contract can ask for more than the law: for an ISO 27001, for example.

[[touch]]

## And if we do not?

*What can they do to us?*, asks Vera. *A fine?* Not doing what a rule asks is called **non-compliance**, and it is paid in six ways:

| Consequence | Who does it | Example |
|---|---|---|
| **Fine** | an authority, and it is money | GDPR: for not telling a breach, up to 10 million euros or 2 % of the sales in the whole world in a year. For breaking the principles of article 5, up to **20 million or 4 %**. For a company, the limit is the higher one |
| **Sanction** | an authority too: it limits or **forbids** | *You may not use that data until this is repaired* |
| **Loss of license** | whoever gave the permission to work | a bank or a clinic without its permission has to close |
| **Contractual** | the other company, with the contract in its hand | a penalty for each day, the end of the contract, or no more payments with cards |
| **Legal** | a judge | Elena asks for money for the harm. A director may have to answer too |
| **Reputational damage** | nobody, and everybody | the customers buy their lamps in another place |

In many books *sanction* is any punishment of an authority, the fine too. When you see the two together, the fine is the **money**, and the sanction is what you **may no longer do**.

The last one has no limit written in any law, and it can cost more than the fine.

[[price]]

## Where it was checked

All of this was read on 24 December 2026 in these places. When you need a date for something serious, go there, and not to a blog.

| What | Where |
|---|---|
| GDPR, NIS2 and CRA, the texts | EUR-Lex: 2016/679 (articles 4, 5, 33, 34, 58, 82 and 83), 2022/2555 (2, 3 and 23) and 2024/2847 (14 and 71) |
| how the 72 hours are counted | the guide of the AEPD about breaches, and the guidelines 9/2022 of the EDPB, the board of all the European authorities. They send you to Regulation 1182/71 (article 3) |
| ENS | BOE-A-2022-7191 (articles 2, 31, 38 and 40, and annex I) |
| Spain and NIS2 | the European Commission, note of 8 July 2026, and the BOE: the search of new laws, and the page of the Royal Decree-law 12/2018 |
| the proposal of the 96 hours | the European Parliament, file 2025/0360(COD): no vote yet. What the governments agreed in October is **not** from an official page: we read it in articles of lawyers |
| the platform of the CRA | ENISA, 11 September 2026 |

## What you can do now

You can turn a flaw into a line that a director understands, choose the number that warns before the bad day, and say what would prove that it is repaired. When something happens, you know which clock starts, at what time, and who has to know. And if you do not remember an article, you know where to look.

Write your five lines in the notebook. The papers go on in **The Paper That Works**: policies, money, courses and ethics. And there are two halves of this room in others. In **The Worst Morning** the clock is running, and the attacker is still inside. In **Security in the Pipeline**, a computer makes the evidence for you, on every change of the code.
