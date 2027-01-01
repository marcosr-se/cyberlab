## The list that somebody else made

In **From CVE to Decision** you received a list of flaws, and you chose. Who made that list? A program: a **vulnerability scanner**. In many first jobs, running it every month is your work:

```
        ┌────────────────────────────────────────────────┐
        ▼                                                │
     find ──► put in order ──► repair ──► SCAN AGAIN ──► close
      │         you know it       │           │
      └── this room               └── this room, too
```

Almost everybody does the first step. The one that is missing is the fourth: *I have repaired it* is what you believe, and the second scan is what you know.

Press **Start machine**. You have two tabs:

| Tab | Who you are |
|---|---|
| `root@target` | the administrator of the machine that you scan |
| `hacker@attackbox` | somebody outside, without any account |

```
root@target:~# cat NOTES.txt
root@target:~# cat scan/README.txt
```

## It looks, and it does not attack

A scanner does three simple things, very fast and on every machine:

| It asks | It compares the answer with |
|---|---|
| which doors are open, and who answers? | what should be open |
| which version of each program is there? | a list of flaws, which changes every day |
| how is it configured? | a guide |

It does not break in. It says *with this version, somebody could*. The well-known names are **Nessus**, **Qualys**, **InsightVM** and **OpenVAS**, which is free. They all do these three things.

But to look is also to touch. An old machine may have never received a strange question in its life:

| Machine | What may happen |
|---|---|
| an old printer | it prints whatever arrives at its port 9100. That is why `nmap -sV` leaves that port alone |
| a machine of a factory | its small computer stops, and the arm stops with it |
| an old server, with a lot of work | it becomes slow, in the middle of the day |

So before any scan there are three questions: **who gives permission, at what time, and whom do I call if something stops**. Lantern scans on Tuesdays, from 22:00 to 24:00. This program shows a CSV file as a table:

```run
cd ~/scan
column -s, -t machines.csv
```

[[window]]

## From the street, without an account

First you look as anybody would. You know these two since **Talking to Machines** and **How the Web Talks**:

```
hacker@attackbox:~$ nmap -sV target | grep open
hacker@attackbox:~$ curl -i http://target/
```

(`nmap` tries many questions, so give it up to a minute. It writes much more: with `grep` you keep only the lines of the open doors.)

Two doors, and each one says its name and its version. For this kind of scan, that is all there is: what a program says about itself to a stranger. It is quick, and it needs no account on the machine. The written permission of its **owner** you always need, also from the street.

It is also what an attacker sees. So what appears here goes first.

## From inside, with an account

The other way is to give the scanner an account. It logs in through SSH, asks what is installed, reads the settings, and leaves. It is called a **credentialed** or **authenticated** scan.

Real scanners have a list of flaws with hundreds of thousands of lines, and they download it every day. In this lab there is no internet, so `pkgscan` is a small scanner of ours, with twelve invented flaws. It does the same work:

```
root@target:~/scan# pkgscan
```

The same machine, looked at in two ways:

| | Without an account | With an account |
|---|---|---|
| Sees | the doors, and what they say | every package, every setting, the updates that are missing |
| Does not see | what is not on the network | whether the firewall lets anybody reach it |
| Good for | *what can a stranger do?* | *what do we have to repair?* |
| Danger | it may bother an old machine | **that account can enter every machine** |

Look at the last cell. Whoever steals the key of the scanner has the whole company. So it is an account of its own, for nothing else, and its key works from one address only:

```
root@target:~/scan# cat /home/scan/.ssh/authorized_keys
```

`from="…"`, at the beginning of the line, is what does that.

[[seen]]

Not all scanners knock in the same way. When you ask for one, or fill in its form, these are the choices:

| The choice | One side | The other side |
|---|---|---|
| **active** or **passive** | it asks each machine, as today | it only listens to what goes along the network. It bothers nobody, and it does not see who is quiet |
| **agent** or **agentless** | a small program lives in each machine and tells what it sees, also in a laptop at home | nothing to install: it comes in by the network, with an account |
| **internal** or **external** | from inside the company | from the internet, as a stranger |

And four things that you look at before you press the button:

- **performance**: how many questions in each second. Too many, and the machine or the network becomes slow.
- **sensitivity**: how sure it must be before it shouts. Very sensitive: more false alarms. Not very sensitive: it is silent about real things.
- **segmentation**: the firewall between two parts of the network stops the scanner too. Put one scanner in each part, or open a way only for its address.
- **the rules from outside**: some say how often, and who. If you keep cards of customers (**PCI DSS**), there is a scan from inside and another one from outside at least every three months, and the one from outside is made by a company that is approved for it (an **ASV**, *approved scanning vendor*). You also scan after every **big change**, such as a new firewall, without waiting for the next date. And *what* do you scan? The machines that touch the cards, and also the ones that can reach them, such as a **jump host**: the machine from which the others are managed.
- **the data**: a machine with medical records is scanned more often than one with the public catalogue. Look after its report too, because it is a list of its weak points.

## When it says yes and it is no

You know the idea of **backporting**: Debian puts only the repair in the version that you already had, and the first number does not change. Here is a real case, on this machine. In July 2024 a serious flaw in OpenSSH appeared, `CVE-2024-6387`. The authors repaired it in version **9.8**. What do we have?

```
root@target:~/scan# dpkg -l openssh-server
root@target:~/scan# zcat /usr/share/doc/openssh-client/changelog.Debian.gz | grep -A 5 'deb12u3)'
```

We have **9.2**, and we are safe. Debian repaired it in `9.2p1-2+deb12u3`, and ours is later. A scanner from outside reads *9.2* at the door and shouts.

And notice: that note does not have the number of the flaw. When the changelog does not say it, look in the list of Debian, `security-tracker.debian.org`. It has one page for each CVE, with the version that is repaired in each Debian. (On a computer with internet, `apt changelog PACKAGE` shows the changelog too.)

`pkgscan` makes the same mistake with one of its findings. You will need it in a moment, so look for it now: for each package of its list, read the end of the version, and its changelog.

```
zcat  /usr/share/doc/PACKAGE/changelog.Debian.gz
```

## When it says nothing, and there is something

The other mistake is worse, because nobody sees it: the scanner is quiet, and the flaw is there. It is a **false negative**. The most common reasons:

- The program did not come in a package. Somebody copied it by hand.
- The machine was turned off that night, or it is not on the list of machines.
- The machine does not answer the first *are you there?*, because a firewall throws it away. `nmap` then says `0 hosts up`. With `-Pn` it does not ask, and goes straight to the doors.
- The account of the scanner does not work any more, and nobody read the message.
- Nobody has published the flaw yet.

`dpkg -S` says which package brought a file:

```
root@target:~/scan# dpkg -S /usr/bin/curl
root@target:~/scan# ls /opt
```

What is in `/opt` was not brought by any package, so `pkgscan` does not know that it exists. Each of those programs has a small note:

```
root@target:~/scan# cat /opt/*/about.txt
```

And the list of flaws is this one:

```
root@target:~/scan# column -s, -t advisories.csv
```

[[hidden]]

A good question for any scanner is not *how many flaws has it found?* It is **how much has it not looked at?**

## Whose address is this?

To answer that, you need a list of all the addresses, and the person behind each one. In a small company it is a sheet, and it is always old. In a bigger one it is a program: **IPAM**, *Internet Protocol Address Management*. For each address, it says if it is free or taken, by which machine, and who answers for it.

Do not mix it up with its neighbours:

| | It answers |
|---|---|
| **DNS** | which address does this **name** have? |
| **DHCP** | it lends an address to each machine that arrives, such as a laptop or a telephone |
| **IPAM** | who has **each** address, which ones are free, and whose are they? It usually reads the other two |
| a **scanner** | who **answers** today? |

IPAM is what should be. The scanner is what is there. When you put one next to the other, the interesting thing is the difference. This is the network of the shop in the IPAM of Lantern:

| Address | State | Machine | Who answers for it |
|---|---|---|---|
| `10.20.0.10` | taken | website | Ada |
| `10.20.0.21` | taken | printer | Nina |
| `10.20.0.30` | **free** since March | *(it was the old till)* | |
| `10.20.0.34` | taken | label machine, only used in December | Tom |
| `10.20.0.100` to `.149` | lent by DHCP | laptops and telephones | whoever has it that day |
| all the others | free | | |

And these answered the scan of last night:

```
10.20.0.10    80/tcp    open
10.20.0.21    9100/tcp  open
10.20.0.30    22/tcp    open
10.20.0.57    8080/tcp  open
10.20.0.112   (no open doors)
```

A machine that nobody knows is not always an attacker. Often it is a small box that somebody plugged in *only for a week*. But nobody updates it, so you look for it the same day: in the DHCP, in the switch (the box that joins the cables), and in the memory of your colleagues.

[[unknown]]

## A guide, and a program with opinions

Not everything is a version. A program without any flaw can be badly configured (a **misconfiguration**), as you saw in **Locking Down Linux**. For that there are guides, and the best known are the **CIS Benchmarks**. All their rules have the same shape. Ours copies that shape:

```
root@target:~/scan# head -12 guide.txt
```

| Piece | What you do with it |
|---|---|
| **Level** | 1: do it on every server. 2: only where you need more, because it can break something |
| **Why** | if you cannot say it with your own words, do not touch anything yet |
| **It may break** | read it **before** the repair |
| **Look** | how you check it, before and after |
| **Repair** | the line, or the command |

Nobody goes through three hundred rules by hand. **OpenSCAP** is a free program that checks a whole guide of this kind.

Its name comes from **SCAP**, the *Security Content Automation Protocol*, of NIST (the office of standards of the United States). It is not one program. It is a **family of common languages**, so that a guide written by one company works in the scanner of another. You already know two of the family:

| Piece | What it writes | Example |
|---|---|---|
| **CVE** | the number of a flaw | `CVE-2024-6387` |
| **CVSS** | how severe a flaw is | 8.1 |
| **CPE** | the name of a product, always written in the same way | `cpe:2.3:a:openbsd:openssh:9.2:…` |
| **XCCDF** | the guide: the list of rules, with their why | *5.1: only root reads the settings of SSH* |
| **OVAL** | how a machine **checks** a rule: what to look at, and what it should find | *in this file, this line, with this value* |

So XCCDF is the exam paper, and OVAL is how it is corrected.

One warning about OpenSCAP: the package of Debian 12 that has its guides, `ssg-debian`, only brings the ones for Debian 10 and 11. For 12 you need a later version of the project. A guide for another system is one more way of having false positives.

Here you will use **Lynis**, which is real, small, and works without internet. It does not follow your guide: it has its own ideas. This asks it only about SSH:

```
root@target:~/scan# lynis audit system --no-plugins --tests-from-group ssh
```

(Without the last option it looks at everything, and it takes one or two minutes.) It also leaves a report that a program can read:

```
root@target:~/scan# grep suggestion /var/log/lynis-report.dat | cut -d'|' -f3
```

There are around ten suggestions, such as changing the port 22 for another one. Are they ten flaws? No. They are **ten opinions**. Your guide says which ones are a rule in your company, and `NOTES.txt` says what the machine needs in order to work.

`sshd -T` shows all the settings that SSH understands, also the ones that are not in the file. It is how you check them:

```
root@target:~/scan# sshd -T | grep -i -e maxauthtries -e x11 -e allowtcp
```

Now read the four rules of the guide with `less guide.txt`. Three of them are for today. The fourth would stop something.

[[settings]]

When the button says yes, scan again:

```
root@target:~/scan# lynis audit system --no-plugins --tests-from-group ssh --quiet
root@target:~/scan# grep suggestion /var/log/lynis-report.dat | cut -d'|' -f3
```

The windows are gone from the list. If you wrote a 4 in `MaxAuthTries`, Lynis goes on asking for a 3. Your guide says *4 or less*, so this is closed: the guide decides, and not the program.

## Repair, and scan again

`pkgscan` had three findings. One is false, so two are left. The new packages are here:

```
root@target:~/scan# ls /srv/updates
```

You did this in **From CVE to Decision**: `dpkg -i` with the file, and then the program that was running has to start again. Of these two, only one is a service. And at the end, the step that most people forget: `pkgscan`.

[[packages]]

One finding is still there, and it will be there next month, and the month after that. If you say nothing, somebody will lose a morning with it every time. So what is **not** repaired is written down. There are two kinds, and they are not the same:

| | False positive | Exception |
|---|---|---|
| It says | the flaw is **not** here | it **is** here, and we leave it for now |
| It needs | a **proof**: the version, the changelog | a **reason**, a person, and an end |
| Example | *1.4.2-3+deb12u1 already has the repair* | *the copies need it until August* |

An exception without a date is a flaw that nobody will ever repair. And without a name, nobody has to answer for it.

The file has five columns, with `|` between them:

```
FINDING | false positive | PROOF  | WHO | 2027-12-31
FINDING | exception      | REASON | WHO | 2027-12-31
```

[[mark]]

## Every flaw has its date

*When will it be repaired?* If each person answers what they like, the answer is always *soon*. So the company writes the days once. These periods are often called **SLA** (*service level agreement*). The ones of Lantern:

| Severity | Days, from the day when it was found |
|---|---|
| critical | 7 |
| high | 30 |
| medium | 90 |
| low | 180 |

(You know why severity is not enough. If somebody already uses the flaw, Lantern repairs it today, whatever this table says.)

This is what is open in the whole company. A finding whose exception has **ended** is again as late as it was before:

```
root@target:~/scan# column -s, -t open.csv
```

[[late]]

Three words live near this table, and people mix them. The **SLA** is what you **promised**, and somebody can complain. The **SLO** (*service level objective*) is the mark that you put for yourselves, normally a little harder: *95 of each 100 criticals in 5 days*. And the **policy** is the paper that says that there are dates, and who signs when one is not kept.

## What the machine has seen

A scan makes a lot of noise. Look at your own one, from before, in the record of the website:

```
root@target:~/scan# tail -5 /var/log/lantern/website.log
```

For whoever watches, it is the same as the first minutes of an attack: many questions, very different, and most of them for things that do not exist. You learned to look for that in **Climbing to Root II**. How do you tell them apart?

| | Our scanner | Somebody else |
|---|---|---|
| when | in its hours, Tuesday at 22:00 | whenever they like |
| from where | always the same address | any other one |
| with which account | `scan`, and only that one | the one that they have found |
| what name it gives | the one of the program | **the one that they want**. It is only a text |

One of these alone proves nothing. Somebody who knows your hours can hide in them, because that night nobody looks at the alerts. So nobody turns the alerts off during the scan. They are only marked for **one** address.

Here is a week of the website. In each line, the words 1, 7 and 9 are the address, the page and the status:

```
root@target:~/scan# tail -3 website-week.log
```

[[visitor]]

## One page for the director

Every month somebody asks: *are we better or worse?* Three hundred pages of findings do not answer that. One small table does:

| The number | Why this one |
|---|---|
| how many machines were scanned, **of how many** | a clean report of half the company is not clean |
| open findings, by severity, next to last month | is it going up or down? |
| how many are **late**, and whose they are | this one makes people move |
| days until a repair, on average | it says if the way of working is good |
| exceptions, with their end | what the director is accepting, perhaps without knowing |

Never the total alone. A better scanner finds more, and it looks as if you were worse. Say that before they ask.

[[page]]

## What you can do now

You can run a scan, from outside and from inside, and you know what each one does not see. You ask for permission and for an hour before you knock. You put the scan next to the list of addresses, and look for the machine that nobody knows. You tell a false positive from an exception, you prove the first and you put an end to the second. You repair, you scan again, and only then you close. And you find your own scan in a record, and the one that is not yours.

If you want a bigger scanner at home, **OpenVAS** is free and comes in Docker, and the first time it needs some hours to download its lists. Only against your own machines.

Write your five lines in the notebook. Today the machine has told you how it is. In the next room it writes down what each person does, and who they were before they became root: **Linux That Takes Notes**.
