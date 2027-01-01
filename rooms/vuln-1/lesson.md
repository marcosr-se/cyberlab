## Too many problems, not enough time

A **vulnerability scanner** is a program that visits every machine of a company. It makes a list of the programs that are old and have a known flaw. The list is always long, and nobody has time for all of it:

```
 200 findings ──► ? ──► the 5 that you repair today
                  ▲
                  └── this room
```

Anybody can run a scanner. The work is to **choose**, and to be able to explain why.

Press **Start machine**. You are on `target`, one of the machines of Lantern, and the scan of last night is in a folder:

```run
cd ~/scan
ls
cat README.txt
```

In this room the scanner, the packages and the flaws are invented. The way of deciding is the real one.

## The name of a flaw

A **package** is a program that is ready to install, with its version. When somebody finds a flaw in one, three texts help you:

| Name | What it is | Example |
|---|---|---|
| **CVE** | the number of **one** flaw, in one program. Everybody in the world uses the same number | `CVE-2021-44228`, in a library of Java called Log4j |
| **CWE** | a **kind** of mistake, which appears in many programs | `CWE-798`, a password written inside the program |
| **Advisory** | what the authors say about a flaw: which versions have it, and what to do | *Update to version 2.2* |

It is like cars: a CVE is the number plate of one car, and a CWE is the model.

Here the numbers start with `LAB-`, and not with `CVE-`, so that nobody mixes them up with real ones.

Look at the list. The first line has the names of the columns, as in the CSV files of **Windows for Linux People**:

```run
head -5 findings.csv
wc -l findings.csv
cat assets.csv
```

`assets.csv` says what each machine does, and if the internet can reach it. No scanner knows that. Somebody who works there has to write it.

## Four words for one window

People mix up four words, also in meetings. Take the office of Lantern, with a window that does not close:

| Word | It is | In the office | In a computer |
|---|---|---|---|
| **Vulnerability** | a weak point. It is **yours** | the window does not close | a program with a flaw |
| **Threat** | who or what could do harm. It is **outside** of the flaw, and you do not control it | a thief in the street. Also the rain | a criminal group. Also a fire, or a tired colleague |
| **Exploit** | the way of using the flaw: a tool or a trick | a ladder of the right size | a small program made for that flaw |
| **Risk** | how likely the harm is, and how much it would cost | *this month somebody may take the laptops* | *this month somebody may take the orders* |

They fit in one sentence: a **threat** uses an **exploit** against a **vulnerability**, and the **risk** is what you may lose.

It tells you what you can do. You cannot remove the thief. You can repair the window. If you cannot, you move the laptops: the vulnerability is the same, and the risk is smaller.

[[words]]

## CVSS: how bad could it be?

**CVSS** is a mark from 0 to 10. It comes from questions such as: *can it be done through the network? Is an account needed? What is lost?*

| CVSS | It is called |
|---|---|
| 0.1 to 3.9 | Low |
| 4.0 to 6.9 | Medium |
| 7.0 to 8.9 | High |
| 9.0 to 10.0 | Critical |

The current version of CVSS is 4.0. You will still see many marks made with version 3.1.

The mark is about the **flaw**, and it does not know anything about **your** machine. That is the difference between two words:

- **Severity**: how bad it could be. That is what CVSS measures.
- **Risk**, from the table above: how likely it is to happen to you, and what you would lose.

A broken window on the tenth floor is severe. The open door in the street is the risk.

To sort a CSV file, tell `sort` which column you want:

```
sort   -t','   -k7   -nr   findings.csv
        │       │     └─ by number, the biggest first
        │       └─────── by column 7
        └─────────────── a comma separates the columns
```

This one sorts by the last column. You will see in a moment what it is:

```run
sort -t',' -k7 -nr findings.csv | head -5
```

`sort` puts all the lines in order. To keep only **some**, `awk` can ask about a column: with `-F,` the words are cut at the commas, `$5=="yes"` is a question, `&&` is *and*, and `||` is *or*, as in Java.

[[highest]]

[[why]]

## Is somebody using it?

Tens of thousands of flaws are published every year. Attackers use only a few of them. Two sources say which ones:

| Name | What it says | Who makes it |
|---|---|---|
| **EPSS** | how **likely** it is that somebody uses the flaw in the next 30 days. From 0 to 1: `0.040` is 4 % | FIRST, the same organisation that looks after CVSS |
| **KEV** | the flaws that somebody **has already used**, with proof (*Known Exploited Vulnerabilities*) | CISA, the cybersecurity agency of the United States |

EPSS is a weather forecast. KEV is looking out of the window: it is already raining. If a flaw is not in KEV, it only means that nobody has shown the proof yet.

Both are free, and both change every day. In your folder, the EPSS is in the last column of `findings.csv`, and `known-exploited.txt` does the job of the KEV list. It has flaws of the whole world, so most of them are not in your company.

You need to look for each line of that file in the scan. You know the loop from **Make the Shell Work for You**. A pipe after `done` receives everything that the loop prints:

```run
for word in shop mail; do grep "$word" assets.csv; done | wc -l
```

To go through the lines of a file, put `$(cat FILE)` in the place of the words.

[[known]]

## The decision

No number decides alone. You need four questions, and only the first one is about the flaw:

```
 how bad could it be?         CVSS ───────────┐
 is somebody using it?        KEV, EPSS ──────┤
 who can reach the machine?   the internet? ──┼──►  today, this month, or later
 what does the machine do?    salaries? ──────┘
```

With them, each company writes its own rule **before** the scan, so that nobody discusses it every Monday. This is the rule of Lantern:

| When | Which findings |
|---|---|
| **Today** | the flaw is on the known-exploited list, **and** the internet can reach the machine |
| **This month** | the flaw is on the list, or its EPSS is 0.1 or more |
| **Later**, with the normal updates | the rest |

It is not a strange rule. Since June 2026, the offices of the US government follow one that is very similar, from CISA. It asks if the flaw is on the KEV list, if the internet can reach the machine, if the attack can be automated, and how much control it gives. The worst cases have three days.

Look also at two findings **together**. A flaw in a database that only the web server can reach seems a small one. But if the web server has a flaw too, a thief takes the first one and is standing in front of the second. They are **chained**: each one opens the way to the next, and the pair is as urgent as the whole road.

Sometimes the decision is to do nothing: that is called **to accept the risk**. It is a real decision, so it needs a name and a date. The machine that is turned off is a good example: *nobody turns it on before it is updated. Signed, Ada*.

[[first]]

## The rule, as a program

The first two rows of that table are the **findings that matter**. Which machine has the most of them? With 60 lines you could count by hand. With 6,000 you could not.

First, make a file without the line of names, because `cvss` is not a number:

```run
grep LAB findings.csv > rows.csv
```

Then type `nano choose.py`, and copy this program. The important part is missing:

```
known = open("known-exploited.txt").read()
count = {}

for line in open("rows.csv"):
    flaw, machine, package, installed, fixed, cvss, epss = line.strip().split(",")
    if ______________:
        count[machine] = count.get(machine, 0) + 1

print(max(count, key=count.get))
```

You know the dictionary that counts, and `in`, from **Python for Java Developers**. Three things are new:

| Python | What it does | In Java |
|---|---|---|
| `split(",")` | cuts at the commas, and not at the spaces | `split(",")` |
| `float("0.25")` | from text to a number with decimals | `Double.parseDouble("0.25")` |
| `a or b` | true if one of the two is true | `a \|\| b` |

[[machine]]

## When the scanner is wrong

The scanner only compares numbers: *you have 1.4.2, it was repaired in 1.4.9, so you have the flaw*. Often that is not true.

A distribution such as **Debian**, the Linux of this machine, does not like surprises. When a flaw appears, it does not give you version 1.4.9, with all its changes. It takes **only the repair** and puts it in the version that you already had. This is called **backporting**:

```
 the authors    1.4.2 ─────────────────────► 1.4.9    the repair, and many other changes
                                               │
                                               │ only the repair
                                               ▼
 Debian         1.4.2-3 ───────────► 1.4.2-3+deb12u1   repaired too!
```

The number on the left has not changed, and the scanner looks no further. A finding that is not true is a **false positive**.

The end of the version tells you more:

| Piece | What it says |
|---|---|
| `1.4.2` | the version of the authors |
| `-3` | the third time that Debian prepared it |
| `+deb12u1` | the first update for Debian 12 after it came out |

## Ask the machine

`dpkg` is the program that installs the packages of Debian. `dpkg -l` (*list*) shows the version that you really have:

```run
dpkg -l lantern-beacon
```

Look at the last line. `ii` means that it is installed, and then come the name, the version, `all` (it works on any processor) and what it is.

Each package also brings its **changelog**, the list of what changed in each version, with the newest one first. It is in `/usr/share/doc`, in a folder with the name of the package. It ends in `.gz` because it is compressed, and `zcat` is the `cat` for those files:

```run
zcat /usr/share/doc/lantern-beacon/changelog.Debian.gz
```

An update may be there for another reason. So look for the number of **your** flaw in the changelog.

[[false]]

A false positive is not deleted in silence. You write down why it is one, because the scanner will find it again tomorrow.

## See it from outside

You know what to repair today. First read what the authors say. The folder `advisories` has one file for each flaw of this machine:

```run
ls advisories
```

Read the one of `lantern-beacon` with `cat`. It is short, and it says which word is the problem.

Now see it with your own eyes. Open the tab **hacker@attackbox**, which is outside, as the boats are:

```
hacker@attackbox:~$ nc target 5000
```

Type `LIGHT` and press Enter: that is the normal use. Connect again and type `DEBUG`. Anybody in the world can read that answer.

A test like this one is useful twice: now, to know that the flaw is real, and later, to know that it is gone.

## Update

Open the tab **root@target**. The new packages are in a folder:

```
root@target:~# ls /srv/updates
```

`dpkg -i` (*install*) installs a package from a file. If there was an older version, the new one takes its place:

```
dpkg  -i  /srv/updates/NAME_VERSION_all.deb
```

On a normal server with internet, `apt update` and `apt upgrade` look for the new packages, download them and call `dpkg` for you.

Two things go wrong very often:

1. **The settings.** This beacon has its own in `/etc/lantern/beacon.conf`, and the new package brings that file too. When `dpkg` sees that you have changed yours, it stops and asks. `N` keeps your file, and `Y` puts the new one in its place, with the values that everybody gets. Think of what the boats need.
2. **The old program is still running.** The new version is on the disk, but the program in the memory is the old one until it starts again.

The question ends like this:

```
*** beacon.conf (Y/I/N/O/D/Z) [default=N] ?
```

And this is the second mistake:

```
 dpkg -i ──►  disk: 2.2     memory: 2.1  ◄── still with the flaw
 restart ──►  disk: 2.2     memory: 2.2
```

You know `station` from **Talking to Machines**. Here it has one more word, `station restart NAME`. With `systemctl` it is the same: `systemctl restart NAME`.

When you finish, look again from outside with `nc`. Then press the button.

[[update]]

## When there is no repair

The horn has a flaw too, and its column `fixed_in` says `none`. Read its advisory: the authors are still working on it.

Doing nothing is not the only choice. A **mitigation** does not repair the flaw, but makes it harder to use:

| Mitigation | Example |
|---|---|
| turn off the part that has the flaw | one line in the settings |
| let fewer people reach it | close the port to the internet |
| turn the whole program off | only if nobody needs it |

A good mitigation lets people go on working. And it always has a **date**. Without one, everybody forgets it, and in three years nobody knows why that line is there.

Sometimes the repair will never come. Some words sound the same here, and each one asks for something different:

| The system is | It means | Example | What you do |
|---|---|---|---|
| **zero-day** | it is already being used, and there is no patch **yet** | the first days of Log4Shell | a mitigation today, and look in the records |
| **unpatched** | the repair exists, and you have not installed it | your beacon, ten minutes ago | install it |
| **unsupported** (after its **end of life**) | its maker does not repair it any more. It may work perfectly | Windows 7, since January 2020 | change it. Until then, a mitigation with a date |
| **obsolete** | its time has passed: there is something better, even if somebody still looks after it | Telnet, which sends passwords without encryption | plan the change. No patch repairs an old idea |

And before the four words, a question: is it on the list at all? A machine that nobody looks after is **unmanaged**. It may be all of these at once, and nobody will tell you.

*Unsupported* is a date in a calendar. *Obsolete* is an opinion about the technology. An old system that a company still needs is also called **legacy**, and it is often the three things at once.

In the tab **root@target**, `nano` opens the settings. A note about a mitigation can be one line like this:

```
LAB-2026-0000 | what you have done | look at it again on 2027-01-31
```

[[mitigate]]

### Why does nobody install it?

The repair exists, everybody knows it, and three months later it is still not there. It is almost never laziness. There is an **inhibitor**, something that stops the repair:

| Inhibitor | What they tell you | What you can do |
|---|---|---|
| **the business stops** | *not in December, we sell half of the year* | a date in January, signed, and a mitigation until then |
| **something works worse** | *with the update, the shop is slow* | try it on a copy, and measure |
| **dependencies** | *if I update this, two other programs break* | update the three together |
| **legacy** | *nobody makes that program any more* | put it apart in the network, and plan the change |
| **proprietary system** | *only the maker may touch that machine* | ask the maker in writing, with a date |
| **a contract**: an **SLA** promises numbers, and an **MOU** says what two sides have agreed | *we promised that it would never be off* | read it: there is usually an hour for repairs |
| **governance**: how the company decides | *it needs three signatures, and one is on holiday* | a short road for the urgent ones, agreed before |

The number of an SLA is time, so calculate it. A month of 30 days has 43,200 minutes:

| It promises | It may be stopped each month |
|---|---|
| 99 % | about 7 hours |
| 99.9 % | about 43 minutes |
| 99.99 % | about 4 minutes |

With 99.9 %, a restart of 20 minutes fits, if nothing else has stopped this month.

What you do in the meantime, instead of the repair that you should do, is a **compensating control**. To put the machine where almost nobody reaches it is the most usual one. An **isolated** machine is a smaller problem, and it is still a problem: somebody will plug in a USB stick.

## Three lines for the boss

The person who pays for your time does not know what CVSS is, and does not need to. They need to know what you do, when, and what you leave as it is.

[[boss]]

## And the people outside?

Sometimes the list of who has to know does not end with your boss:

| Who | When | What you tell them |
|---|---|---|
| **customers** who have your program | when the repair is ready | which versions, how bad, how to update. It is the advisory that you read today, seen from the other side |
| **the maker** of a program that you use | when it is you who found the flaw | how to see it, in private |
| **an authority**, or a partner | when a law or a contract says so | what they ask for, before their clock ends |

And one day a stranger will write to you: *I have found a hole in your shop*. Without a prepared answer, that email is lost, or a lawyer answers it with a threat. So a company publishes a **responsible disclosure policy** (or *vulnerability disclosure policy*):

- **where to write**: an address that somebody reads. Many put it in a small file of their website, `/.well-known/security.txt`
- **what may be tested**, and what may not: no data of customers, nothing that stops the shop
- **a promise**: whoever follows these rules in good faith will not be taken to court. It is called **safe harbor**
- **the times**: an answer in a few days, and how long until it is made public. For years the usual was **90 days**, and some teams now give less

The one who finds it waits, and the company does not sleep. If there is no policy, there is **no permission**: a flaw that you see is not an invitation to go on testing.

## What you can do now

You can take a long list of flaws and turn it into a short plan. You look at the severity, but you decide with the use, the place and the machine. You can recognise a false positive, update a package and check it from outside. And you know what to do when there is no repair.

Write your five lines in the notebook. The next room is **Locking Down Linux**: the holes that no scanner calls a flaw, because somebody left them open on purpose. Later, **Code You Did Not Write** asks the same questions about the libraries inside a program.
