## Wait before you touch anything

Until now, the attack had finished when you arrived. Today it is still there: while you read this, a program that nobody knows is running on the server.

The first thing you will want to do is to delete it. **Wait.** Responding well has an order, and people learnt it by making mistakes:

```
 1 PREPARE   2 IDENTIFY    3 CONTAIN     4 CLEAN       5 RECOVER    6 LEARN
             what is it?   it must not   take it all   back to      so that it does
             how did it    get worse     out           work         not happen again
             get in?
```

| If you skip… | What happens |
|---|---|
| identify | you close one door, and there were three |
| contain | they see you cleaning, and they hurry |
| clean (its official name is *eradication*) | they come back tomorrow |
| learn | they come back next year |

Press **Start machine**. Today you are `root`: be careful. Read what Ada has left for you:

```run
cat ~/README.txt
```

## Identify: how did they get in?

`/var/log/auth.log` looks like the one in **What Happened Last Night**, with another way of writing the date.

There is one new thing. With SSH, a person can log in without a password, with a pair of keys like the ones in **Hashes, Keys and Certificates**. The server keeps the public key, and the person keeps the private one:

| The log says | How they logged in |
|---|---|
| `Accepted password for …` | with a password |
| `Accepted publickey for …` | with a key. The end of the line has the name of the key |

[[entry]]

[[when]]

## Identify: what did they leave?

The same file says what they did next, because `sudo` writes it all down. What comes after `COMMAND=` is what they typed:

```run
grep sudo: /var/log/auth.log
```

Write that list in your notebook. You will cross things out later.

One thing is not on it, because it did not need `sudo`: the program that is running now.

```run
ps aux | grep /var/tmp
```

You will see that folder in more than one line. The last one is your own `grep`, and `flock` and `bash` are normal programs of Linux. The strange thing is the **file** that they are running.

Now say how serious it is. Ask **who has logged in here since they came in**. If it was an account that rules all the computers (a *domain administrator*), the whole company may be in danger.

Do not upload the file to a public website to ask what it is. Others may get it, and the attacker may learn that you have found them. Search for its **hash** first.

## Keep the evidence

You are going to change the machine. Before that, save what you will need later to understand it. Remember **What the Disk Knows**: a copy, and its hash.

You have everything for this since **First Shell**: `mkdir` makes the folder, `cp` copies, and `>` saves in a file what a command prints. And `sha256sum` accepts several files at once.

[[evidence]]

## Contain: close the door

To contain is to stop it from getting worse, **quickly**, even if it is not elegant: to lock an account, to block an address, to disconnect a machine from the network. It is what you do in the first ten minutes.

And if you do not know which machines are infected? Make the company's DNS answer the attacker's name with an address of yours. The program cannot reach its owner, and each machine that asks is written down. This is a **DNS sinkhole**.

`passwd` changes the password of an account. With `-l` (*lock*), it locks it:

```
passwd -l NAME
```

It answers that something has *changed*: that is the lock. Nobody can log in with that password any more. The account is still there, and its programs go on working.

[[contain]]

## Clean: what would bring them back?

If you leave one thing behind, everything else was for nothing. So look at each thing on your list before you delete it.

**The scheduled task.** Each file in `/etc/cron.d` has tasks for `cron`, the clock of Linux:

```run
cat /etc/cron.d/clean-cache
```

```
* * * * *     printer-svc     flock -n …/lock …/helper
└──────┘      └─────────┘     └──────────────────────┘
every minute  as this user    the command
```

`flock -n` starts the program only if it is not running already. So think: what happens if you stop the program, and this task is still there?

**The keys.** This file has one line for each key that can log in as `root`. The end of the line says whose it is:

```run
cat /root/.ssh/authorized_keys
```

## Clean: take it all out

If it comes back on many computers at each login, look at what they share: a **login script** in a common folder. Repair that first. If they had full control for days, install again from a **trusted image**, one made where they could not write.

| Command | What it does |
|---|---|
| `userdel -r NAME` | deletes an account and its folder |
| `pkill -f TEXT` | stops the programs that have that text in their command |
| `rm -r FOLDER` | deletes a folder and everything inside it |

`userdel` may say *mail spool … not found*. It only means that the account had no mail.

For one file, you have the `rm` of **First Shell**. To take one line out of a file, open it with `nano`, go to that line and press **Control+K**.

[[clean]]

Wait for a minute and look again with `ps`. If the program is back, you have missed something.

## Recover: the right copy

A **backup** is only useful if it is from before the problem. If the attacker had been there for a month, the backups of that month have the attacker inside. If you are not sure of the date, restore in a **separate network**, and look there before you connect anything.

`diff` compares two files, and prints only the lines that are different. Try it with the first two nights:

```run
ls /srv/backup
diff /srv/backup/2026-12-18/App.java /srv/backup/2026-12-19/App.java
```

`<` is a line of the first file, and `>` is a line of the second. That night only the price changed: a normal day.

Attackers like to add a line to a page. In HTML, `<script src="…">` brings a program from that address and runs it in the browser of every visitor.

[[backup]]

`restart-site` compiles the website and starts it again. To see the result, press **Open the website**, or ask for the page with `curl http://localhost/pay`. (`localhost` is this same machine.)

*It works* is not *it is clean*. Try the hole again, and look for the same signs on the **other** machines.

[[recover]]

## Learn: tell it

The page for paying had a program that did not belong to you. That is not only a technical problem: there are people whose data may have been stolen.

In Europe, the **GDPR** obliges the company to tell the data protection authority within **72 hours** of knowing about it, unless it is unlikely to be a risk for people. If the risk is high, it also has to tell the people affected.

This is not decided by the technician. But the clock starts when you say *I have found something*, so say it soon.

[[hours]]

[[report]]

## Meanwhile: who has to know?

You had a machine and some silence. On a real morning, fifty people are asking. Nina cannot charge a customer, and Tom is about to write *we have been hacked* on the page of the shop.

So the company sends a short message to its own people: an **internal advisory**. It is not the report, and it is not for the newspapers.

| It says | It never says |
|---|---|
| what does not work, and since when | how they got in, or whose password it was |
| what to do now, and what **not** to do | what somebody supposes |
| whom to call with something strange, and who talks to people outside | data of customers |
| when the next message comes | *everything is fine*, if you do not know it |

And by which channel? If they are inside, they may be reading the email. Use another way, which you chose before: the telephone, a paper on the door, a chat in another place. The name of this is **out-of-band** communication.

[[advisory]]

The people outside get another text, the **external advisory**: customers, partners and, if they ask, the press. It is longer in some things and shorter in others:

| It says | It never says |
|---|---|
| what happened and when, in simple words | *we take your security very seriously*, and nothing more |
| **which data of theirs** were touched, and which were not | a number that you have not checked |
| what they have to do now: change a password, look at their bank | technical details that help another thief |
| what you have done, and where they can ask | whose fault it was |

The lawyer reads it before it goes out, and only one person sends it. And your own people hear it first: nobody should learn it from the newspaper.

## The police, and the people who ask for money

An intrusion is a crime, so there is one more call: to **law enforcement**, the police. In Spain, that is the Policía Nacional or the Guardia Civil. In the United States, the FBI.

| | |
|---|---|
| **Who calls?** | the person that the plan names, usually the director or the lawyer. Not each one on their own |
| **When?** | soon, and better before you clean. They can ask you to keep something |
| **What do they need?** | the hours in UTC, the addresses, copies with their hashes and the list of who has had them |
| **What do they not do?** | repair your server, or tell the data protection authority for you. That is another call |

(In Spain, INCIBE also helps, free, on the telephone number 017.)

Now imagine a worse morning: ransomware has locked the files, and a note asks for money. To talk with them is called **ransom negotiation**:

- **Who decides:** Vera, the director, with the lawyer. Nobody answers the note alone. If somebody talks, it is a specialist, and sometimes only to win time.
- **The insurer** hears it early. The contract may say which specialist to use, and may not pay for another one.
- **It can be illegal.** Some of these groups are on the **sanctions** lists of the European Union or the United States, and it is forbidden to send them money.
- **There is no guarantee.** The key may not come, or not work, and they still have their copy. The police and the FBI advise you not to pay.
- **First,** look at your backups, and at `nomoreransom.org`, a project with Europol that gives some keys away.

[[ransom]]

## The meeting of the next week

A week later, everybody who was there sits down for an hour. What comes out of it is the **post-incident report** (**PIR**, also *post-incident review*). Your report of the first day said what was known. This one has five parts:

1. **the timeline**: each hour, from the first sign to the last repair
2. **the damage**: data, hours, money
3. **the root cause**
4. **what went well, and what went badly**, without looking for somebody to blame
5. **what changes**: each thing with a name and a date

The third one needs work. A **symptom** is what you saw. The **root cause** is what, if you repair it, stops it from happening again. **Root cause analysis** has an old trick, the **five whys**. This is an outage of last spring:

```
 the shop stopped              why?  the disk was full
 the disk was full             why?  the logs had grown for a year
 the logs had grown            why?  nobody deletes the old ones
 nobody deletes them           why?  this server was made by hand, without the usual settings
 it was made by hand           why?  there is no list of what a new server needs   ◄── repair this
```

If you only empty the disk, you have repaired the symptom, and you will be back in a year. It does not have to be five. Stop when the answer is something that the company can change. If your answer is *because Tom made a mistake*, ask once more: why could one mistake do that?

## Prepare: before the next morning

The first box of the drawing was *prepare*, and we jumped over it. It is a document, the **Incident Response Plan** (IRP). Print it: on the bad day, the server where it lives may be the one that is locked. It says what counts as an incident and how serious it is, the six steps, whom to tell, and who does what:

| Role | At Lantern | What they do | How they train |
|---|---|---|---|
| **incident lead** | Ada | decides the next step, keeps the list and the clock. Does not type commands | leads an invented case |
| **technical** | Leo, you | evidence, contain, clean | in a lab, like today |
| **communication** | Tom | one voice, inside and outside | writes the messages before they are needed |
| **legal** | the lawyer | the 72 hours, the police, the contracts | goes through an old case |
| **management** | Vera | money, closing the shop, the ransom | decides around a table, knowing very little |

Each role has a second person, because the first one will be on holiday. And **training** goes before the test: first each one learns their part, every year, and then a **drill**, an invented incident, shows if the plan works. Everybody else learns one thing: whom to call.

The plan also has rules for **handling data**. The evidence is full of data of real people:

1. Only the people of the case see it, and there is a list of them.
2. It is kept encrypted, apart, and it never travels by a private email or a public website.
3. You copy only what you need.
4. It is deleted on a date, unless the lawyer says *keep it*.

[[roles]]

## What you can do now

You have handled an incident from the beginning to the end: you kept the evidence, closed the ways in, cleaned up in the right order, recovered from the right copy, and explained it. And you know who else has a part on that morning, and what has to be written before it.

Your report is one of the best pages that you can have in a portfolio. Save it, and write your five lines in the notebook. After this comes **Who Is Out There**: who they are, and who will be next.
