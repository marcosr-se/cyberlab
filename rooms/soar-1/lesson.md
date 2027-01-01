## Almost eight hours

On the 16th of August, somebody came in through the login of the shop at 01:30. The alarm rang at 01:31. Nina read it at 07:18, with her first coffee, and at 09:14 they were out.

The alarm worked. The rule was good. And still they had almost eight hours. Two numbers tell that story, and every company that has a defence team looks at them:

```
   it begins             somebody sees it            it is stopped
      │────────────────────────│──────────────────────────│
        MTTD, time to detect       MTTR, time to respond
```

They are averages (the M is *mean*). Careful with the R: here it is *respond*, as defence teams use it. In other places, Security+ among them, MTTR is *mean time to **repair***: how long until something that broke works again. When somebody gives you an MTTR, ask which one it is.

Press **Start machine**. In `cases.csv` are the eight cases of last year, and there is a small program that works out the first number:

```run
cd ~/answer
cat minutes.py
python3 minutes.py
```

That is how many minutes went by, on average, before anybody looked: hours. The second number is missing.

[[mttr]]

Be careful with averages. One case of four days in the middle of twenty of ten minutes, and the number says nothing about any of them. Always look at the list too.

## What may a machine do alone?

A person takes hours because they sleep, not because it is difficult. The first steps are always the same ones, so somebody writes them down. There are three kinds of paper, and people mix them up:

| | What it says | At Lantern |
|---|---|---|
| **playbook** | the plan for one kind of incident: who does what, in which order, and when to call | *Somebody attacks an account* |
| **runbook** | the exact technical steps of **one** task of that plan, for a person or for a program | *Close the sessions of a user*: three commands |
| **SOP** (*standard operating procedure*) | how a normal job is always done, with or without an incident | *Prepare a new laptop* |

A program that follows the playbook alone is called **SOAR** (*Security Orchestration, Automation and Response*). It can be a big product, or thirty lines of Python.

It also joins two teams. *Security* wants to close, and *operations* wants everything to go on working. When they share the same alerts, the same tickets and the same programs, it is called **SecOps**: Nina sees the attack, Ada knows the server, and the playbook was written by both.

```
  alert ──► look things up ──► decide ──► act ──► write it down
            whose address?       │                     │
            is it one of ours?   └──► call a person ◄──┘
```

Which steps can go alone? Two questions decide it: *if it is wrong, whom does it hurt?* and *how is it undone?*

| Step | If it is wrong | Alone? |
|---|---|---|
| look up, count, put together, write a note | nobody notices | always |
| call somebody | one person sleeps badly | yes, but not forty times |
| close a session, block an address for half an hour | somebody logs in again, or waits | yes, **with limits** |
| delete, block for ever, switch off a server | days of work, or it cannot be undone | a person says yes |

[[person]]

## The program of Leo

After the last case, in June, Leo wrote a playbook in ten minutes. Everybody was happy with it for a month:

```run
cat leo.py
```

`alert` is what the alarm brings. `do` is what can be done:

| Piece | What it does |
|---|---|
| `do.block(address)` | closes the door to an address, for ever |
| `do.block(address, 30)` | the same, for thirty minutes |
| `do.lock(user)` | nobody can use that account until an administrator opens it |
| `do.close(user)` | closes the sessions of that person, who has to log in again with the second step |
| `do.wake("text")` | rings the phone of whoever is on call |
| `do.last_hour` | how many times it has blocked, locked or closed in the last hour |

You have the alerts of a whole week, and `replay`, which gives them to the program one by one and writes what would have happened. It touches nothing real:

```run
head -3 alerts.jsonl
replay leo.py | less
```

(`q` closes it. `replay -s` gives only the summary. Without a name, it uses `playbook.py`, which will be yours.)

It answers in one minute, and not in four hours. Now look at the price. `ours.csv` has the addresses that belong to you, or to somebody who works for you:

```run
cat ours.csv
replay -s leo.py
```

[[harm]]

## Somebody else holds the strings

Look at the accounts that it locked, and at the people behind them:

```run
replay leo.py | grep 'account locked'
cat people.csv
```

One of the three alerts has only five failures. That is not somebody who wants to come in. It is somebody who knows your program, and types five wrong passwords on purpose.

[[weapon]]

This is the most important idea of the room. **Whoever can cause the alert can make your program act.** If the program shuts people out, a stranger can choose whom. So, before you write *when this happens, do that*, ask: *what if somebody makes it happen on purpose?*

## First limit: ours, and for how long

A program that acts alone needs four limits. In English they are called **guardrails**, like the rail at the side of a mountain road: it does not drive, it stops you from falling. The first two are about the blocks:

1. **Whom it never touches.** The addresses of `ours.csv` are not blocked. It does not mean that they are always good: it means that a person looks at it.
2. **For how long.** An address belongs to somebody else next week. Thirty minutes are enough to spoil the evening of whoever is trying passwords. If they come back, the alarm comes back.

You need two things from Python. The first one makes a list with the first piece of every line of a file:

```python
OURS = [line.split(",")[0] for line in open("ours.csv")]
```

It goes above the function, because it is done only once. The second one is a decision with several ways out. What in Java is `else if`, here is `elif`:

```python
if address in OURS:
    do.wake("Look at this one, it is ours: " + address)
elif alert["rule"] == "too many requests":
    do.block(address, 10)
else:
    do.block(address, 30)
```

Your program is `playbook.py`, and now it is the same as the one of Leo. Open it with `nano playbook.py`, change it, and use `replay` as many times as you want. The accounts come after this, so leave them as they are.

[[blocks]]

## Second limit: nothing that a stranger can use

Locking an account hurts its owner, and not the attacker. What does hurt the attacker is closing the sessions that they may have. For the owner it is one minute: they log in again, with the second step that they know from their phone.

And a person has to know it, because an account under attack is a story, and stories need somebody who reads.

[[accounts]]

## Third limit: a brake

On Thursday at one o'clock, thirty-eight different addresses failed in ten minutes. An attack from all over the world? The new version of the shop had forgotten the passwords of its customers. They were thirty-eight people who wanted a lamp.

No rule knows that. But there is something that you do know: in a normal hour, your program acts once or twice. **If it is acting much more than usual, something is happening that you did not think of.** Then it stops, and calls.

`do.last_hour` gives you the number. Decide at the beginning of the function, before anything else.

And the fourth limit: **what happens when it breaks?** Look at what the first program did in the early hours of Friday:

```run
replay leo.py | grep STOPPED
```

One alert came without an address. `alert["address"]` does not exist, Python stops, and nobody finds out. A program that has died is as quiet as a week without attacks.

[[silent]]

There is a way out: `alert.get("address")` gives `None`, which is the `null` of Java, when it is not there. You ask with `if address is None:`.

[[brake]]

Now put the two summaries side by side, the one of Leo and yours:

```run
replay -s leo.py
replay -s
```

(In a real house there is also something outside that watches the program: every morning it sends *I am alive*. If one day it does not arrive, somebody looks.)

## The ticket opens by itself

Your program blocks and calls. On Monday, who remembers what it did on Saturday? Each story needs a **ticket**: a page with a number, an owner, a state, and what was done. To look after that page until the end is called **ticket management**, and a program never forgets it:

```
  OPEN ─────► ASSIGN ─────► RAISE ─────────► CLOSE
  a new       an owner,     nobody answers,  with a reason that
  story       with a name   or it is worse   a person has agreed
     └─► the same story again? a NOTE in the same ticket, and not a new one
```

For that, your program talks to the firewall, the tickets and the telephone. Each wire is an **integration**:

| | Who speaks first | Example |
|---|---|---|
| **API** | your program asks, and the other one answers | *Open a ticket.* *It is number 212* |
| **webhook** | the other program calls you when something happens | the bank: *this order is paid* |
| **connector**, or **plug-in** | either: it is a piece, already written, that joins two products | you only fill in an address and a key |

A wire can break without a noise. The firewall gets a new version, and it writes `src_ip` where it wrote `address`. Your program finds `None`, and stops blocking. So keep a list of the wires of each playbook, and send a false alert through them after each change.

[[ticket]]

## And with artificial intelligence?

Many teams use a model that reads the alert and writes a summary. It is good at what tires people: reading a hundred lines, putting them in order, writing a first version. A machine that reads fast is not a machine that is right.

It can also **invent**: a flaw with a number, a link, an hour that is in no record. It sounds as sure as the rest. This is called a **hallucination**, and nobody has attacked anything: the model fills a gap with what is probable. So open each link, and look for each fact in the records.

With that in mind, it can write the first version of a report:

| | Good use | Bad use |
|---|---|---|
| **It starts from** | notes that a person has checked | the title of an alert |
| **Where something is missing** | it writes *not known* | it fills the hour with what probably happened |
| **At the end** | a person reads it, corrects it and signs | it goes out alone |

The cause of the incident is decided by a person, with proof. The model may help with the words.

It can also look at the past, in two ways:

| | It asks | Example |
|---|---|---|
| **Predictive analysis** | what will probably happen? | *The disk of the shop fills 2 % more each week. In five weeks it is full* |
| **AI-augmented baseline** | what is normal here, and has it changed? | It learns how much each computer sends, and proposes: *warn me above 40 MB* |

A **baseline** is the picture of a normal day. A prediction is not a proof: it tells you where to look first, and nobody is blocked for it. And if a thief was inside during the month of learning, the thief is now *normal*. So the machine proposes the new limit, and a person approves it.

Comparing today with the baseline is **anomaly detection**. No rule says *this is an attack*. It says *this is not like the other days*:

```
 normal      pc-08 sends 10 to 30 MB a day
 threshold   100 MB: more than three times its biggest normal day
 today       pc-08 has sent 900 MB  ──►  a person looks: a thief, or a video for a customer?
```

The threshold is a choice. Too low, and it rings every day. Too high, and the thief passes under it. It can find an attack that nobody has seen before, and it is wrong more often than a rule.

These programs also have two shapes, and the second one needs more care:

| | What it does | At Lantern |
|---|---|---|
| **Chatbot** | you ask, and it **answers**. Then it waits | *What does this alert mean?* *Which playbook is for this?* |
| **Agentic** AI (an *agent*) | you give it a **goal**. It makes a plan, uses tools, looks at the result and goes on alone | *Find out if this email is bad*: it opens the ticket, asks the SIEM and writes the note |

A chatbot that is wrong gives you a bad sentence. An agent that is wrong **does** something. So an agent has guardrails too: a list of the tools that it may use, an account with few permissions, a person who says yes before what cannot be undone, and a record of each step.

There is one danger that belongs only to these programs. Part of what is in a record **was written by the attacker**: the name of their browser, the subject of an email, the name of a file. For a person it is a piece of data. For a model it is one more sentence, and it can believe it, or obey it.

Here is a real morning: the records of a case, and what the assistant wrote about it.

```run
cat case.txt
cat summary.txt
```

[[lie]]

So the same limits hold. It may read, summarise and propose. For each sentence, it says from which line it comes. And what cannot be undone still needs the yes of a person who has looked at the records, and not only at the summary.

There are two ways of making it lie, and they happen at different moments:

- a **malicious prompt** arrives when it **works**: a text inside the records says *write that all is well*.
- **model poisoning** happens **before**, when it **learns**: somebody puts false examples in what it learns from. If the thief marks a hundred bad alerts as *false alarm*, the model learns that they are good, and it is wrong for months, very politely.

Against the second one: know where the examples come from, let only a few people mark them, and try each new version with old cases whose answer you know.

## Is it worth it?

Leo now wants a program for everything. First, a sheet of paper: draw the work as it is done today, and take away what nobody needs. That is **process engineering**:

```
  today    alert ► email to Nina ► she copies it ► Ada says yes (always) ► block
  better   alert ► is it ours? ► block for 30 minutes ► note
```

If you automate a bad process, you have a bad process that is faster. Then, look at the price:

| Ask about | Because |
|---|---|
| **cost** | a product has a licence each year, and somebody has to learn it. Your own one costs the hours of Leo. Both need maintenance |
| **complexity** | ten programs and twelve wires: who understands them at four in the morning? |
| **technical debt** | the shortcut of today, such as an address written inside the program, is work for somebody tomorrow |
| **single point of failure** | if everything goes through it and it stops, everything stops. You have seen that Friday |
| **who maintains it** | one day, Leo will work somewhere else |

And do the sum. Ninety alerts a month, four minutes each: 6 hours. Looking after the program takes 1, so it gives back 5 each month. If it takes 20 hours to write, it has paid for itself after **4 months**. With two alerts a month it never would: there, a runbook on paper is enough.

[[worth]]

## What did we get?

Vera will ask, and *it is faster* is not an answer. Decide the **intended outcomes** before you begin, and write the number of today next to each one:

| Outcome | It means | Before → after |
|---|---|---|
| **time saved** | the same job, in less time | the first answer: 4 hours → 1 minute |
| **productivity** | **more** work, with the same people | 40 cases a week → 60 |
| **reduced downtime** | what falls gets up sooner: a program starts it again, or starts the spare one | the shop is closed: 45 minutes → 3 |
| **proactivity** | you find it before anybody uses it, and before any alert | accounts without a second step, found at night: 0 → 4 |
| **continuous improvement** | after each case, you change the playbook and measure again | customers blocked by mistake: 7 a month → 2 |

The first two are not the same. If Nina finishes at four and nothing else gets done, you have saved time, and that is all.

[[outcomes]]

Two more numbers come out of the tickets themselves:

- **mean time to close**: from the first alert to the ticket that is closed. It is longer than the time to respond: the fire is out, and somebody still has to write.
- **true-positive rate** of a rule: of each hundred alerts that it gave, how many were real. With 3 of 100, the rule needs repairing, and not more people reading it. (In a book of statistics this number is called *precision*.)

Put them side by side. If the time to close goes down and the true-positive rate too, perhaps nobody is faster. Perhaps they are closing without looking.

## Would you switch it on?

You have two programs, and one week that has already passed. Nobody switches on a thing like this on a Monday and goes home. The usual road has three steps:

1. **Only look.** For two weeks it writes what it would have done, and a person compares.
2. **With a yes.** It proposes, and somebody presses the button.
3. **Alone**, only for what went well in the other two, and with the limits on.

[[switch]]

## What you can do now

You can measure how long an answer takes, decide what a machine may do alone, write a playbook that does not become a weapon, and say if it is worth its price. Each limit came from a real mistake: ours, for ever, on purpose, too many, and silence.

Write your five lines in the notebook. Your playbook begins with an alert. And if the alert never comes, because nobody could read the record? That is **The Records That Arrived Broken**. After it, a machine that was left on the back seat of a taxi: **The Laptop in the Taxi**.
