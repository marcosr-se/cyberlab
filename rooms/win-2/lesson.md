## Question nine

A chain of hotels wants four hundred lamps. Before it signs, it sends a form with fourteen questions. Question nine: *Do you harden your Windows computers?* Vera, the director, wrote *yes*. Ada read it on the tram, and got off at the next stop.

Nobody lied. It is only that nobody ever looked. A computer comes out of its box quite closed, and then this happens:

```
 2019  "the old scanner does not work"      ───► an old protocol, switched on for ALL
 2021  "this window asks me all day"        ───► a protection, switched off for ALL
 2023  "the folder does not open"           ───► everybody can write in it
 2027  "do you harden your computers?"      ───► yes
```

Each line solved a problem in five minutes. None of them had a last day.

Today is **Monday 4 January 2027**. Lantern has twenty Windows computers and two servers, `SRV-FILES` and `SRV-COPIES`. (`DC-1`, the one that keeps the directory, has a room of its own: the next one.)

> **How this room works.** You have the settings of those computers, exported to tables, as in **The Company Directory**. The company is invented. The names of the settings are the ones of Windows, some of them a little shorter. You repair the tables, and a small program lets a Monday go by with them.

Press **Start machine**, open PowerShell and go to the folder:

```run
pwsh
cd audit
Get-ChildItem
```

## Two locks on one folder

A shared folder has **two** lists of permissions, one behind the other:

```
 Nina, at her computer                       SRV-FILES
                         ┌───────────────┐   ┌───────────────┐
  \\SRV-FILES\Orders ──► │  the SHARE    │──►│  NTFS         │──► the files
                         │  who comes in │   │  who opens    │
                         │  through here │   │  this folder  │
                         └───────────────┘   └───────────────┘
                          only from the       always, also for whoever
                          network             sits at the server
```

**NTFS** is the way in which Windows keeps files on a disk. Through the network you pass both locks, so **the one that gives less wins**. Inside one lock it is the other way round: if you are on two lines, you have the sum of them.

| How much | In the share | In NTFS |
|---|---|---|
| look | `Read` | `Read & execute` |
| look, write and delete | `Change` | `Modify` |
| that, and also change the permissions | `Full Control` | `Full control` |

Now, two names that are not of a person:

| Name | Who is it |
|---|---|
| `Everyone` | everybody, also the guest |
| `Authenticated Users` | whoever has shown who they are: **all** the accounts and computers of the domain, and not the guest |

The second one sounds serious. In a company it means *anybody who works here, and whoever steals the password of any of them*.

Look at one folder:

```run
Import-Csv permissions.csv | Where-Object Folder -like '*Catalogue' | Select-Object Layer, Account, Right
```

NTFS lets anybody write in it. But the share only lets them read, and only Design can change. So through the network the catalogue is well closed. Many people leave the share wide open and do the work in NTFS. That is also fine: one good lock is enough.

[[share]]

On a real Windows, `icacls FOLDER` shows the second lock. `(M)` is *Modify*, `(F)` is *Full control* and `(RX)` is *Read & execute*:

```
D:\Shares\Catalogue NT AUTHORITY\Authenticated Users:(OI)(CI)(M)
                    BUILTIN\Administrators:(I)(OI)(CI)(F)
```

The `(I)` means **inherited**: the line comes from the folder above. `(OI)(CI)` means that the files and folders inside will inherit it. In your table that is the column `ComesFrom`.

## Who is the boss of this computer?

In **Windows for Linux People** you saw the group `Administrators`: they can do everything on their computer. The rest are **standard users**. They work, print and write, and they cannot change the computer for the others.

And then there is the window that turns the screen dark and asks *Do you want to allow this app to make changes to your device?* It is **UAC**, *User Account Control*. This is what it does:

```
 an ADMINISTRATOR logs in ──► two passes:  a small one, for everything
                                           a big one, in a drawer
                                           UAC asks before it opens the drawer: Yes / No

 a STANDARD user logs in  ──► one pass:    the small one
                                           UAC asks for the password of somebody else
```

So it is a good brake. Nothing gets the big pass in silence. But it is not a wall: the big pass is there, one click away, and people click. Microsoft puts it in its list of *extra layers*, and not in its list of security borders.

The wall is another thing: **not being an administrator**. For the two times a year that something has to be installed, there is IT.

[[uac]]

## A service that anybody can change

A service starts by itself, and with some account. That account says how much is lost if the service does what somebody else wants:

| Account | How much power | For |
|---|---|---|
| `LocalSystem` | all of this computer | very few things |
| `NT AUTHORITY\LocalService`, `NT AUTHORITY\NetworkService` | little | parts of Windows |
| `NT SERVICE\NAME` | little, and only for this service. Windows makes it, and there is no password to look after | almost any program that you install |

Then, two doors. If an account that is not of an administrator can go through one of them, it has the power of the service:

| The door | How it is seen | How it is closed |
|---|---|---|
| **the folder** of its program | in NTFS, somebody has `Modify` | `Read & execute` for everybody who is not IT |
| **the settings** of the service: which program it starts | in the permissions of the service itself | only `Administrators` and `SYSTEM` |

The first one has a boring cause. `C:\Program Files` is closed for standard users. But a folder that somebody makes straight under `C:\` inherits a line of the disk: `Authenticated Users`, `Modify`. The installer of a cheap program does exactly that.

```run
Import-Csv services.csv | Select-Object Service, StartName, Folder
```

(In `services.csv` you have a few services, and not the two hundred of a real computer. The folder `C:\Windows` is closed, and it is not in the other table.)

[[service]]

There are also single powers, called **privileges**, that are given one by one. The program of the copies needs *Back up files and directories*: it can read **every** file, whatever its lock says. Whoever has *Debug programs* can look inside the memory of the others. In an audit, ask who has them. The answer should be short.

## Close them, and let a Monday go by

You are going to repair two files, with `nano` and without leaving PowerShell:

| File | What you change |
|---|---|
| `permissions.csv` | the lines that give too much. You can change the `Right`, delete the line, or add one |
| `services.csv` | the column `CanChangeSettings` |

In `nano`, Control+K deletes the whole line where you are. A new line has five values, like the others, and `here` in the last one.

And who needs each folder? It is not guessed, and it is not asked to the folder. Ada went to each table with a coffee:

```run
Import-Csv needs.csv
```

After each change, this program of the lab lets a Monday go by with your files:

```run
try-monday locks
```

`WORKS` is a person who can work. `BROKEN` is a telephone that rings. The last line says how many locks are too open, and not which ones.

[[locks]]

On paper you only delete a line that is inherited. On a real folder it comes back, because it comes from above. First you tell the folder to stop inheriting, and to keep a copy of the lines. Then you delete.

## Updates, and the wall of the café

Two things that sound boring, and that stop more trouble than all the rest.

**Updates.** Microsoft repairs Windows on the second Tuesday of each month. The day after, half the world is reading what was wrong. So you do not wait for a month, and you do not give it to everybody on the same day either:

```
 Tuesday          Wednesday to Friday              the next Monday
 it comes out ──► three computers of different ──► everybody, with a day
                  teams, and nobody cries          by which it has to restart
```

**The firewall.** A Windows computer has three, and it chooses one by the network where it is:

| Profile | When | What may come in |
|---|---|---|
| **Domain** | it can see its domain controller | what IT needs |
| **Private** | a network that somebody called private | a little |
| **Public** | the café, the hotel, the airport, and any network that it does not know | **nothing** |

If the public one lets things in, the laptop of Vera offers its shared folders to the whole hotel.

## A picture of how it must be

Windows has more than three thousand settings. Nobody decides them one by one. You take a list that somebody has thought about, and change what you need. That is a **baseline**:

| Who makes it | What it is like |
|---|---|
| **Microsoft Security Baselines** | free, one for each version of Windows, ready to load as a group policy. They come with a tool that compares, *Policy Analyzer* |
| **CIS Benchmarks** | the ones that you know from **Locking Down Linux**, with the reason for each line, and two levels |

Ours is small, ten lines. `baseline.csv` is how it must be, and `policy.csv` is what the computers receive today. This compares them:

```run
Compare-Object (Import-Csv baseline.csv) (Import-Csv policy.csv) -Property Setting, Value
```

The round brackets mean *do this first*, as in Java. In the last column, `<=` is only in the first file, and `=>` only in the second one. So each setting that is different comes out twice: how it should be, and how it is.

Read what they say, but do not touch them yet. If you copied one list over the other, two people of Lantern could not work this afternoon.

## What has moved since November

A good list today is not a good list in March. Somebody changes one thing on one computer, and nobody writes it down. It is called **drift**. So a program takes a photo of the settings of each computer, every month:

```run
Import-Csv december.csv | Where-Object Computer -eq SRV-FILES
```

You know how to compare two files. And with `-Unique`, `Select-Object` removes the repeated ones. For example, all the settings that there are in the photo:

```run
Import-Csv december.csv | Select-Object Setting -Unique
```

[[drift]]

To change is not a mistake. What matters is whether somebody asked for it, and for how long. The book is `requests.csv`:

```run
Import-Csv requests.csv | Format-List
```

(`Format-List` puts one field on each line. It is comfortable with long texts.)

[[nobody]]

To look once a month is good. But a door that is opened on the 2nd stays open until the photo of the 1st. The next idea is a program that does not only look: every half an hour it compares each computer with a file, and **puts back** what has moved. This is **desired state management**: you do not write *what to do*, you write *how it must be*.

```
 the file: how it must be ──► compare ──► the same?     nothing
        ▲                        ▲    ──► different?    put it back, and write it down
        │                        └──────── again, in 30 minutes
        └── the only place where a change is made
```

Group Policy already does a part of this, about every hour and a half. *PowerShell DSC*, *Ansible* and *Puppet* are well-known programs for the rest.

It has one price. If somebody changes a computer by hand, **also with a good reason**, half an hour later the change is gone. So the good changes go into the file first.

At 10:30 the program is going to pass over four computers:

| | In the file | On the computer | What the book says |
|---|---|---|---|
| **A** | remote desktop: off | on | nothing |
| **B** | firewall: on | on | nothing |
| **C** | screen lock: 10 minutes | 30 minutes | approved this morning: 30 minutes for the screen of the workshop, until 20 January |
| **D** | SMBv1: off, since yesterday | on | it was switched off yesterday |

[[state]]

## A guard who was told to look away

**Microsoft Defender** is the antivirus that comes with Windows. It has three parts that an audit always looks at:

| Part | What it is | What goes wrong |
|---|---|---|
| **exclusions** | folders that it does not look at | somebody adds one for an afternoon, and it stays for years |
| **tamper protection** | programs and commands cannot switch the guard off, not even with the rights of an administrator. If the company manages it from its console, a person in front of the computer cannot either | it is switched off to repair something, and nobody switches it on again |
| **attack surface reduction**, or ASR | rules against things that honest programs almost never do | nobody has heard of them |

An exclusion is a place where anything can live in peace. It has to be small, with a reason, and never a folder where everybody writes. Look for all of them, and compare with November:

```run
Import-Csv december.csv | Where-Object Setting -eq 'Defender exclusions' | Where-Object Value -ne none
Import-Csv november.csv | Where-Object Setting -eq 'Defender exclusions' | Where-Object Value -ne none
```

`C:\Temp` was already there in November. That is why it did not come out before: **comparing with last month does not show what was already wrong last month**. For that you compare with how it must be.

An ASR rule has three positions: `Block`, `Audit` (it only writes down what it *would* have stopped) and `Warn`. A famous one says that Word and Excel do not start other programs. It stops most of the documents with a surprise. And also this:

```run
Import-Csv asr-audit.csv | Format-List Time, Id, Computer, Parent, Program
```

It is a sheet of accounts, made in 2016, which opens another program of the company. Nobody remembered it.

Windows writes down everything that happens with a number for each kind of thing. You will learn to ask those records in **Windows Remembers**. For today, four from Defender:

| Id | What happened |
|---|---|
| **1121** | an ASR rule stopped something |
| **1122** | an ASR rule in `Audit` would have stopped it |
| **5007** | somebody changed the settings, for example a new exclusion |
| **5013** | tamper protection did not let somebody change them |

## Which programs may start

An antivirus asks *is this one bad?* The other way of thinking asks *is this one of ours?*, and the rest does not start. It is **application control**, and Windows has two:

| | |
|---|---|
| **AppLocker** | the older one. Easy, and with different rules for different groups. Microsoft calls it an extra layer |
| **App Control for Business** (it was called WDAC) | the strong one, for the whole computer. It takes more work |

And how do you say *ours*? There are three ways:

| The rule looks at | It is like | When the program is updated |
|---|---|---|
| **the publisher**: who signed it | the passport | it goes on working |
| **the hash** of the file | the fingerprint | you need a new rule |
| **the path**: where it is | *he was inside, so he must work here* | it goes on working |

The path is the easiest one, and the weak one: it does not look at the program at all. If inside an allowed folder there is **one** place where everybody can write, whatever somebody puts there is *ours*. You have just closed two folders like that.

Until now, *ours* is an **allow list**: nothing starts, except what is on it. The opposite is a **block list** (or *deny list*): everything starts, except what is on it.

| | Block list | Allow list |
|---|---|---|
| Something new, that nobody knows | **starts** | does not start |
| Work to begin | five minutes | weeks of audit |
| When it is wrong | you do not notice | the telephone rings |
| It is enough when | you know exactly what you do not want, and the computer needs freedom | the computer always does the same: a till, a server |

Many companies use both. Windows itself brings a block list, with drivers that have known flaws.

This is a small block list of Lantern, and what tried to start in the workshop last week:

```
BLOCKED    the hash of  freegame 3.1
           the name     coins.exe
           the publisher  Cheap Toolbar Inc

A   freegame 3.1
B   freegame 3.2                              it came out on Thursday
C   notes.exe                                 it is coins.exe, with another name
D   toolbar.exe, signed by Cheap Toolbar Inc
E   labels.exe, signed by Lantern
```

[[lists]]

Here you also start in audit. AppLocker writes **8003** for what it would have stopped, and **8004** for what it stopped.

[[rule]]

## One key for twenty computers

When Lantern bought the computers, somebody prepared one, and copied it twenty times. So the account `Administrator` of each one has **the same password**. Whoever learns it on the computer of the reception has the other nineteen.

To write twenty different ones in a notebook is not the answer. The answer is **Windows LAPS**, which is already inside Windows:

```
 each computer ──► invents a long password for its own administrator
               ──► keeps it in the directory, where only IT can read it
               ──► changes it every 30 days
```

Ada needs the one of `DESIGN-2`? She asks the directory for it, and there it is. Afterwards, the computer makes a new one. The setting says where to keep them: `Active Directory`.

Programs have the same problem. The copies of three servers run with one account, and its password has been the same since 2019, because to change it you must visit the three. For them there is the **group managed service account** (**gMSA**): the directory invents a long password, changes it alone, and gives it only to the servers of a list. No person ever knows it.

## Old languages

Computers never forget a language, in case somebody comes who only speaks that one. And whoever attacks always asks to speak the oldest:

| What | Why it is a problem | What can break without it |
|---|---|---|
| **SMBv1**, the shared folders of the eighties | big flaws, and it does not protect the conversation. New Windows computers do not bring it since 2017 | old scanners, printers and boxes with disks |
| **SMB without a signature** | somebody in the middle can change what travels. Windows 11 Pro asks for the signature by default since version 24H2 | old boxes with disks, and folders without a password |
| **LLMNR** and **NetBIOS names** | if the DNS does not know a name, the computer asks aloud: *who is it?* It believes whoever answers | almost nothing, if the DNS is good |
| **NTLM** | an old way of showing who you are. Kerberos is better. Its version 1 is not in the newest Windows any more | what is opened by its number (`\\10.20.0.7`), and devices that are not in the domain |

One name is a trap. To switch LLMNR off, the setting is called *Turn off multicast name resolution*, so `Enabled` means **off**. Read the settings of Windows twice.

And how is an old language switched off? Not on a Friday, and not for everybody:

```
 1. AUDIT     only write down who still speaks it             nobody notices
 2. REPAIR    each one of that list: update, change, replace
 3. PILOT     off for five computers, and wait
 4. EVERYBODY and what cannot change yet: an exception, with an owner and a last day
```

In December Ada did step 1, and nothing else. `SRV-FILES` writes an event **3000** each time that somebody speaks SMBv1:

```run
Import-Csv smb1-audit.csv | Select-Object Id, Server, ClientAddress -Unique
Import-Csv devices.csv | Where-Object Name -like 'SRV*'
```

[[old]]

## The policy of the whole company

Now you have what you needed: what the list says, and who would be left without work. Two files:

| File | How it has to be |
|---|---|
| `policy.csv` | each setting, with the value of `baseline.csv` |
| `exceptions.csv` | one line for each computer that cannot follow it yet |

As in **The Company Directory**, the nearest one wins: an exception for one computer wins over the policy of everybody. A line looks like this, and you do not copy it, because nobody needs it:

```
Computer,Setting,Value,Why,Owner,Until
DESIGN-1,Turn off multicast name resolution,Disabled,an old plotter without a name in the DNS,Mia,2027-01-20
```

An exception is for **one** computer. It has a reason, a person and a last day, thirty days away at most. Without a last day it is not an exception. It is how this room began.

Try as many times as you want:

```run
try-monday policy
```

Look at what it says before you begin: everybody can work. That is the trouble with bad settings. They never ring.

[[policy]]

## Thirty days for a goodbye

You have an exception with the name of a server. In thirty days it has to be gone. That is not done by a setting. It is done by a plan that other people can read.

[[plan]]

## What you can do now

You can say what somebody can really do in a shared folder, and find a service that anybody could change. You can compare a company with how it must be, and with how it was last month, and let a program put it back. You know when a block list is enough, and when it is not. And you can switch an old thing off without the telephone ringing, because you asked first who used it.

Question nine now has a better answer than *yes*: a list, a date, and two exceptions with a name.

Tonight, on your own Windows if you have one: look at whether you work every day as an administrator. If the answer is yes, make a second account for that, and take the power away from the one that reads your mail.

Write your five lines in the notebook. One computer was left out today, the one that knows everybody. Next comes **Tickets and Old Hashes**.
