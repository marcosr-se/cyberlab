## An auditor at ten o'clock

A chain of hotels wants to buy 4,000 lamps, with their app, for five years. In the contract there is one line: *the supplier has a certified ISO 27001*. Vera says yes, signs, and then asks Ada what an ISO 27001 is.

It is February 2027. In eight months a woman called Irene will come at ten in the morning, with a notebook, and she will say the same three words, all day: ***show me, please***.

In **Risk, Rules and Paper** you learned what evidence is, and in **The Paper That Works**, what an audit is. Here you are on both sides of the table: you prepare it, and you audit.

## What the certificate says

ISO 27001 does not say *this company is safe*. It says: *this company knows what it wants to protect, it decides with its head, it does what it has decided, and it corrects itself*. That machine for deciding is called the **ISMS**, the management system for the security of information:

```
      ┌──►  PLAN    what do we have, what can happen, what do we do about it
      │       │
      │       ▼
     ACT     DO     we do it, and it leaves evidence
  we correct  │
      ▲       ▼
      └───  CHECK   we measure, somebody of the house audits, the directors look at it
```

And it is always about **one part**, written in the certificate. It is called the **scope**. *The design and sale of lamps in the office of Lugo* does not say anything about the app, or about the warehouse.

| Year | What comes |
|---|---|
| **0** | stage 1: they read your papers, and see whether you are ready. Stage 2: they come to see whether it is true |
| **1** and **2** | a shorter visit each year |
| **3** | all of it again, or the certificate dies |

The company that gives the certificate has been accredited by somebody too. In Spain that is done by **ENAC**. A certificate from a company that nobody has accredited is a nice drawing.

[[scope]]

## Who comes, and who sends them?

Irene is not the only one who looks. These visits look alike, and what changes is **who sends the person** and **what is left at the end**.

| From inside | Who looks | What is left |
|---|---|---|
| **Self-assessment** | you, at your own work, with a list | what to repair. It is cheap, and nobody else has to believe it. Some customers accept it for something small |
| **Internal audit** (*internal compliance audit*, when it compares you with a rule) | somebody of the house who does **not** do that job | findings, for the directors |

| From outside | Who sends them | What is left |
|---|---|---|
| **Assessment** | you ask an expert | an opinion and advice. No certificate |
| **Independent audit** | you pay it, often because a customer asks. Irene is this | a result against a standard: yes or no, with findings |
| **Regulatory audit** | a **law** says that you must have one. The ENS does, for a system of category *media* | the same, and without it you break the law |
| **Examination** | the authority comes **itself**, such as the supervisor of a bank | it chooses the day and the questions, and it can give orders |

An internal auditor has a problem: she writes bad news about people who have lunch with her. Two things protect her:

- The **audit committee**: a few members of the board, the people above the directors. She reports to them, and not to the head of the computers.
- The **audit charter**: one or two pages that say what the internal audit is for, what it may open and ask (its **authority**), and that nobody gives it orders about what to find (its **independence**). The board approves it, before the first audit. Nobody can say afterwards *you may not look here*.

Lantern is small, and has no committee. Vera signs the charter, and a colleague from accounts looks at the work of Ada.

[[visit]]

## Ninety-three questions

At the end of the standard there is a list, *Annex A*, with 93 controls in four groups: **organisation** (37), **people** (8), **physical** (14) and **technology** (34). Another book, ISO 27002, explains how each one is done.

You do not have to do all of them. You have to **answer** for all of them. For each one: is it needed? Why? Is it done? The table with the 93 answers is the **Statement of Applicability**, and it is the first paper that Irene opens. Here are six lines of the one of Lantern:

| | Control | Applies | Why | Done | Evidence |
|---|---|---|---|---|---|
| **A** | 5.24 Planning for incidents | yes | risk 4: somebody comes into the shop | yes | the drill of 12 January |
| **B** | 7.4 Watching the building | yes | risk 9: theft in the warehouse | yes | the contract of the cameras, and the log of the alarm |
| **C** | 8.13 Copies | yes | risk 2: the computer that sells burns | yes | *we make them every night* |
| **D** | 8.28 Writing safe code | no | – | – | – |
| **E** | 8.30 Development done by others | no | all the code of the app is written in the house, by Leo | – | – |
| **F** | 8.32 Changes | yes | risk 6: a change stops the shop | in June | the plan, with a name and a date |

Look at **F**: it says that it is not done yet, and it is a good line. An auditor does not run from a problem that you know about, with an owner and a date. Irene runs from the ones that you did not know.

[[soa]]

## Now you are Irene

The rule of Lantern says: *when somebody leaves the company, their account is closed in 24 hours at most*. It is a beautiful sentence. You ask for the list of the people who left last year, and you choose eight, **you**, and not them:

| | Left | Account closed |
|---|---|---|
| 1 | 15 January, 14:00 | 15 January, 14:20 |
| 2 | 27 February, 18:00 | 28 February, 09:10 |
| 3 | 31 March, 15:00 | 2 April, 10:05 |
| 4 | 12 May, 14:00 | 13 May, 13:40 |
| 5 | 30 June, 17:00 | 1 July, 08:30 |
| 6 | 31 July, 14:00 | 7 September, 09:15 |
| 7 | 9 October, 12:00 | 9 October, 12:05 |
| 8 | 4 November, 18:00 | 5 November, 18:45 |

[[sample]]

This is **sampling**. Nobody can look at everything, so a few are looked at, chosen by the one who asks.

## Four more ways to ask

A list of dates does not tell everything. Irene has other tools:

| | What it is | Careful |
|---|---|---|
| **Assertion** | the directors write and sign: *our controls worked all year*. A SOC 2 report has one | it is what has to be **tested**. It proves nothing alone |
| **Interview** | *how did you close the last account?*, to the person who **does** it, and not to the boss | people tell you how it should be. Compare it with the record |
| **Functional testing** | make the control work once, on purpose: close a test account, and try to log in with it | it says that the control **can** do its job, today |
| **Behavioral testing** | see how people or a program act in real use: when they are in a hurry, or when something strange arrives | it shows what the paper does not know |

The last two are a pair. The lock of the warehouse closes: functional, very good. On Fridays somebody holds the door open with a box, because the van is waiting: behavioral. The same door, two answers.

[[tests]]

## What do you call what you found?

What comes out has a name:

| Name | When | And then |
|---|---|---|
| **Major** nonconformity | something that the standard asks for is not there, or it is so broken that the system does not do its job | no certificate until it is repaired and somebody has checked it |
| **Minor** nonconformity | the thing exists and works, and one day it failed | a plan with a date |
| **Opportunity** | it is all right, and it could be better | you decide |

Several small ones about the same thing can become a big one: it was not one day, it is how you work.

What does a good company do with a *minor*? Not only close account number 6. It asks **why**: in August there was nobody who did it. Then it repairs that, and in three months it looks at another eight. This has a name in every standard: **corrective action**.

[[finding]]

## The other alphabets

ISO is not the only one. They all say more or less the same thing, for different people:

| | What it is | When you need it |
|---|---|---|
| **ISO 27001** | a system for deciding, with a certificate | a customer from any country asks for it |
| **ENS** | the Spanish law for the public administrations and their suppliers | you sell to a town hall |
| **SOC 2** | a report about what you do, for your customers | a customer from the United States asks for it |
| **PCI DSS** | the rules of the bank cards | you touch card numbers |
| **CIS Controls** | 18 things to do, **in order**. The first group has 56 small tasks, for whoever begins | you are small and do not know where to start |
| **NIST CSF** | a map with six words, to see which part you are missing | you want to explain it to the directors |

Ask who is behind each one, because it changes who can oblige you:

- **A law**: the ENS. The state obliges you.
- **An industry**: PCI DSS. The brands of the cards made a council, and the council writes the rules. It is an **industry-based standard**. No parliament has voted it, and still you cannot say no: it is in your contract with the bank, and without it you do not take cards.
- **You choose it**: ISO 27001, SOC 2, CIS, NIST CSF. Until a customer writes it in a contract.

The six words of the **NIST CSF 2.0** are worth learning, because half of the job advertisements use them:

```
                    GOVERN   who decides, how much risk, with which rules
 ┌──────────┬───────────────┬───────────────┬──────────────┬─────────────┐
 IDENTIFY     PROTECT         DETECT          RESPOND        RECOVER
 what do      that it does    that we         that we        that we
 we have?     not happen      notice it       stop it        get up again
```

[[six]]

A framework is also good for comparing yourself. That is **benchmarking**: you put your numbers next to a reference. It can be a list, such as the CIS Benchmarks for how to set up a machine, or other companies like you, or yourself last year. *We repair a serious flaw in 40 days* says little. *Shops of our size need 25* says a lot. But it says where you **are**, and not whether it is enough: everybody can be bad at the same time.

And the **ENS** has its own statement of applicability too, signed by the person responsible for security. If you cannot do one of its measures, you may change it for another one that protects the same or better, and you write why. You know that kind of control: it is a *compensating* one.

[[which]]

## What is missing?

You have chosen a framework. Now, how far away are you? A **gap analysis** puts two columns side by side, what is asked and what there is, and looks at the space between them. This is a piece of the one that Ada made in February:

| What is asked | What there is | The gap | Who, until |
|---|---|---|---|
| accounts closed in 24 hours | it is done, and once it took 38 days | nobody does it in August | Ada, April |
| copies that have been **tried** | a copy each night | nobody has ever recovered one | Carla, March |
| a list of suppliers | nothing | all of it | Hugo, June |
| a second step for everybody | everybody has it | none | – |

It is not an audit: nobody passes or fails, and it is done **before**. It is not a risk analysis either, which asks *what can happen to us?* Here the question is *what is missing to reach this line?* Its last column is a plan of work, and next year you make the table again to see how much is left.

## When the customer is a bank: DORA

Since 17 January 2025 the banks, the insurers and the companies of payments of Europe have their own law, **DORA** (Regulation 2022/2554). It asks for five things: managing the risks of technology, telling about the serious incidents, testing, **watching their suppliers**, and sharing what they learn. The fourth one is the one that reaches you: if you write programs for a bank, its contract will ask you for half of this course.

Its clock is the fastest one that you will see:

```
 we know that            we decide that                 the bank tells
 something happens       it is serious                  its supervisor
     │                        │                              │
     │                        └── 4 hours at most ──────────►│
     └───────── and never later than 24 hours ──────────────►│
                                                             └─ 72 h ─► second report
                                                                            └─ 1 month ─► the last one
```

Two limits at the same time, and the one that comes first wins.

[[dora]]

## When something decides by itself: the AI Act

The European law of artificial intelligence (Regulation 2024/1689) does not look at which program you use, but at **what for**:

| Level | For example | What happens |
|---|---|---|
| **Forbidden** | giving people points for how they behave, and treating them worse for it | nobody may, since February 2025 |
| **High risk** | choosing who gets a job, or an exam | many duties: data, records, a person who watches. From 2 December 2027, and from 2 August 2028 if it is inside a product such as a lift or a toy |
| **Transparency** | a chat that answers customers | it has to say that it is a machine, since August 2026 |
| **The rest** | a filter for spam, recommending a lamp | nothing special |

Those dates of 2027 and 2028 are new: in July 2026 Europe moved them back, and there are many pages on the internet that still have the old ones.

A company that is not a factory of AI also needs four lines of its own: **which** ones we use and for what, **which data must never be pasted** in them, **who looks** at what comes out before it is used, and who says yes to a new one.

[[ai]]

## The questionnaire

Before an audit, there is usually an Excel sheet. A big customer sends you 180 questions, and wants them on Friday. There are three rules:

1. **Never say yes if it is not yes.** That paper goes with the contract. If one day something happens, somebody will open it.
2. **A *no* comes with three things**: what you do instead, what you are going to do, and when.
3. **Keep the answers.** The next customer will ask 150 of the 180.

[[hotel]]

## Where it was checked

Read on 25 and 26 December 2026. The ISO standards are not free, so what we say about them comes from the pages of whoever certifies.

| What | Where |
|---|---|
| ISO/IEC 27001:2022, its 93 controls and the Statement of Applicability (6.1.3 d) | the comparison of ANAB, the American body that accredits, and summaries of companies that certify |
| ENS: the declaration and the compensating measures | BOE-A-2022-7191, article 28 |
| the audit charter, and the board that approves it | the *Global Internal Audit Standards* of the IIA, 2024, read in summaries of Wolters Kluwer and Deloitte |
| the clock of DORA | Delegated Regulation 2025/301, article 5 |
| NIST CSF 2.0 | NIST, document CSWP 29, February 2024 |
| CIS Controls 8.1 | the Center for Internet Security |
| the new dates of the AI Act | Regulation 2026/1744, in force since 27 July 2026. We read it in summaries of lawyers |

## What you can do now

You can read what a certificate covers, and what it does not. You can tell an audit from an assessment, defend a Statement of Applicability, choose a sample, test what people say, give a finding its name, find your way among six frameworks, and answer a questionnaire without lying and without losing the customer.

This is a job by itself, and with very few people who also know how to look at a log or read code. If you liked it, look for *GRC* and *ISO 27001 Foundation*.

Write your five lines in the notebook. For the exams there is one thing more, the official name of everything that you know: **The Words of the Exam**.
