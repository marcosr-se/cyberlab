## A folder without a story

Ada comes back from her holidays. On her table there is a folder from the night team. They have cut out the strange lines of the week, and they have put them in a few files. There is no alert, no name and no story. There is only a note: *is any of this bad?*

This is a big part of the job. An attack almost never says its name. It leaves a line in a record that was made for something else. For each piece, you ask the same three questions:

| Question | Why |
|---|---|
| **What was it?** | with its name, you can look for it in the other records |
| **How do I know?** | the line that proves it, and not a feeling |
| **What closes it?** | if not, next week there is another folder |

And before the third one, a small question that people forget: **did it work?** Somebody tries every door of the internet every day. The machine's answer tells you which try is an incident.

Press **Start machine**. The records are invented, and their shapes are the usual ones:

```run
cd ~/signs
ls
```

## Walking out of the folder

The shop shows its photos with an address like `/photo?name=lamp-3.jpg`. The program takes that name and opens the file of the folder `photos`. And in every system `..` means *the folder above*:

```
 photos/lamp-3.jpg          the photo
 photos/../notes.txt        one floor up: it is not in photos any more
 photos/../../notes.txt     two floors up
```

A visitor who asks for `../` wants to walk out of the folder. It is called **directory traversal**, or *path traversal*.

An address can write any character as `%` and two digits (the list is in **Trust No Input**). So the same walk has several faces, and a rule that only looks for `../` misses half of them:

| In the record | It is |
|---|---|
| `../` | the walk, as it is |
| `%2e%2e%2f` | the same. `%2e` is `.` and `%2f` is `/` |
| `..%2f`, `%2e%2e/` | half and half |

`grep -E 'ONE|OTHER'` keeps the lines that have one thing **or** the other:

```run
grep -i -E '\.\.|%2e' web.log | head
```

Now read the end of each line: the status, and the size of the answer. `400` means that the program said no. `200` means that something went out. And look at what comes after the dots, because some photos of this shop have a strange name and do no harm.

[[walk]]

**What closes it:** the visitor sends a number, and the program chooses the file. If a name is really needed, the program first works out where the path ends, and then checks that it is still inside `photos`. And the account of the website cannot read the other files.

## A letter from another house

Mia is logged in to the shop. In another tab she opens *Win a lamp!* That page has a hidden form that sends itself to **our** shop: *change the email of this account*. Her browser is polite, and it adds the cookie of the shop. For our server, it was Mia.

```
 gifts page ──► Mia's browser ──► POST /account/email + Mia's cookie ──► the shop: "hello, Mia"
```

It is a **cross-site request forgery** (**CSRF**). The attacker never sees the cookie, and never gets in. They only make somebody else's browser ask.

How do you see it? The browser says from which website a form was sent, in the header `Origin`, and a page cannot change it. (`Referer` is similar, with the whole page, but it is often cut or missing.) A program that wrote down the `Origin` gives you this:

```run
head -5 forms.csv
```

Lantern has two websites that send forms: `www.lantern.example` and `pay.lantern.example`. Remember from **Hook, Line and Sinker** that a name is read from the **end**.

[[stranger]]

**What closes it:** each form carries a secret number that only our page knows, a **CSRF token**. The other website cannot read it, so its form comes without it. That was the `403`. And the cookie can have better manners. A **secure cookie** has three marks:

| Mark | It says | Against |
|---|---|---|
| `Secure` | travel only with HTTPS | somebody who listens |
| `HttpOnly` | no script of the page may read you | a script that steals the session |
| `SameSite` | stay at home when another website asks | CSRF |

`SameSite=Lax` still lets the cookie go when a person presses a link. That is why a `GET` must never change anything.

## The door that everybody has open

There is one program that opens the files of strangers all day: the browser. And there is a trick that needs no hole at all, the **false CAPTCHA**. A real **CAPTCHA** (*Completely Automated Public Turing test to tell Computers and Humans Apart*) is the *I am not a robot* of a form. It is there to stop programs that make a thousand accounts or try a thousand passwords, and it asks for a click or some pictures. The false one asks you to **paste** something in a window of your computer: you would run the program yourself. No website needs that. The exam calls these ways in **browser-based**. There are five:

| Way | What happens | What closes it |
|---|---|---|
| a page that attacks | an old browser has a flaw, and visiting is enough (a *drive-by*) | updates, the same day |
| a false download | *your browser is old, press here* | programs come only from the company's list |
| a permission | a page asks to send notices, and then they look like the ones of Windows | the company says no for everybody |
| a script in a good page | a stranger's text became a program: **XSS**, further down | the repair is in the page |
| an **extension** | a small program that lives inside the browser | see below |

An **extension** deserves a minute. Many ask to *read and change your data on all websites*. HTTPS does not help: the extension is inside, where the page is already open. It can read what you type, and your cookies.

And a good one can become bad without asking you, because it updates itself. Its author **sells** it, or somebody steals the account of its author. At Christmas 2024 that happened to the one of Cyberhaven, a security company. For about a day, its own update stole sessions.

So the company decides, and not each person: everything is blocked, except a short list that somebody looks at twice a year. For each one: *who makes it, what does it ask for, and who here needs it?*

## Do you have a customer called Ana?

You know two attacks with passwords from **Windows Remembers**: many passwords for one name (*brute force*), and one password for many names (*spraying*). There is a quieter one, that comes before. It does not try to get in. It asks **who exists**:

```
 ana7    ──►  we do not know that name
 leo     ──►  we have sent you a code        ◄── thank you, Leo is a customer
```

It is **user enumeration**. In the records it has two signs together: **many different names from one address**, and **answers that are different**. The second one is our own mistake.

```run
cut -d, -f5 names.csv | sort | uniq -c
grep ',/forgot,' names.csv | cut -d, -f2 | sort | uniq -c | sort -nr | head -3
```

The first line shows the answers of the two pages. In the second one, look at who asks the most.

[[names]]

**What closes it:** one single answer, *if that name exists, we have sent a code*, and in the same time. The page that makes new accounts needs it too. And a limit for each address.

## A hundred files in a minute

The next piece is the record of a shared folder. The pieces of each line are separated by `|`, and `renameat` is *change the name of a file*:

```run
grep renameat shares.log | head -3
```

A **ransomware** locks the files so that somebody pays. In a shared folder it has a clear shape: it opens a file, writes it again locked, and changes its ending. Then the next one. And it leaves a note in each folder.

But a person also changes names. Nina has spent the day with her photos, and at the end of the day she has more changes than anybody. So do not ask *how many*. Ask **how many in the same minute**. If you cut by `:`, the first two pieces are the day, the hour and the minute. This is Nina in her busiest minutes:

```run
grep photos shares.log | cut -d: -f1,2 | sort | uniq -c | sort -nr | head -3
```

One more thing: the line has an account **and** an address. The account says whose permission it used. The address says which cable you pull out.

[[folder]]

## What only the memory has

It is still working, and Tom already has his finger on the power button. **Stop.** The key that locks the files may be in the memory of that computer, and nowhere else. If it goes off, it is gone.

You learned in **What the Disk Knows** that the memory disappears first. A copy of all of it is a **memory dump**. Compare it with the copy of the disk:

| Only in the memory | On the disk |
|---|---|
| the programs that are running, also the ones that were never a file | files, also deleted ones |
| the open connections, and with whom | the records that were written down |
| keys and passwords in use | encrypted files, closed |

Is it always worth it? No. It is a file of many gigabytes, and it takes time. It also has the passwords of a person, so it is kept like a secret.

| Yes | No |
|---|---|
| something bad is running **now**, and it is important | the computer was already switched off: there is nothing left |
| there is no file to study: it lives only in the memory | you know what it is and what it did, and the computer will be installed again |

And to take it off the network does not touch the memory. So you can stop the damage first, with the computer still on.

[[first]]

## Who climbed?

Every program is started by another one, its **parent**. You know it from **Windows Remembers**. This file has one line for each program that started: its number, the number of its parent, and the account:

```run
head -8 programs.csv
```

A program normally has the account of its parent. When an account ends up with permissions that nobody gave it, it is a **privilege escalation**. There are two directions:

| | Example |
|---|---|
| **vertical**: up | the account of the printer becomes `root` |
| **horizontal**: to the side | a customer reads the invoice of another customer (**Not Your Invoice**) |

Some steps up are normal. `systemd` and `cron` were `root` from the beginning, so their children are too. `passwd` goes up for a moment to change your password. And with `sudo`, the people on a list may do it. At Lantern the list has one name: Ada.

So take each shell of `root`, and walk up from parent to parent until the account changes. Was that step allowed? With this you find a number wherever it is, as a program or as a parent:

```run
grep ',root,bash' programs.csv
grep ',1,' programs.csv
```

[[climb]]

**What closes it:** repair the program that gave too much, and take away its permission of `root` if it does not need it. And ask how somebody could give commands to that account at all: that is the first door.

## Somebody in the middle

In the office, computers do not only have an IP. Each network card also has a number from the factory, the **MAC**. To send something to a neighbour, your computer asks aloud: *who is 10.13.0.1?* Somebody answers: *me, and this is my MAC*. This is called **ARP**, and nobody checks the answer.

The number 10.13.0.1 is the router: everything that goes to the internet passes through it. If a computer lies, and says *the router is me*, it receives the traffic of everybody and passes it on. Nobody notices:

```
 before     Nina ──────────────────────► router ──► internet
 now        Nina ──►  the liar  ───────► router ──► internet
```

| Name | What it is |
|---|---|
| **sniffing** | only listening. By itself, it leaves almost nothing in the records |
| **on-path** attack (before, *man in the middle*) | being in the way: it can listen, and also change things |

The second one does leave signs. One is a **certificate warning**: the liar does not have the key of the real website, so it shows a certificate that nobody knows, and the browser complains. (**Hashes, Keys and Certificates** has the three things that it checks.) The other sign is in the table where a computer notes its neighbours. Here it is, on two days. The MAC comes after `lladdr`:

```run
cat neighbours-monday.txt
cat neighbours-tuesday.txt
```

A MAC that changes can be only a new computer. The printer has two addresses, and it had them on Monday too. You are looking for something else.

[[middle]]

**What closes it:** HTTPS and SSH everywhere, so that the one in the middle only sees noise. People who do not press *continue* when there is a warning. And good switches can check the ARP answers.

## The same letter twice

The machines of the warehouse obey messages from Omar's phone. Each one is **signed**, so nobody can invent one. But somebody recorded a good one, *open the gate*, and sent it again at night. The signature is perfect: Omar made it.

It is a **replay** attack. A signature says *who wrote it*, and not *when*. When the message that is repeated is a proof of who you are, such as the cookie of a session, the exam says **credential replay**.

```run
head -4 machines.csv
```

What closes it goes inside the message, under the signature: **a number that is good only once**, and **a time limit**. The machine keeps the numbers that it has used, and refuses the old ones. Some repeated messages are innocent, because a phone with bad coverage tries again. So the question is, once more, what the machine answered. This counts the messages by their number:

```run
cut -d, -f2,3 machines.csv | sort | uniq -c | sort -nr | head -4
```

[[twice]]

## Eight pieces without a name

You need five more shapes. You know the first one, and the third one:

| In the record | What it was | What closes it |
|---|---|---|
| an apostrophe (`%27`) in an address, and an error of the database | **SQL injection** | question and values, apart |
| a tag `<script>` in a review or a name | **cross-site scripting** (**XSS**): the text of a stranger runs as JavaScript in the browser of whoever reads it | *escape* on the way out: `<` is written `&lt;`, and it is only text. And a **CSP**, a header with the list of places that scripts may come from |
| two that spoke a modern language end up with an old one | **downgrade** | switch the old one off, on both sides |
| our DNS gives an address, and the owner of the name gives another one | **DNS poisoning**: somebody has put a false answer in the memory of our DNS | signed answers (**DNSSEC**). And the false shop has no good certificate |
| a program falls after a very long text | **buffer overflow** | check the length, and update |

To say that you are another one is **spoofing**. You have met it with an IP address, with a MAC (ARP), with a name (DNS) and in the `From` of an email. The cure is always a proof, never the word of whoever speaks.

The last row looks strange to a Java programmer. In Java, an array that is full complains. In C, nobody complains: the text goes on, and it writes on top of what was next to it. The record says `segfault`: the program touched memory that was not its own. And if the address is `41414141`, look again: in hexadecimal, `41` is the letter `A`. That is not an address. It is somebody's text.

Now the last thing in the folder: `desk`. Eight pieces, from other machines and other days:

```run
head desk/*.txt
```

| | | | |
|---|---|---|---|
| **A** SQL injection | **B** XSS | **C** directory traversal | **D** CSRF |
| **E** user enumeration | **F** ransomware | **G** privilege escalation | **H** on-path |
| **I** replay | **J** downgrade | **K** DNS poisoning | **L** buffer overflow |

[[eight]]

## Did it work?

Ada has read your eight letters. She has a coffee in her hand and ten minutes. She does not want twelve definitions. She wants to know what to do first.

[[note]]

## What you can do now

You can take a line that nobody has explained, say what it was and which word proves it, and look at the answer of the machine before you wake anybody up. And you know that the same number can be a person who works a lot or a program in a hurry: the difference is in the clock.

Write your five lines in the notebook. These records were small files. In a company they are millions of lines, in one place, and you ask with another language: **Same Question, Other Words**. And when you prepare the exam, all these names are waiting for you together in **The Words of the Exam**.
