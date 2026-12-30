## Vera has a folder

In the folder of the policies of Lantern there are fourteen documents. The last one to be opened was opened in 2023, by the person who printed it. Vera, the director, asks you: *does this paper do anything?*

A paper does not stop anybody. It does something else: it makes a thing happen **also on the day when the good person is on holiday**. If not, it is decoration.

In **Risk, Rules and Paper** you learned the words *risk*, *control* and *evidence*. Here you use them for what has no program: people, rules, money and changes.

First, four names that people mix. From the biggest to the smallest:

| Name | Says | Example | Who signs it |
|---|---|---|---|
| **Policy** | *what* we want, and why | Everybody comes in with a second step | the director |
| **Standard** | *how much*, exactly | The second step is an application or a key, never an SMS | whoever is responsible for security |
| **Procedure** | *how*, step by step | How to give a new person their key, in seven steps | the team that does it |
| **Guideline** | *advice* | How to choose a good name for a device | anybody who knows |

The first one changes every few years. The third one, every time that a button changes its place.

[[papers]]

## Which drawer is it in?

The mother of all is the **information security policy**: what Lantern protects, why, and who answers for it. The others hang from it:

| Paper | Who opens it, and why |
|---|---|
| **Acceptable use policy** (AUP) | Nina: *may I use this laptop for my photos?* |
| **Clean desk policy** | everybody, before going home: papers in the drawer, screen locked, no keys on the table. A visitor sees nothing |
| **Incident response policy** | Ada, at three in the morning: *may I switch off the shop?* It says **who is in charge**, what they may do without asking, and how soon they tell. The steps are in the *plan* |
| **Privacy policy** | Mia, the customer: *what do you do with my address?* It looks **outside**: which data, what for, how long |
| **Encryption standard** | Leo: *which one do I use?* It says AES with 256 bits for disks, TLS 1.2 or later, and never MD5 or SHA-1 for signatures |

Three more, for doors, permissions and strangers:

| Paper | What it says |
|---|---|
| **Physical security standard** | how much, for the building: the server room has a lock with a card, visitors sign and go with somebody, the videos are kept for 30 days |
| **Access control policy** | who may give a permission, that each one gets only what their job needs, that it is looked at twice a year, and that it ends on the last day. The system then does what this paper says |
| **Vulnerability disclosure policy** | for a stranger who finds a hole: where to write, what they may test, and how soon we answer. You know it from **From CVE to Decision** |

Other papers come from outside:

| | What it gives you | Example |
|---|---|---|
| **Implementation guide** | how to install **one product** safely, line by line | the guide of the maker, or a **STIG**, from the defence department of the United States |
| **Reference architecture** | a **model drawing** of a whole system, and you adapt it | the drawing of *a shop with a database*, by a cloud company |
| **RFC**, *request for comments* | the public text that says how a **protocol** or a part of the internet works | RFC 1918: the addresses that are only for inside, such as `10.0.0.0/8` |

[[drawer]]

## Every control has two surnames

Say *control*, and almost everybody thinks of a program. There are many more, and they are named in two ways. First, **of what it is made**:

- **Technical**: a machine does it. A firewall, the encryption of a disk.
- **Operational**: people do it, every day. The guard, a course.
- **Managerial**: it is decided. A policy, an analysis of the risks.
- **Physical**: you can touch it. A lock, a fence, a camera.

These are the names of Security+. CySA+ says *administrative* where Security+ says *managerial*. ISC2, in its CC, has only three: technical, physical and **administrative**. Policies, procedures and training are all administrative. There the guard is *physical*, and the course is *administrative*.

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

*Compensating* is the most useful in real life: *this machine cannot be updated, so it goes alone on a network*. And one thing can have two names: a camera frightens (deterrent) and sees (detective).

[[controls]]

## One wall is not enough

Every control fails one day. So you put several, of different kinds, one behind another. It is called **defense in depth**. Look at one false email on its way to the money of Lantern:

```
 false    ┌────────┐  ┌─────────┐  ┌────────┐  ┌─────────┐  ┌────────┐
 email ──►│ filter │─►│ Tom has │─►│ second │─►│ his     │─►│ a copy │─► harm
          │        │  │ done the│  │ step   │  │ account │  │ of last│
          │        │  │ course  │  │        │  │ can do  │  │ night  │
          │        │  │         │  │        │  │ little  │  │        │
          └────────┘  └─────────┘  └────────┘  └─────────┘  └────────┘
          technical   operational  technical   technical    technical
```

Each wall has a hole, and the harm arrives only when all the holes are in a line. But two locks that open with the same key are **one** layer.

## A Friday at six

Most of the days when a company stops, there is no attacker. Somebody changed something. **Change management** is the way of changing things without surprises. It begins with these questions:

1. **Why** do we change it?
2. **What does it touch?** What needs this to work?
3. **Who says yes?** The owner of the thing, and not the one who does it.
4. **When?** At an hour when it hurts little, and people know.
5. **How do we know** that it has gone well?
6. **How do we go back**, and until what time can we? This is the **backout plan**. It is written before, because at four in the morning nobody thinks well.

You will do one from beginning to end in **Before You Touch It**.

[[change]]

## The company of somebody else

Lantern has forty people and as many suppliers: the bank, the cloud, the program of the salaries, the one that waters the plants. Some have your data or your keys. You look at them **before you sign**, **in the contract** (what is not there does not exist), and **once a year**.

Three papers of a contract, to begin:

| Initials | What it is |
|---|---|
| **SOW** | one job: what, when, how much |
| **SLA** | how well it has to work, with a number, and what happens if it does not |
| **DPA** | what it may do with the personal data that you give it. In Europe it is compulsory (article 28 of the GDPR) |

The other initials, **MSA** (the general rules for all the jobs) among them, are in **Somebody Else's Keys**. There you will choose a supplier, sign and say goodbye.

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

The van of Lantern is worth 20,000 euros. In an accident half of it is lost, and there is one every five years: 20,000 × 0.5 = 10,000 each time, by 0.2, is **2,000 euros a year**. If somebody sells you something that avoids all the accidents for 3,000 euros a year, say no, and thank them.

[[ale]]

Be careful: this number looks exact, and it is born from two guesses. Use it to compare.

Two more words. The **risk appetite** is how much risk a company wants to take in order to earn. The **tolerance** is how far it lets it go before somebody has to act.

## Somebody comes to look

An **audit** compares what you say with what you do. It is not a pentest: they do not look for a way in. They ask for the evidence.

| | Who does it | What for |
|---|---|---|
| **internal** | somebody of the company who does not do that job | to find it before the others do |
| **external** | somebody from outside, without anything to gain | so that a customer believes it |

About SOC 2 there is a question in almost every interview. **Type I** says that, on one day, the controls were well designed. **Type II** says that they worked **during months**. A photo, and a film.

The evidence is a ticket, a record, a list with a date. If you have to make it for the auditor, the control did not exist.

[[audit]]

An audit comes once a year, and there are 364 days more. To look between two audits is **compliance monitoring**:

| How | How often | At Lantern |
|---|---|---|
| **automatic**: a program compares the machines with the rule | every night | *these two laptops have no encryption* |
| **by hand**: somebody takes five cases and looks | each month or each quarter | five people who left: were their accounts closed? |

What is found gets an owner and a date, as in an audit. The difference is that nobody has to be afraid of it: you find it first.

## A present, a bag of cash and a signature

An auditor also asks about rules that have nothing to do with computers:

| Rule | What it is against | How it looks at Lantern |
|---|---|---|
| **Anti-bribery** | buying a decision | A supplier sends Ada a ham the week before she chooses. There is a limit for presents, and a **register** where each one is written |
| **AML/CTF**, *anti-money laundering / counterterrorism financing* | making dirty money look clean, or paying for terror | Somebody buys 90 lamps through a new company, gives them back, and wants the money in **another** account |

Banks, jewellers and some others have duties by law: to **know the customer** (who are you, and whose is the money?), to watch for strange payments, and to **report** them to the authority, without telling the customer. In Spain it is the **SEPBLAC**.

And two words that sound the same:

- **Acknowledgement**: Nina signs *I have read this policy, and I accept it*.
- **Attestation**: somebody signs *I have checked it, and it is true*. In a SOC 2 report, an independent auditor signs.

And **compliance training** is the course that a rule obliges you to give: by job (cards, for who takes payments), each year, with a list of who finished. **Awareness** is different: it changes what people do every day.

## People are not the weakest link

You will often hear that they are. It is unfair: people open false emails because **opening emails is their job**. If one click destroys the company, the problem is what comes after the click.

A good programme is short and often, it speaks of the work of each one (accounts, about invoices; the warehouse, about the person with two coffees), and it makes it easy to **tell**.

Many companies send false emails of their own to practise. This is one company, in a year:

| | January | June | December |
|---|---|---|---|
| clicked | 24 % | 11 % | 9 % |
| told somebody | 4 % | 19 % | 46 % |
| time until the first one told | 3 h 10 min | 41 min | 6 min |

[[click]]

And never use a false email about a bonus, or about a dismissal. You win a click, and you lose the person who was going to tell you.

## Who learns what, and how

**When?** There are four moments:

| Training | When | Example |
|---|---|---|
| **Initial** (*onboarding*) | on the first day, *before* the account works | the AUP, the second step, and whom to call |
| **Ongoing** (*recurring*) | again and again, all the years | ten minutes each quarter, and a new false email |
| **Targeted** (*role-based*) | when a job has its own danger | accounts: the false invoice. Leo: writing safe code |
| **Corrective** | after a mistake, the same day | five minutes, and nobody is punished |

**How?** Each way is good for something:

| Way | Good for | Bad for |
|---|---|---|
| **One-to-many**: a talk, a webinar | the same news for everybody, today and cheap | attention: half of them are reading emails |
| **One-to-one** | directors, administrators, or who has failed three times | your time |
| **LMS**, *learning management system* | giving a course to each job, and **keeping who finished and when** | a doubt at this moment |
| **Self-service portal** | short answers, when each person needs them | who does not know that they need them |

Some companies give each person a **risk score**: it goes up with false emails opened, courses not done and a powerful account, and down when they tell. Use it to decide **whom to help first**. It is personal data: few people see it, and everybody knows that it exists.

And the directors get a **managerial report** each quarter: one page, about departments and not about people. *How many have finished, how many told us about the last false email, is it better than in spring, and what we need you to decide.*

[[course]]

## What to open your eyes to

**Situational awareness** is to notice what is around you: who came in behind you, who hears this call, who can see the screen.

| Where | What happens | What to do |
|---|---|---|
| **At home** (*remote* or *hybrid work*) | an old router, a son who wants to play | update the router and change its password, use the VPN, and nobody else on that laptop |
| **On a train** | the neighbour reads your screen and hears your call | a privacy filter, and call later |
| **On the floor of the car park** | a USB stick with *Salaries* on it | never plug it in: give it to Ada |
| **At the airport** | a cable that is not yours (some hide a small computer), a public USB charger | your own cable and your own plug |
| **On the phone**, and it is new | the voice of Vera asks for a payment, *now*. It can be a **deepfake** | hang up, and call the number that you already had |
| **On a poster** | a QR sticker over the real one | look at the address before you open it |
| **In a chat with an AI** | somebody pastes the list of customers | only the tool that the company has approved |

The last three change each year. They are the **emerging topics**: that is why a course is never finished.

## The day when Vera forgot her card

Tom is at the door, and does not know what to do: she is the director. Vera laughs, and signs the book of visitors like everybody else. **Security culture** is what people do when nobody is looking, and it is copied from above:

| A good sign | A bad sign |
|---|---|
| people tell their own mistakes | mistakes are found, late, by others |
| *no, I must check first* is a normal sentence, also to the boss | *it is for the director, do it* |

**Security leadership** is three things from the directors: they **give example**, they give **money**, and they give **time**. Without them, the policy says one thing and the day another, and people believe the day.

Why is it the work of everybody? Because Ada does not open the warehouse, and does not pay the invoices. Security is there so that Lantern can go on selling lamps.

## Whom do you owe it to?

A company has its **code of conduct**: how we behave here. Be honest, refuse big presents, say it if your cousin sells what we buy (a **conflict of interest**), and **report** what you see.

The one of ISC2 is a condition of its certificates: whoever breaks it can lose them. It begins with a **preamble**. In short: the safety of society, the duty to our *principals* (the ones we work for) and to each other ask us to behave well, **and to be seen to do it**. Then, four **canons**. In this order:

> 1. Protect society, the common good, necessary public trust and confidence, and the infrastructure.
> 2. Act honorably, honestly, justly, responsibly, and legally.
> 3. Provide diligent and competent service to principals.
> 4. Advance and protect the profession.

What if two of them pull in different directions? The rule that is taught is the order: **the first one wins**. So the one who pays you is third. And a member who sees another one break the code has to report it to ISC2.

[[canons]]

Two expressions of lawyers go with this, and they sound the same:

- **due diligence** is to **find out** before you decide: Vera asks for the papers of a supplier, and reads them.
- **due care** is to **do**, every day, what a sensible person would do: the updates are installed, the exits are checked.

*Diligence* looks, and *care* acts. After an incident, a judge asks for both: *did you know? And what did you do?*

## One page that does something

Choose one: the policy of the devices that people take home. **The Laptop in the Taxi** is about what happens without it.

A policy that works has: what it wants and why (two lines), whom it is for, **what has to be done** (five sentences that can be checked), what to do if you cannot, who looks after it, and when it is looked at again. If it needs a lawyer to be understood, nobody will do it.

[[page]]

## What you can do now

You can tell a policy from a procedure and find the right paper, call each control by its two surnames and put them in layers, put a price on a risk, choose a course for each person, look at the right number of a campaign, and say to whom you owe the truth first.

Write your five lines in the notebook. The certificate that asks for it first is Security+: in the page *Certifications* you can see which points you already have. Next comes **Before You Touch It**: a whole change, from the first question to the last paper.
