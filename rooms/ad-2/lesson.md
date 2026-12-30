## The computer that was left out

In **Locking Down Windows** you repaired twenty computers and two servers. One was left out, `DC-1`, the one that keeps the directory. Ada opened the list of the accounts of the programs, and saw the dates of their passwords.

```
 2014  a program needs an account      ───► "give it any password, I will change it later"
 2016  it does not have enough power   ───► "make it an administrator, and look at it on Monday"
 2027  today is Friday                 ───► both of them are still there
```

People change their computer, their department and their company. The account of a program stays in its corner for thirteen years, with the same password, and nobody goes on holiday from it.

In this room you look after the passwords and the tickets of a company, **from the side of who guards them**: what is badly set, what it lets happen, how it is closed, and which line it writes. How somebody abuses it is not here. To close a door you need to know that it is open.

> **How this room works.** The directory of Lantern is exported to tables, and there is one day of the events of `DC-1`. The company is invented. The events, their fields and their numbers are the ones of Windows. A real domain controller writes hundreds of thousands of lines in a day, and here there are some more than two hundred.

Today is **Friday 5 February 2027**. Press **Start machine**, open PowerShell and go to the folder:

```run
pwsh
cd domain
Get-ChildItem
```

## Two ways of saying who you are

Nina types her password once, and opens twenty things. There are two ways of doing that, one old and one good:

```
 NTLM  (the nineties)

  Nina ──"I am nina"──► SRV-FILES ──"is this answer good?"──► DC-1
                                  ◄──────── yes ─────────────

 KERBEROS

  Nina ── a proof, with the time of now ─────────► DC-1
       ◄─ 1. a ticket to come in, for today ──────
       ── "I want to go to SRV-FILES" + ticket 1 ─►
       ◄─ 2. a ticket for a service ──────────────
       ── ticket 2 ──► SRV-FILES                    it opens it with its own key
```

You know the second one from **The Company Directory**. Now its two tickets have a name:

| Ticket | It says | It is closed with the key of… |
|---|---|---|
| **the ticket to come in** (TGT) | *this is nina, and it is good for ten hours* | an account that is called `krbtgt`, which only DC-1 uses |
| **the ticket for a service** | *this is nina, and she wants SRV-FILES* | the account of that service |

One thing surprises everybody: DC-1 gives a ticket for a service to **any** account that asks. It does not ask *what for?* The service decides later whether Nina may come in. It is made like that, and it is not a mistake. But then, a ticket is only as strong as the key that closes it.

And why is NTLM the old one?

- The record that DC-1 keeps for it is a quick hash with nothing random added. Two people with the same password have the same record. And **who has the record does not need the password**: the record is enough to answer.
- The server never proves to Nina who it is.
- It does not know about second factors.

Microsoft says that nobody should build on it any more. But Windows still uses it by itself when Kerberos cannot work, for example when somebody opens a folder by its number, `\\10.20.0.7`, and not by its name.

[[doors]]

## Who still speaks the old one?

You learnt it in the last room: before you switch something off, you ask who uses it. Here DC-1 knows, because everybody goes through it. Keep its day in a variable:

```run
$e = Import-Csv events.csv
$e.Count
$e | Group-Object Id | Sort-Object Count | Select-Object Count, Name
```

You know 4624 from **Windows Remembers**. These three are only of a domain controller:

| Id | What happened | Fields that matter |
|---|---|---|
| **4768** | somebody asked for the ticket to come in | `TargetUserName`, `IpAddress`, `PreAuthType` |
| **4769** | somebody asked for a ticket for a service | `ServiceName`, `TicketEncryptionType` |
| **4776** | somebody was checked with **NTLM** | `TargetUserName`, `Workstation` |

Look at one of each. A `-` means that this event does not have that field:

```run
$e | Where-Object Id -eq 4768 | Select-Object -First 1 | Format-List TimeCreated, TargetUserName, IpAddress, TicketEncryptionType, PreAuthType, Status
$e | Where-Object Id -eq 4769 | Select-Object -First 1 | Format-List TimeCreated, TargetUserName, ServiceName, IpAddress, TicketEncryptionType, Status
```

Three details of the real ones. In 4769, the account carries the domain behind it: `nina@LANTERN.EXAMPLE`. An address comes as `::ffff:10.20.0.15`, which is a normal IPv4 address in a coat of IPv6. And a name that ends in `$` is a computer.

The type of a ticket says with which kind of key it was closed:

| `TicketEncryptionType` | It is | |
|---|---|---|
| `0x12`, `0x11` | AES, of 256 and of 128 bits | good |
| `0x17` | **RC4** | weak: its key is that same old record of NTLM |
| `0x1`, `0x3` | DES | from another century |

An RC4 ticket of a service with a short password is bad news: whoever asks for it can take it home, and try passwords there, very fast and without anybody seeing it. With AES it is thousands of times slower. With a long random password it is hopeless.

Since 2026, the updates of Microsoft make a DC use only AES, **unless an account says in its settings that it wants RC4**. So the ones that are left are there because somebody wrote it.

> Write these values between quotes: `-eq '0x17'`. Without them, PowerShell reads a number, turns it into 23, and finds nothing. It does not complain.

[[rc4]]

[[ntlm]]

## The accounts of the programs

These are the accounts with which programs work. It is the most forgotten list of a company:

```run
Import-Csv accounts.csv | Where-Object Account -like 'svc-*' | Select-Object Account, PasswordLastSet, PreAuthentication, SupportedEncryptionTypes, Delegation
Import-Csv services.csv
```

There are four things to look at, one for each column.

**The password.** A person chose it in 2015, and everybody who worked here since then has seen it. The good answer is that **nobody knows it**. It is called **gMSA**, a *group managed service account*: the domain makes a very long password, changes it every 30 days, and only gives it to the computers of the list. Not all programs can use one. For the others, a long random password, and a date to change it.

**The proof.** In the drawing, Nina sends a proof before DC-1 answers. That is **pre-authentication**. There is a box, *Do not require Kerberos preauthentication*, which some very old programs needed. With it, DC-1 gives an answer that is closed with the key of that account to whoever asks, and that answer can also be taken home. In the events it is a 4768 with `PreAuthType` `0`. The normal value is `2`.

**The kind of key.** The setting is one number, the sum of what the account accepts:

| `SupportedEncryptionTypes` | It accepts |
|---|---|
| `0x18` | AES of 128 and 256 bits. This is the good one |
| `0x1C` | the same, and RC4 |
| `0x4` | only RC4 |

Change the password too: an account with a very old one may not have a key for AES yet, and with the new password Windows makes it.

**Delegation.** The web page of the orders opens files **in the name of whoever is looking at it**: if Nina asks, it goes to the shared folders as Nina. That is a service that acts for other people, and it is a very big permission:

| `Delegation` | It means |
|---|---|
| `None` | it only acts for itself. Almost all of them |
| `Only cifs/SRV-FILES` | for others, but only towards the shared folders (`cifs`) of that server |
| `Any service` | for **anybody** who visits it, and **anywhere** |

With the last one, on the day when an administrator opens that page, the page can be the administrator. There are accounts that nobody may act for: they have the box *Account is sensitive and cannot be delegated*. The administrators need it.

The last two columns of `services.csv` say what each program can do and what it needs. Open `accounts.csv` with `nano`. When you have written a new password, or a gMSA, the date is the one of today. And let a Monday go by:

```run
try-monday services
```

[[services]]

On a real domain, a gMSA is a new account, and the program changes from one to the other. Do it with one program, look at it for a week, and then do the next one.

## Administrators who go for a walk

When somebody logs in on a computer, something of them stays in its memory: tickets, keys. An administrator of that computer can get to it. So this is the question: **where does the most powerful account of the company log in?**

```
 TIER 0   DC-1, SYNC-1, ADMIN-1    what controls everybody       Domain Admins
 ─────────────────────────────── nobody goes down from here ──────────────────
 TIER 1   the servers, ADMIN-2     what the company works with   Server Admins
 ─────────────────────────────── nobody goes down from here ──────────────────
 TIER 2   the computers of people  where the bad emails arrive   IT Support
```

An account of one tier never logs in on a lower one. That is the whole idea. The name *tier 0* is the one that everybody uses. (Microsoft has a newer drawing with the cloud inside, and calls that floor the *control plane*.)

So Ada has three accounts, and it is not a mania:

| Account | For |
|---|---|
| `ada` | her mail, her work, and helping the people of the office |
| `ada-srv` | the servers |
| `ada-admin` | the domain, and only from `ADMIN-1` |

`ADMIN-1` is a **privileged access workstation**: a computer without mail and without browsing, which is only used for this.

And there is a group for the big accounts, **Protected Users**. Whoever is inside cannot use NTLM or RC4, nobody can act for them, their ticket lasts four hours, and Windows does not keep their password in memory. Two warnings from Microsoft: **never** put in it the account of a service or of a computer, and try it with one person before you put in all the administrators. The account for emergencies stays out.

The rule has been on paper since Christmas. `computers.csv` has the tier of each computer. (`SRV-WEB` and `SYNC-1` arrived in January.) In `$e` you can see who follows it:

```run
Import-Csv computers.csv
$e | Where-Object Id -eq 4768 | Where-Object TargetUserName -like '*-srv' | Select-Object TimeCreated, TargetUserName, IpAddress
```

[[tier]]

## Power that is on no list

In **The Company Directory** you learnt to ask *who can **become** an administrator?* Here are two more answers, and they are the quiet ones.

**Who can copy the whole directory.** With two domain controllers, one has to copy everything from the other, also the records of the passwords. For that there is a permission, **Replicating Directory Changes All**. Who has it can ask for the record of anybody, from any computer, and without touching DC-1.

| Who has it | Is it right? |
|---|---|
| `Domain Controllers`, `Administrators` | yes |
| `MSOL_…` | yes, if the company uses the cloud of Microsoft. It is the account of the program that carries the accounts there. Its computer, `SYNC-1`, is of tier 0 too |
| anybody else | ask today |

**Who can ask for a certificate.** You know from **Hashes, Keys and Certificates** that a certificate says who somebody is. Many companies have their own authority, inside the domain, and with one of its certificates a person can log in without a password. The rules of each kind are in a **template**. This is a list to review, line by line:

| Look at | The bad answer |
|---|---|
| who can ask for it | all the `Domain Users`… |
| who writes the name inside | …*Supply in the request*: whoever asks writes the name that they want… |
| what it is for | …to prove that you are **a person**… |
| does somebody have to say yes | …and nobody |

One of them alone can be right. The four together mean that anybody can ask for a card with the name of an administrator.

`try-monday power` looks at four files: `members.csv` (who is in each group), `rights.csv`, `templates.csv` and `logon.csv` (on which tiers each group may log in). Ada has already decided the names: in `Domain Admins`, only `Administrator`, `ada-admin` and `carla-admin`.

```run
Import-Csv logon.csv
try-monday power
```

[[power]]

## The key of all the tickets

There is an account in every domain that nobody has ever used. It is `krbtgt`, it is closed, and with its key DC-1 closes all the tickets to come in. If somebody has that key, they can write a ticket for anybody.

So its password has to change: twice a year, and at once if somebody was inside DC-1. In many companies it is from the day when the domain was born.

It has one strange thing. DC-1 remembers the **last two** passwords of this account, so that the tickets of this morning go on working:

```
              now     before
  Monday       A        –
  1st change   B        A       ◄── a ticket made with A still comes in
  2nd change   C        B       ◄── now A does not open anything
```

And between the two changes, you wait for more than ten hours, which is how long a ticket lives.

[[twice]]

## What is normal

A detective who does not know the street cannot see who is a stranger. This is what a domain controller says all day, and what deserves a question:

| Id | It is normal | It deserves a question |
|---|---|---|
| **4768** ticket to come in | each person, in the morning, from their computer | `PreAuthType` `0` · an administrator from the wrong computer |
| **4769** ticket for a service | two or three services for each person | `0x17` · many different services in one minute |
| **4771** the proof was wrong, `Status` `0x18` | one, and then a good one: a finger that slipped | the same address with many accounts |
| **4776** NTLM | the ones on your list | anybody who is not on it |
| **4624** came in | `LogonType` `3`, `Kerberos` | `NTLM V1` in `LmPackageName` |
| **4662** something was done to an object of the directory | the account of the cloud, all day long | in `Properties`, `{1131f6ad-9c07-11d1-f79f-00c04fc2dcd2}`, by anybody else |
| **4738** an account was changed | you, when you change it | in `UserAccountControl`, *Don't Require Preauth - Enabled* |
| **4728**, **4732** somebody entered a group (a global one, a local one) | somebody new | a big group, at any time |

That long number is the name with which Windows writes *Replicating Directory Changes All*. And 4662 only appears if you have asked Windows to watch that object.

A stranger is often seen by counting **different** things, and not many things. These are the services that Ada opened, each one once:

```run
$e | Where-Object Id -eq 4769 | Where-Object TargetUserName -like 'ada@*' | Select-Object TargetUserName, ServiceName -Unique
```

And there is a line that is worth more than all of them. In **The Laptop in the Taxi** you put a trap in a folder. Here there is one too, an account with a name that a thief wants. No program uses it, so nobody has a reason to ask for a ticket for it:

```run
Get-Content traps.txt
```

[[odd]]

[[where]]

## One week of Ada

You have seen nine or ten things. Ada has one week, and the company cannot stop. She also has the shop, the telephone and a printer with opinions. What does she do first?

[[week]]

## What you can do now

You can say what a ticket is and who closes it, and find who still uses the old ways before you switch them off. You can leave the accounts of the programs with what they need, keep the big accounts in their tier, and look for power in the places that no list of administrators shows. And in a day of events you know what a normal person looks like.

Look at what repaired the most: dates, one checkbox, a group with three names. Almost everything in this room is free, and it is in Windows since many years ago.

Write your five lines in the notebook. One of those accounts takes the whole directory to the cloud of Microsoft every two minutes. Go after it: it leads to **The Office in the Cloud**. And if you want to touch a domain that is alive before that, next comes **A Domain That Answers**.
