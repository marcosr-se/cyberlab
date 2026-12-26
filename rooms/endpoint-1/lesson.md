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

## The phone in your pocket

Phones belong to the person or to the company, and that changes what you may do:

| | Whose is it? | What the company controls |
|---|---|---|
| **BYOD** (*bring your own device*) | yours | only a separate box, with the mail and the files of work |
| **COPE** (*company owned, personally enabled*) | the company's, and you may use it for your things | everything, and it has to tell you |

The program that gives the orders is called **MDM** (*Mobile Device Management*): it asks for a PIN, checks that the system is up to date, chooses which applications there are, and can delete from far away.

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

## A file that nobody should open

All the alarms have the same problem: among a thousand good things, find the bad one. There is a way to turn it round. Put something where **nobody has a reason to go**. If somebody touches it, you do not have to wonder.

It is called a **honeypot** when it is a machine, a **honeyfile** when it is a file, and a **honeytoken** when it is a piece of data, such as a password or a key that opens nothing. A false account is a **decoy account**. Outside the exams, many people say *honeytoken* for the last three. Ada put a file, with false passwords inside:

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

## Back to the taxi

It is 23:20. The laptop of Nina is not encrypted, and in it were her password for the shop panel, the data of 120 customers, and her open sessions. The taxi company does not answer the phone.

In **The Worst Morning** you saw that there is a clock of 72 hours when there are personal data. If the disk is well encrypted, usually nobody is in danger, and the story ends with buying another laptop. That is what the word **no** of the inventory was worth.

[[friday]]

## What you can do now

You know what is in each hand, what a lost disk says, how its keys work and how it is made to be quiet for ever. You can tell an antivirus from an EDR, choose which computer to isolate, and put a trap that hardly ever rings for nothing.

Do it for real tonight, because it takes two minutes: look whether the disk of **your** computer is encrypted (on a Mac, *System Settings*, *Privacy & Security*, *FileVault*), and keep the rescue key where you can find it without that computer.

Write your five lines in the notebook. Next comes a real morning of this job, with everything at the same time: **A Queue of Forty Alerts**. And whenever you feel ready, the exam of the stage is a weekend on call, alone: **Gate 4: The Long Weekend**.
