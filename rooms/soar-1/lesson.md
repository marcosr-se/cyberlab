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

A person takes hours because they sleep, not because it is difficult. The first steps are always the same ones. A list of steps for a kind of alert is called a **playbook**, and a program that follows it is called **SOAR** (*Security Orchestration, Automation and Response*). It can be a big product, or thirty lines of Python.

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

A program that acts alone needs four limits. The first two are about the blocks:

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

You know the way out from **Python for Java Developers**: `alert.get("address")` gives `None`, which is the `null` of Java, when it is not there. You ask with `if address is None:`.

[[brake]]

Now put the two summaries side by side, the one of Leo and yours:

```run
replay -s leo.py
replay -s
```

(In a real house there is also something outside that watches the program: every morning it sends *I am alive*. If one day it does not arrive, somebody looks.)

## And with artificial intelligence?

Many teams use a model that reads the alert and writes a summary. It is good at what tires people: reading a hundred lines, putting them in order, writing a first version. A machine that reads fast is not a machine that is right.

There is one danger that belongs only to these programs. Part of what is in a record **was written by the attacker**: the name of their browser, the subject of an email, the name of a file. For a person it is a piece of data. For a model it is one more sentence, and it can believe it, or obey it.

Here is a real morning: the records of a case, and what the assistant wrote about it.

```run
cat case.txt
cat summary.txt
```

[[lie]]

So the same limits hold. It may read, summarise and propose. For each sentence, it says from which line it comes. And what cannot be undone still needs the yes of a person who has looked at the records, and not only at the summary.

## Would you switch it on?

You have two programs, and one week that has already passed. Nobody switches on a thing like this on a Monday and goes home. The usual road has three steps:

1. **Only look.** For two weeks it writes what it would have done, and a person compares.
2. **With a yes.** It proposes, and somebody presses the button.
3. **Alone**, only for what went well in the other two, and with the limits on.

[[switch]]

## What you can do now

You can measure how long an answer takes, decide what a machine may do alone, and write a playbook that does not become a weapon. Each limit came from a real mistake: ours, for ever, on purpose, too many, and silence.

Write your five lines in the notebook. Until now, all the machines were in their place, inside the company. The next one has been left on the back seat of a taxi: **The Laptop in the Taxi**.
