## The plan was on the server that burned

In **The Worst Morning** you handled an incident, and everything went well. You were alone, you knew what to do, and nobody telephoned.

On a real morning, the first hour is lost in other things. *Is this an incident, or a problem? Who can switch off the shop? What is the number of the lawyer?* The answers are easy on a quiet Tuesday. So they are written on a quiet Tuesday.

Lantern has a plan. It was written in 2023, and nobody has opened it since then. Press **Start machine**:

```run
cd ~/plan
ls
cat rules.txt
```

An **incident response plan** has seven parts. If one is missing, you find out on the worst day:

| Part | The question that it answers |
|---|---|
| **scope** | for which machines, which offices, which data? |
| **levels** | how serious is it, and what starts with each level? |
| **authority** | who may stop the shop **without asking**? |
| **roles** | who does what, and who if that person is not there? |
| **contacts** | which number do I call? Also outside: the insurer, the police, the supplier |
| **communication** | who tells whom, when, and by which road? |
| **review** | who looks at this paper, and on which date? |

Print it. The copy in the computer may be behind the locked door.

## Is it an incident?

An alert is not an incident. Somebody has to say the sentence *this is an incident*, and it is called to **declare** it. It is not a feeling. The plan has the **criteria**:

| Level | When | What starts |
|---|---|---|
| **not declared** | it was stopped by itself, or nobody was harmed | a ticket, as always |
| **serious** | one machine or one account is really in the hands of somebody else | the lead is called, now |
| **total** | the shop is stopped, or data of customers have gone out | everybody of the list is called, and the clock of the law may begin |

Who declares it? Whoever is on duty may declare a *serious*, without asking. Only the lead or the director declares a *total*. And it is always allowed to **escalate** (to pass it up) too soon. Nobody gets angry about that. To pass it up too late is what costs money.

The level is not for ever. It follows **what you know now**. One test machine is a small thing. If two hours later the same program is on ten machines of the shop, raise the level at once, and start what the new level says. Do not open ten small incidents: they hide that it is one big one. And do not wait for the cause, because the level does not need it.

[[declare]]

## Somebody who answers

Look at the list of contacts, and at the people:

```run
column -s, -t people.csv
cat contacts.csv
```

These are the five roles that you know. In a bigger company, two more are cut out of them: the **scribe**, who writes down every hour and every decision, and does nothing else; and **public relations** (PR), who talks to the newspapers.

[[ghost]]

That is one hole. There are more. Read `rules.txt` once more, open the list with `nano contacts.csv`, and repair it.

[[contacts]]

## Who tells whom?

The **communication plan** is a table. With it, nobody has to think *do I have to call them?*:

| To whom | Who tells them | When | How |
|---|---|---|---|
| **our people** | communication | in the first hour, and then each three hours | a paper on the door, the telephone |
| **the lawyer** | the lead | as soon as it is declared, **before** anything is written to people outside | the telephone |
| **the authority** (data of people) | legal | 72 hours at most, from when we know it, unless there is probably no risk for those people. Then the reason is written down | the form of its website |
| **customers** | communication, with the text that legal has read | when we know what was touched | email, and the website |
| **newspapers** | PR, and **only** PR | when they ask, or before, if everybody will know | one text, approved |
| **the police** | who the plan names | soon, before the cleaning | in person, or by telephone |

Why is the lawyer so early? For three things. They know which clocks have begun. They say how the evidence is kept, so that a judge accepts it. And in some countries, what you write **for your lawyer** is protected: the other side cannot ask for it. An email to everybody with *I think that it was our fault* is not.

And one road is always closed: if somebody is inside, they read the email and the chat. The plan has another road, chosen before (**out-of-band**).

[[tell]]

## Practise when nothing burns

A plan that nobody has tried is a wish. There are several ways of trying it:

| | What happens | What it touches |
|---|---|---|
| **training** | each one learns their part | nothing |
| **tabletop** | around a table, somebody tells a story, and each one **says** what they would do | nothing |
| **simulation** | a false alarm, and people really **do** it: they call, they open, they write | the people, and not the shop |
| **purple team** | some attack for real, in an agreed way (*red*), and others watch if they see it (*blue*). They sit together and repair the rules the same day | the machines, with permission |

Begin with the cheap ones. A tabletop of one hour finds that nobody has the number of the lawyer. For that you do not need to pay a red team.

And **measure** it. Last month Lantern did a simulation. Somebody with a clock wrote it down:

```run
cat simulation.csv
```

[[slow]]

It does not matter who was slow. What matters is what they were waiting for: a permission, a number, a password. That goes into the plan.

[[practice]]

## May it come back?

A machine that was apart, in **isolation**, wants to come back to work. People press: *it looks fine*. The plan has five conditions, and a machine needs **all** of them:

1. It is **clean**. Better: it was installed again from zero.
2. The hole that they came through is closed (**patched**).
3. The **passwords** and keys that lived in it are changed.
4. It is **watched**: for some weeks, somebody looks at it every day.
5. Somebody **signs**: the owner of the machine, and not the one who cleaned it.

If several machines are ready, which one goes **first**? Not the one that earns the most, but the one that the others need. Draw it with arrows:

```
 directory (who may log in?)  ──►  database  ──►  shop
```

The shop without its database only shows errors, and without the directory nobody can log in. This order belongs in the plan, before the bad day.

```run
column -s, -t machines.csv
```

[[release]]

## What was the cause?

In **The Worst Morning** you asked *why?* five times. When you write it, three words must not be mixed:

| | What it is | In a fire |
|---|---|---|
| **symptom** | what somebody saw | the smoke |
| **contributing factor** | it made it easier, or worse, or harder to understand later. Without it, there would have been a fire too | the door was open, and there was wind |
| **root cause** | if you repair this, it does not happen again | an old cable that nobody looks at |

[[root]]

## Two papers at the end

When everything is over, there are two different readers:

- The **after action report** is for the ones who will do it next time. It is long: the timeline, what worked, what did not, and each change with its owner and its date. It says *the lead was called at 09:52, because the number was old*.
- The **executive summary** is for the directors. It is half a page: what happened, what it cost, if it is over, and **what they have to decide**.

[[after]]

Now the most difficult text, because it is short. A journalist has written. PR has gone home, and Vera asks you for a first version. Four rules: only what you **know**, no *it was only*, nobody to blame, and when there will be more.

[[press]]

## What you can do now

You can say when a problem is an incident, repair a list of contacts, tell each person at the right moment and by a road that nobody else hears, practise without breaking anything, decide if a machine may come back, and write for two different readers.

Write your five lines in the notebook. Then do one small thing for yourself: write on paper the number of your bank for blocking the cards. You will need it on the day when you have lost the telephone.
