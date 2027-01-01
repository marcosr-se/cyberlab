## The phone rings

This room has no machine. It is about everything that happens around the attack, and that nobody shows in films.

You have just started at Kettle, a small company that tests the security of other companies. The phone rings on 28 December. It is Vera, the director of Lantern Supplies, the shop that you know from **Not Your Invoice**:

> *We have repaired many things this year. I want somebody from outside to try to break the shop. Can you start tonight?*

The answer is **no**, and she will thank you for it. This is what is going to happen:

```
 28 December      4 January        11 to 15 January       22 January        February
 ───────────      ─────────        ────────────────       ──────────        ────────
 the first   ──►  a page with  ──► five nights of    ──►  the report   ──►  a second look
 call             two signatures   work                                     at the repairs
                       │
                       └── before this line, you do not touch anything
```

## Ask before you start

Iris, your boss, has done this for fifteen years. She talks to Vera for half an hour, and she says nothing about attacks. She only asks:

| She asks | Because |
|---|---|
| What are you worried about? | *is it safe?* has no answer. *Can a customer see the data of another one?* has one |
| What do you have, and who owns each part? | half of a shop usually belongs to other companies |
| What can never stop? | on some nights the shop sells, and on others it sleeps |
| Who knows that we are coming? | if nobody does, somebody will call the police at three in the morning, and they will be right |
| What do you do with a flaw when you have it? | if nobody has time to repair, the report goes into a drawer |

Vera says that she is worried about the customers and their invoices. That is already half of the job.

## One page

You know from **Rules of Engagement** that you need permission, in writing, for this machine and this kind of test. This is what it looks like when it is well done. It fits on one page, and you will need it in the whole room:

```
 PERMISSION TO TEST
 ──────────────────────────────────────────────────────────────────────────
 OWNER      Lantern Supplies
 TESTERS    Kettle: Iris and you. Nobody else
 QUESTION   Can a customer see or change what is not theirs?
 DATES      the nights of 11 to 15 January 2027, from 20:00 to 06:00 (Madrid)
 FROM       192.0.2.40, the address of Kettle

 IN         shop.lantern.example     198.51.100.10
            stock.lantern.example    198.51.100.11   (how many lamps are left)
 OUT        everything else. Two examples, which belong to other companies:
            mail.lantern.example     the company MailBoat
            pay.tallship.example     the company Tallship, the payments

 YES        looking for flaws, and proving each one with the accounts
            test1 and test2
 NO         stopping a service · writing to the people of Lantern or calling
            them with a trick · reading more data of real people than you
            need to prove a flaw

 CALL       until 22:00, Bruno (the shop) · all night, Carla (on duty)
 DATA       encrypted, only in two laptops, and deleted 30 days after the report
 THE END    report on 22 January · all that we leave behind is removed ·
            a second look at the repairs before 26 February

 SIGNED     Vera Soto, director of Lantern      Iris Vidal, Kettle
            4 January 2027                      4 January 2027
```

Look at how each line answers a question that somebody will ask one day, and probably on a bad day.

[[inout]]

## Who can say yes?

Only the owner. And one shop can have several owners:

```
 shop.lantern.example ──►  the program         Lantern          Vera signs
                           the machine         a hosting        their rules say if
                                               company          a customer may test it
 pay.tallship.example ──►  all of it           Tallship         only Tallship can say yes
```

A **hosting** company rents machines to others. The big ones publish their rules. Amazon, for example, lets its customers test their own things in a list of services without asking first. It never allows an attack that tries to stop a service, and for some other tests you need its approval. (Checked on 24 December 2026.)

There is one more trap. A cheap machine can have the websites of many companies at the same address:

```
                                    ┌── the shop of a customer   ◄── the page says yes
 one name ──► one address ──────────┼── a dentist                ◄── nobody has asked her
                                    └── a school                 ◄── nobody has asked them
```

So the page has names **and** addresses. And you check both again every night, because addresses move.

[[moved]]

## A bad permission

Not everybody works like Iris. Another team received this email, and started that same night:

```
 From:     Tom, marketing
 To:       the testers
 Subject:  Re: hacking :)

 Hi! Yes, go ahead with what we talked about. Do the website of Bluefin
 and whatever you find behind it, some day next week. Try not to break
 anything important. Send me the results when you have them. Thanks!
```

Everybody in this story is nice, and it can still end very badly.

[[gaps]]

## The days of a job

The page is signed. This is the whole job, with the days of this one. The numbers change each time, but the attack is usually the short part:

```
                                                              days
 1  AGREE     questions, one page, two signatures             █
 2  LOOK      what is there?                                  ██
 3  THINK     what could go wrong, and where do we start?     █
 4  SEARCH    go through the list, place by place             ███
 5  PROVE     is it real?   ◄── what they show in films       ▌
 6  GO ON     what could somebody do with it?                 ▌
 7  WRITE     the report, the meeting, the cleaning           ██
```

You know most of these boxes already:

- **Look** is `nmap` and reading the site with patience. If you miss a page here, you will not test it later.
- **Think** is **Thinking Before Coding**, with a program that already exists: a drawing, its borders, and a list of threats.
- **Search** is slow. You try the same small things in every place, and write down also what does **not** fail.
- **Prove** is one or two requests. You stop when it is clear. If the only proof can break what the page protects, you do not run it. You write the version and the reason, and say that it was not proved.
- **Go on** asks what the flaw opens. One invoice, or all of them? Only as far as the page allows.

Why so long before and after? Because nobody pays for *we got in*. They pay for *we looked at everything on this list, this is what we found, and this is how you repair it*.

[[order]]

## Red, blue and purple

What Vera has asked for is a **penetration test**: *which flaws are there?* Another company may ask Kettle something else: *if a real enemy came, would we notice?* That is a **red team**:

| | Penetration test | Red team |
|---|---|---|
| looks for | as many flaws as it can, place by place | **one** aim, such as reaching the invoices |
| works like | a patient inspector | a real enemy, with the habits of a group that exists |
| who knows it | the people who look after the shop | the director and one or two more |
| ends with | a list of flaws | also: what did the defenders see, and when? |

Both need a page with two signatures. And the ones on the other side have a name too:

- **Red** is the **offensive** side. It attacks, with permission.
- **Blue** is the **defensive** side: it builds, watches and answers. Carla is blue every day. In an exercise she does her normal work: reads the alerts, cuts off a computer, and writes down the hours.
- **Purple** is not a third group. It is red and blue at the same table: one does a step and says it aloud, the other one looks if an alert has rung, and they repair the rule and repeat it. When a test joins the two sides, the exam calls it **integrated**.

[[teams]]

And not every test needs somebody who attacks. From the cheapest to the most expensive:

| | What it looks at | When |
|---|---|---|
| **threat modeling** | a drawing, before there is any code: *what can go wrong here?* | when you design |
| **static analysis** (**SAST**) | the code, without running it | at each change |
| **vulnerability scan** | versions and settings, with a program | each week or each month |
| **dynamic analysis** (**DAST**) | the program while it works, from outside | in a copy, before it goes out |
| **penetration test** | what a person can really do with all that | once a year, or after a big change |

The first ones find a lot, soon and cheap. The last one finds what a program does not understand: that a voucher can be used twice.

## A test through the door

A server can also be reached on foot. A **physical** penetration test asks if a stranger could stand in front of it. Our page does not allow it, so it would need another one.

| What the tester tries | What it really tests |
|---|---|
| to walk in behind somebody who has a card (**tailgating**) | does anybody ask? |
| to say *I come to repair the printer* (a false technician) | does the reception call to check it? |
| the door of the warehouse, a card that a visitor did not give back | the locks, and the list of cards |
| to look for a network socket in an empty meeting room | could a stranger plug in? |

Nothing is broken, and nobody is pushed. To prove it, a photo or a sticker on the door of the servers is enough.

What makes the difference between a tester and a thief is a paper in the pocket, the **letter of authorization**: who you are, which buildings, which nights, what you may try, the signature, and **two** people who will answer the telephone at that hour. If the building belongs to somebody else, they have to say yes too.

[[guard]]

## Names that you will hear

Nobody invents this list alone. There are public guides, and a contract often says which one you follow:

| Name | Made by | What it is for |
|---|---|---|
| **PTES** | a group of professionals | the seven phases of a job, from the first call to the report |
| **OWASP WSTG** | OWASP, the same people as the Top 10 | how to test a **website**, piece by piece: the login, the cookies, the errors… The **Top 10** is another thing: a list of the worst risks, and not the steps to test them |
| **NIST SP 800-115** | the standards institute of the United States | how an organisation plans its tests and does them. It is from 2008, and nothing has taken its place |

The seven boxes of the drawing are the ones of PTES, with shorter names.

And if one day you want a certificate, look at what the exams really ask for:

| Exam | The time | The report |
|---|---|---|
| **CPTS**, of Hack The Box | ten days for everything, with the report inside | as if a customer had paid for it. A person reads it and decides |
| **OSCP**, of OffSec | 23 hours and 45 minutes, and then 24 hours for the report | every step with its command and its output, so that somebody else can repeat it, and pictures that prove it |

In both of them, you can get into the machines and still fail because of the writing. (Guides and exams checked on 24 December 2026.)

[[guide]]

## Notes while you work

Four days later you will not remember anything. So the notes are written **at the same moment**, and each one has the same pieces:

```
 bad     it works!!! voucher twice, hahaha


 good    2027-01-12 22:40Z    from 192.0.2.40    as test1        when, from where, as who
         two requests to /voucher at once, with the same code    what I did
         both say "20 euros more". Before: 40. After: 80         what happened
         picture 07                                              where the proof is
```

The command goes in too, complete, so that you can repeat it. And there are two rules that look boring until the day when you need them:

1. **Write also what does not work.** *I tried the five values of the list in /order, all of them give 400*. That is work, and the customer pays for it too.
2. **One clock.** You know from **What Happened Last Night** that it should be UTC. The `Z` at the end says it.

The notes are not only for the report. One morning Bruno will call: *somebody was on the shop at midnight. Was it you?* You must be able to answer in one minute.

[[clock]]

## Three in the morning

Something always goes wrong. A good team is not the one that never breaks anything. It is the one that has decided **before** what to do:

```
 something strange ──►  1. STOP     no more requests, from anybody
                        2. WRITE    the hour, and the last thing that you did
                        3. CALL     the person of the page, with your voice
                        4. WAIT     you go on when they say so
```

| What happens | What you want to do | What you do |
|---|---|---|
| a service stops | bring it back yourself | stop and call. It is not your machine, and you do not know what else is running |
| the address belongs to another company | *it is only one request* | stop and call |
| you see data of a real person | look for more, to be sure | one is enough. Do not copy it: note that you have seen it, and prove the flaw with your two accounts |
| you find a key for the service of another company | *one login, to see if it works* | do not use it. Call **today**: anybody else can find it too |

**With your voice** is important. Nobody reads an email at three. And if somebody bad is inside, they may be reading the email too.

[[night]]

[[call]]

## Somebody was here before you

It does not happen often, but it happens: you look for a way in, and you find that somebody has already used it.

From that minute, this is not a test. It is an **incident**: something bad that is really happening. The company needs other people and other rules. And your own requests are now mixed with those of the intruder in the same logs. If your notes are good, Lantern can take yours out. If they are bad, nobody will know who did what.

[[inside]]

## The last day

A tester is a guest. Before leaving, you put everything back in its place:

| | What you do |
|---|---|
| What you **created** | accounts, orders, files: remove them, or give Bruno the list |
| What somebody **opened** for you | a permission, a hole in the firewall: ask them to close it, and check it |
| What you **took** | pictures, answers, notes: deleted on the date of the page, and you say so in writing |
| What you **promised** | the second look, with a date |

The second look is the best day of all. You repeat your own steps, and they do not work any more.

[[clean]]

## What you can do now

You can say what has to be on the page before anybody types a command, and who can sign it. You know the shape of a real job, and what to do when it goes wrong. You can also tell a penetration test from a red team, and what a tester carries in the pocket.

Keep the page of this room in your notebook, with your five lines. Any small job, even the website of a friend, starts with one like it.

The five nights have ended, and on the table there is a folder full of notes. Next comes **Nobody Reads Your Exploit**: turning those notes into something that Vera reads and Bruno can use on Monday.
