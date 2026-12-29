## Somebody else at three in the morning

On Sunday at 03:10 the shop of Lantern stopped, and it slept until Ada woke up. Vera is tired of it: *let us pay a company that looks after the machines at night.*

It is a good idea. It also means that some people whom you have never seen will have a key to everything. This room goes with that supplier, from the first email to the goodbye.

A supplier is a **third party**, or a **vendor**. For whoever wants to come into Lantern, each one is another door, and three kinds deserve a name:

| Kind | What it does for you | What it has of yours |
|---|---|---|
| **Managed service provider** (**MSP**) | looks after your computers, from far away | **keys** to your machines |
| **Software as a service** (**SaaS**) provider | rents you a finished program, on its own computers | your **data**, and sometimes keys to your other programs |
| **Logistic provider** | brings, keeps and carries things | the **box**, for two days, and the address of your customers |

The one who makes a machine or a library is a fourth door. You know it from **Code You Did Not Write**.

They are not the same risk, so you do not ask them the same questions. If somebody gets into an MSP, they can act in your house. If it is a SaaS, they read what you left there. If it is the van, the computer that arrives may not be the one that left.

[[three]]

## One key, a thousand houses

Why would an attacker choose your MSP, and not you? Count:

```
  attack one shop   ──►  one shop
  attack its MSP    ──►  the MSP ──► the shop, the dentist, the school, the town hall…
```

In July 2021, criminals used a flaw of Kaseya VSA, a program with which many MSPs manage computers. Kaseya counted fewer than 60 customers of its own that were hit. Many of them were MSPs, and behind them there were up to 1,500 companies. Many of those had never heard the name of Kaseya.

You cannot repair your MSP. You can make its key smaller:

- **its own accounts**, one for each technician, with a second step. Never a shared one, and never yours
- **only the machines that it looks after**, and never the group of the administrators of everything
- **one way in**, open when it is needed, and not all the year
- **records on your side** of what they do, and somebody who reads them
- **written in the contract**: these four things, and in how many hours they tell you if something happens to them

This is **least privilege** (each one can do their work, and nothing else), for a whole company.

## The box had been opened

Lantern buys three laptops. The van says *Tuesday*, and they arrive on Friday, with the box closed with brown tape. Is it a problem? Perhaps the van broke down. Perhaps somebody had them for three days.

A thing can be **tampered with** on the way (somebody opens it and changes something), or **swapped** for another one that looks the same. What helps is cheap:

1. Buy from the maker, or from a shop that the maker names. Not *the same one, much cheaper*.
2. Ask for a **tamper-evident seal**: when it is opened, it breaks and you can see it. It does not stop anybody. It tells you.
3. When it arrives, compare the **serial number** with the one that the seller sent you **by another road**. A paper inside the box was in the hands of the same person.
4. Sign with the hour and the state of the box. If something is wrong, do not switch it on and *see*. Put it apart, and call.
5. Install the system again from your own copy before you use it.

And it works in the other direction too. The old disks that you send away to be destroyed travel in a van.

## When they are broken into, and not you

In August 2025 it happened to many companies at the same time. They used **Drift**, a program for talking with customers on a website. They had connected it with their Salesforce, where they keep the customers. For that they had given it a **token**: a key for a program, that works without a person and without a second step.

Somebody stole those tokens from the supplier. From 8 to 18 August they went in with them, and copied customers and messages. Then they looked inside the messages for something better: passwords and keys of the cloud, which people had written there. On 20 August all the tokens were cancelled.

No password of those companies was guessed. Nobody clicked on anything. In the records, a program that had permission was reading what it could read.

What does a customer do on that morning? From the most urgent to the slowest:

| | Do | Because |
|---|---|---|
| 1 | **cut**: cancel the token, and any other key that they have | what is open is still open |
| 2 | **look** at your own records: what did that key read, since when? | their list of victims may arrive in three weeks |
| 3 | **change** the passwords and keys that were written in what was read | they are the next door |
| 4 | **ask** the supplier: what, when, is it closed, what do you know about us? | in writing, with a date |
| 5 | **tell** who has to know, if there is data of people | the 72 hours of **Risk, Rules and Paper** begin when **you** know it, and not when they finish |

To do the first one in five minutes, you need a list of what each supplier has. We will make it at the end.

[[token]]

## Four letters before the contract

Now, let us buy. Vera wants to ask one friend for a price and sign. But you do not know yet what exists, and you cannot compare one price with nothing. The initials look the same, and each one asks for something different:

| | You say | You get |
|---|---|---|
| **RFI**, *request for information* | *we have this problem. What exists? How is it normally done?* | ideas. Nobody promises anything |
| **EOI**, *expression of interest* | *we are going to buy this. Who wants to take part?* | a list of the ones who are interested and can do it |
| **RFP**, *request for proposal* | *this is our problem and our rules. How would **you** solve it, and for how much?* | whole solutions, all different. You choose with points |
| **RFQ**, *request for quotation* | *forty laptops of this model. How much?* | a number |

```
 I do not know what exists ──► RFI ──► EOI ──► RFP ──► contract
 I know exactly what I want ─────────────────► RFQ ──► contract
```

You do not always need all of them. A small company jumps. The question is always the same: *what do I not know yet?* (In some countries it is the supplier who writes the EOI, to say *I am interested*. The idea is the same: before the proposals, and without any promise.)

And write the **rules** in the RFP: the second step, the hours to tell you, the way out. After the signature, each rule costs money.

[[ask]]

## Whose cousin is he?

Three proposals have arrived. Hugo, who does the accounts, says that the second one is the best by far. He is perhaps right. He also has a brother who is the commercial director of the second one, and he has not said it.

A **conflict of interest** is when the person who decides can win something with one of the answers. It does not say that he has done anything bad. It says that nobody can believe the decision, not even if it is good. What you do has three words:

1. **Declare it**, before, and in writing.
2. **Leave** that decision: he does not give points, and he does not see the other proposals.
3. **Write down** who decided instead.

The same happens with an auditor who sells you the repair, or with a supplier that pays a trip for the person who chooses.

Before you sign, there is also the **due diligence**: you check that what they say is true. Who are they, do they have money for next year, who works for *them*, have they had an incident, what does somebody from outside say about their controls? In **The Paper That Works** you learned to tell a SOC 2 of type I from one of type II. This is the day to ask for it.

[[cousin]]

*We are very safe* costs nothing to say. What lets you believe it are the **assurance mechanisms**. From the weakest to the strongest:

| | Who says it | Look at |
|---|---|---|
| a **questionnaire** | the supplier, about itself | the answers that say only *yes* |
| an **attestation** or a certificate: SOC 2, ISO 27001 | an auditor from outside | the dates, and if it covers **your** service |
| a **penetration test** | somebody who has attacked it, with permission | the four questions below |
| your own **audit** | you, or somebody whom you send | you need the right to do it in the contract |

They will not give you the whole report of the pentest, because it says where the holes are. Ask for the **summary**, and for four things: **when** it was (this year?), **who** did it (somebody from outside?), **what** it covered (the program that you will use, or only their website?), and if what they found **is repaired**, with a second test. And never test a supplier yourself without their permission in writing.

## What they cannot do

No supplier can do everything, and a good one tells you. The bad moment to discover a limit is a Sunday. These are the **limitations**, or **constraints**, to look for:

| Limit | The question | A bad sign |
|---|---|---|
| **staffing** | how many people know our case? Who is there at night, and in August? | *Marcos knows all of that* |
| **resource availability** | do they have room for us, spare parts, and in how many hours? | *we would have to order it* |
| **environment** | where does it work? With which systems? Is our part separate from the ones of the other customers? | *it only works with the version of 2019* |
| **law** | in which country are the data? Which rules must they obey? | *I would have to ask* |
| **money** | what is included, and what do we pay apart? | a price that is good only for the first year |

A limit is not a reason to say no. It is something that you write down, and decide who covers it. If they have nobody on Christmas Day, you do.

[[limits]]

## Is it worth the money?

*Safe* is not a number, and Vera pays with numbers. You have half of the sum already: the **ALE**, what a risk costs each year. If you know it before and after, you can say if the protection gives back more than it costs:

```
  what you save  =  ALE before  −  ALE after
  ROSI           =  (what you save  −  what it costs each year)  /  what it costs each year
```

The **return on investment** (**ROI**) is this for any purchase: *(what I win − what I pay) / what I pay*. For security you do not win, you **stop losing**, and it is called **ROSI**, *return on security investment*. It is written in per cent.

An alarm for the warehouse. The thefts cost 5,000 euros a year, and with the alarm they would cost 1,000. The alarm costs 2,500 a year. You save 4,000, so (4,000 − 2,500) / 2,500 = 0.6. That is **60 %**: each euro comes back, with 60 cents more. Zero is *neither win nor lose*. Below zero, you pay more than you save.

[[rosi]]

As always with these numbers, two of the three are guesses. Say it before somebody else does.

## The papers, and which one obliges

You have already met three of them: the **SOW** (one job), the **SLA** (how well, with a number) and the **DPA** (personal data). Here is the whole family:

| Initials | Full name | What it says |
|---|---|---|
| **NDA** | *non-disclosure agreement* | what I see in your house, I do not tell. It is signed **first**, before you show anything |
| **MOU** | *memorandum of understanding* | we want to work together. A wish: normally it does not oblige |
| **MOA** | *memorandum of agreement* | the same, one step further: **who does what**, with responsibilities written down |
| **MSA** | *master service agreement* | the general rules, once, for all the jobs that will come |
| **SOW** · **WO** | *statement of work* · *work order* | one job that hangs from the MSA: what, when and how much |
| **SLA** | *service-level agreement* | how well it has to work, and what you pay if it does not |
| **BPA** | *business partners agreement* | two companies do a business **together**: how they share the work, the money and the decisions |

MOU and MOA are the pair that people mix up. *We would like to share a warehouse one day* is an MOU. *You put the building, I pay the guard, from May* is an MOA.

And one sentence that has to be there: the **right-to-audit clause**, *we may come and look, or send somebody*. Without it, your question *can I see it?* has an easy answer.

[[papers]]

## The promise, and the number that you want

The SLA is a promise to somebody else. Before it breaks, somebody has to notice. So there are three names for one number:

| | What it is | For our supplier of the night |
|---|---|---|
| **SLI**, *indicator* | what is **measured** | the shop answered 99.7 % of the time this month |
| **SLO**, *objective* | what the team **wants** to reach. It is stricter, and nobody pays if it fails | 99.9 %: about 43 minutes stopped in 30 days |
| **SLA**, *agreement* | what the **contract promises**. If it fails, there is a penalty | 99.5 %: 3 hours and 36 minutes |

This month they have missed their objective, and kept their promise. It is a warning, and it arrived in time: that is what the space between the two is for.

**Service-level monitoring** is measuring it, all the time. Three rules: measure **from outside**, as a customer sees it; do not use only the numbers of the supplier, who marks their own exam; and write in the contract what happens after a failure, such as money back, a meeting, or the right to leave.

## A list with a date

You have signed. Most companies stop here, and it is now that the risk begins. A **vendor registry** is the list of your suppliers, and it is what you open on the bad morning:

| | Supplier | Owner here | Data of people | Access | Risk | DPA | Contract until | Last review |
|---|---|---|---|---|---|---|---|---|
| **A** | program of the salaries | Hugo | salaries | none: we go to them | high | yes | June 2028 | March 2027 |
| **B** | the old company of the website | Leo | none | administrator of the website | high | – | **February 2027** | January 2027 |
| **C** | the one who waters the plants | Vera | none | a card, on Mondays | low | – | May 2028 | April 2025 |
| **D** | the van | *the warehouse* | addresses of customers | none | medium | yes | March 2028 | June 2027 |
| **E** | the one who sends our emails | Nina | emails of customers | none | medium | **no** | July 2028 | May 2027 |
| **F** | the cloud | Ada | everything | none: we go to them | high | yes | yearly | September 2027 |

Our four rules:

1. The owner is **one person**, with a name.
2. If they have data of people, there is a DPA.
3. If the contract is over, the access is over.
4. The review has a rhythm: **high** and **medium** each year, **low** every three years.

Watching them after the signature is called **vendor monitoring**. In each review you ask four things: *do they still need that access?*, *is their report of this year?*, *has the SLA been kept?*, *has something changed: owners, country, the companies that work for them?*

Today is 2 November 2027. Look at the table with the four rules.

[[registry]]

## Say goodbye on the first day

The company of the website raises its price by 40 %. You want to leave, and you cannot. The pages are in a format that only their program reads, the name of the shop is registered in *their* name, and nobody at Lantern knows how it works.

This is **vendor lock-in**: leaving costs so much that you stay with somebody whom you would not choose today. The ropes are always the same: a **format** of their own, **knowledge** that only they have, a **contract** that renews itself, and the **price** of taking your data out. They are cut before you sign, with an **exit clause**:

| | What to write |
|---|---|
| the data | how you take them out, in which open format (CSV, SQL), and how many days you have |
| the help | they work with the next one for a month, at a known price |
| what is yours | names, certificates, accounts and code, in your name from the first day |
| the end | they delete what they have, also in their copies, and they say it in writing |
| the keys | which accesses are closed, and on which day |

The law helps a little. The European **Data Act** says that, from 12 January 2027, the providers of cloud cannot charge you for moving to another one. It pays for the door, and not for the work: turning your things into another format is still yours.

And do what you would do with a copy: try it. Once a year, ask for your data, and open the file.

[[leave]]

## What you can do now

You can tell what each supplier has of yours, make its key smaller, look at a box before you open it, and act on the morning when it was they who were broken into. You know which letter to send first, which paper obliges, what a limit is, when the money comes back, and how to leave.

You will not make them perfect. What you can do is decide how much of your house falls if they do.

Write your five lines in the notebook. Then open the list of the programs that are connected to your own Google or GitHub account. You will find at least one that you do not remember: cut it. Next comes **What Is This Data Worth?**: we have spoken all the time of *your data*, and nobody has said yet which ones matter. (And the initials wait for you in **The Words of the Exam**.)
