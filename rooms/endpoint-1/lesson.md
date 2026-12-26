## Friday, 23:10

*Ada, I have left my laptop in a taxi.* It is Nina, and she is worried about the laptop. The laptop costs 900 euros. What is inside may cost a lot more, and what you have to do tonight depends on things that were decided months ago.

Everything that people touch, laptops, phones, desktop computers, is called an **endpoint**. A server stays at home, behind a firewall. These go to the airport.

The first question is always the same: *what is it, and who has what?* That list is the **inventory**, and it is the most boring and most useful file of a company. What you do not know that you have, you cannot protect or miss.

Press **Start machine**:

```run
cd ~/devices
head -5 inventory.csv
grep nina inventory.csv
```

There is Nina's laptop, and under `encrypted` it says **no**. Keep that word in mind.

Before that, use the list for something that nobody has done. `people.txt` has the people who work here today. Somebody left in winter, and nobody asked them for something.

[[ghost]]

## What can the taxi driver read?

*It does not matter, it has a password.* The password of the session is a door inside the house. If you take the disk out and connect it to another computer, that door is not there:

```
  the laptop ──► asks for the password ──► the files
  the disk, in another computer ─────────► the files
```

`nina.img` is a copy of her disk, like the one of the USB stick in **What the Disk Knows**. You need no password and no special program:

```run
file -b nina.img
strings nina.img | head -4
```

Now think as whoever finds it: what would you look for first?

[[read]]

This has a cure, and it costs nothing: **encrypt the whole disk**. Windows calls it BitLocker, Mac calls it FileVault, and Linux calls it LUKS. Phones have done it by themselves for years. Omar has the same laptop as Nina, but encrypted:

```run
file -b omar.img | cut -c1-40
strings omar.img | grep -c customers
```

Not one line. Behind the first pages there is only noise.

> With one condition: that it is **switched off**. While you are working, the disk is open for whoever sits in front of it. That is why the screen locks by itself after five minutes, and why a laptop that travels is switched off, and does not only sleep.

## The keys of a disk

If Omar changes his password, does the computer have to encrypt the whole disk again? No, and the reason is a nice idea:

```
  password of Omar ──► slot 1 ─┐
  rescue key ────────► slot 2 ─┼──► the real key ──► the disk
  (another one) ─────► slot 0 ─┘
```

The disk is encrypted with a long key that nobody sees. That key is kept several times, in **slots**, and each slot opens with a different password. To change yours is to change one slot. To see which ones there are:

```run
cryptsetup luksDump omar.img | grep -E '^Keyslots|: luks2'
```

There are three. One is the one of Omar. Another one is the **rescue key**, which the company keeps for the day when he forgets his. And the third one? Read how Leo prepared the laptops:

```run
cat new-laptop.txt
```

The list ends with six steps done and one missing. To try whether a password opens a disk, without opening it, you type this, and then the password. It shows nothing while you write. If it opens, it says nothing. If it does not, it says *No key available*.

```
cryptsetup open --test-passphrase omar.img
```

[[slot]]

(And this happens in every laptop that was prepared like this. One finding, and the repair is for all of them.)

## Getting rid of one

Vera has a new laptop, and the old one is going to be sold. To delete the files does not delete them: you brought them back in **What the Disk Knows**. There are three levels, and a guide of the American NIST, SP 800-88, that everybody quotes:

| Level | What is done | When |
|---|---|---|
| **clear** | write over it | it stays in the company |
| **purge** | leave it so that not even a laboratory can read it | it goes outside |
| **destroy** | the shredder | it held something very serious, or it is broken |

In a modern disk, writing over it is slow and does not reach every corner. But if the disk was **always** encrypted, there is a beautiful short cut: destroy the slots. Without them, the real key does not exist any more, and what is left is noise, for ever. It takes one second.

```
cryptsetup erase vera.img
```

It asks you to write `YES`. Look twice at the name before you do: there is no way back, and that is exactly the point.

[[retire]]

Then write it down: which device, which day, how, and who. In an audit, what is not written was not done.

## Five steps in the life of a laptop

Why was the laptop of Nina not encrypted? Because it was bought in a hurry, on a Saturday, and it never went through the hands of Leo. A device has a life, and each step can spoil the next ones. It is called the **asset management life cycle**:

```
  PLAN ───► BUY ───► HAND OVER ───► LOOK AFTER ───► RETIRE
   ▲                                                  │
   └──────────────────────────────────────────────────┘
```

| Step | What is decided | If nobody does it |
|---|---|---|
| **plan** (*planning and scoping*) | who needs it and for what, how many, with how much money, until which year its maker repairs it, and what it must have: an encrypted disk, a PIN | a cheap one, whose repairs end in March |
| **buy** (*acquisition*, *procurement*) | a model from the approved list, and a seller that you trust: the box passes through many hands before yours, the **supply chain** | a copy, or a used one with a surprise inside |
| **hand over** | prepare it, and write who has it | it is not in the inventory |
| **look after** | updates, repairs, and who has it **now** | the one in the drawer |
| **retire** | clear, purge or destroy, and the paper | your customers are sold with it |

Sometimes somebody pays with their own card and tells nobody. Then the first three steps disappear. What works in your company and is on no list is called **shadow IT**.

## What watches while you work

Encryption protects a laptop that somebody has lost. For one that somebody is using there are two programs, and people mix them up:

| | **Antivirus** | **EDR** (*Endpoint Detection and Response*) |
|---|---|---|
| looks at | files | what the programs **do** |
| asks | *is it in my list of bad ones?* | *is this normal?* |
| is good for | what is already known | what nobody has seen before |
| can | delete the file | tell the whole story, and cut the computer off from the network |

You know why the first one is not enough: a hash is at the bottom of the **Pyramid of Pain**. One byte changes, and it is a new file. What costs the attacker more to change is the behaviour.

The other side is that much of what is normal looks strange. Every morning somebody has to read a list like this one:

```run
cat watcher.txt
```

When you decide that it is serious, you **isolate** the computer: it stays switched on, and it can only talk to you. If you switch it off, you lose what is in its memory. If you leave it as it is, it goes on.

[[isolate]]

## What one laptop cannot see

An EDR watches one computer. This is a morning of Tom, told by four programs that do not talk to each other:

| Who saw it | What it saw |
|---|---|
| the email | 09:02, a link to a page that copies the one of the mail |
| the laptop | 09:04, the browser opens a page. Normal |
| the cloud | 09:11, the account of Tom comes in from another country |
| the network | 09:20, that same account comes in by the VPN, and asks for every server |

Tom typed his password in a false page. In his laptop **nothing bad happened**, so the EDR has nothing to say. The program that joins email, computers, network, accounts and cloud in one story is called **XDR** (*Extended Detection and Response*).

How is it different from a **SIEM**? A SIEM takes the records of anything, and you write most of the questions. An XDR brings its own eyes and its own rules, usually from one seller, and it can also act: close the session, isolate the laptop, delete the email.

[[xdr]]

## The phone in your pocket

Phones belong to the person or to the company, and that changes what you may do:

| | Whose is it? | What the company controls |
|---|---|---|
| **BYOD** (*bring your own device*) | yours | only a separate box, with the mail and the files of work |
| **COPE** (*company owned, personally enabled*) | the company's, and you may use it for your things | everything, and it has to tell you |

The program that gives the orders is called **MDM** (*Mobile Device Management*). These are its orders:

| Order | When |
|---|---|
| **block the entry** until it obeys | it has no PIN, or its system is old |
| **lock and locate** | it is lost, and perhaps it is under a sofa |
| **delete only the box of work** (*selective wipe*) | it belongs to the person |
| **delete everything** (*remote wipe*) | it belongs to the company, and it was stolen |
| **one application and nothing else** (*kiosk*) | everybody uses it |

**Tablets** are the ones that people forget. The one on the counter of the shop belongs to nobody: ten hands use it, it is always open, and it was last updated when it was bought. It needs the last order of the table, a line in the inventory, and a person who answers for it.

And be careful with a **trusted device**: one to which you once said *do not ask me again*. A laptop that skips the second step for thirty days, a phone paired with a computer, a machine with an exception. The trust belongs to the **device**, so a thief gets the trust with it. Give it to few, with a last day. When one is lost, take the trust away first.

[[phone]]

## What goes out by the door

Not everything is stolen. A lot goes out in an email to the wrong person, or in a file that somebody took home *to finish it on Sunday*. The programs that look at what leaves are called **DLP** (*Data Loss Prevention*). They look for shapes: a card, an identity number, a bank account.

A Spanish bank account is `ES` and twenty-two digits. You know `[0-9]+`, one digit or more. For an exact number, it goes between braces: `[0-9]{4}` is four digits.

```run
grep -c '' outgoing.log
grep -E '[0-9]{8} ' outgoing.log | head -3
```

[[leak]]

A DLP does not stop somebody who wants to do harm, because they take a photo of the screen. It stops hurry and mistakes, which are most of the cases.

There is another door, and it fits in a pocket. **External media** are USB sticks, disks and memory cards. They take data out and bring bad programs in, and the firewall sees nothing. The company chooses:

| | What it does |
|---|---|
| **block** | no stick works, or only the ones on a list |
| **scan** | the antivirus looks at it before anything opens |
| **encrypt** | what is copied to it is encrypted, so a lost stick is only a lost stick |

And if you find one in the car park, do not plug it in to see whose it is. Perhaps somebody left it there for you.

## A file that nobody should open

All the alarms have the same problem: among a thousand good things, find the bad one. There is a way to turn it round. Put something where **nobody has a reason to go**. If somebody touches it, you do not have to wonder.

It is a family, and the name depends on **what is false**:

| Name | What is false | What you learn |
|---|---|---|
| **honeypot** | one machine | how strangers attack it |
| **honeynet** | a whole network: a shop, a database, a printer | what they do **next**, for days. It is a lot of work, and it must be well cut off from the real one |
| **honeyfile** | a file | somebody has opened it |
| **honeytoken** | a piece of data: a key, a password, a customer who does not exist | somebody has **used** it, wherever it travelled |
| **canary account** | an account that nobody uses | somebody has tried to log in with it |

(Outside the exams, many people say *honeytoken* for the last three.)

[[family]]

Ada put a file, with false passwords inside:

```run
cat traps.txt
cat files/accounts/passwords-old.txt
head -3 files.log
```

`files.log` is one month of who opened what. The passwords of that file open nothing. But whoever tries them, or only looks at the file, has said who they are.

[[trap]]

Now, one of your own. A good trap has a name that a thief wants and a normal person does not need, it is where a thief would look, and it has nothing real inside.

[[plant]]

(For your own things there are free ones that send you an email when somebody opens them: look for *Canarytokens*, from the company Thinkst.)

## The bird in the mine

Miners used to take a small bird with them, a canary. If there was bad gas, the bird felt it first, and they ran. A **canary account** is that bird, and it needs three decisions:

| | Good | Bad |
|---|---|---|
| **name** | an old one that somebody forgot to close | `trap`, or one that a colleague could type by mistake |
| **what it can do** | nothing. Its password is long, random, and nobody keeps it | something real *so that they believe it*: you have made them a present |
| **alert** | **one** attempt, good or bad. Nobody has a reason to be there | *many failures*: a careful thief tries once |

You know how to write the third one from **One Place for Every Log**.

[[canary]]

## Back to the taxi

It is 23:20. The laptop of Nina is not encrypted, and in it were her password for the shop panel, the data of 120 customers, and her open sessions. The taxi company does not answer the phone.

In **The Worst Morning** you saw that there is a clock of 72 hours when there are personal data. If the disk is well encrypted, usually nobody is in danger, and the story ends with buying another laptop. That is what the word **no** of the inventory was worth.

[[friday]]

## What you can do now

You know what is in each hand, what a lost disk says, how its keys work and how it is made to be quiet for ever. You can tell an antivirus from an EDR and an XDR, choose which computer to isolate, give the right order to a lost phone, and put a trap that hardly ever rings for nothing.

Do it for real tonight, because it takes two minutes: look whether the disk of **your** computer is encrypted (on a Mac, *System Settings*, *Privacy & Security*, *FileVault*), and keep the rescue key where you can find it without that computer.

Write your five lines in the notebook. Next comes a real morning of this job, with everything at the same time: **A Queue of Forty Alerts**. And whenever you feel ready, the exam of the stage is a weekend on call, alone: **Gate 4: The Long Weekend**.
