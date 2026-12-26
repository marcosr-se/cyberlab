## One list for the whole company

In **Windows for Linux People** you looked at **one** computer, with its own list of accounts. Lantern has twenty computers, and tomorrow somebody new starts. Do we write their name twenty times? And when they leave, does somebody remember the twenty?

So companies keep **one** list, in one place, and all the computers ask it. On Windows it is called **Active Directory**, or AD:

```
 BEFORE                              WITH A DIRECTORY

 PC 1 ── its own list                PC 1 ──┐
 PC 2 ── its own list                PC 2 ──┼──►  DC-1, the domain controller
 PC 3 ── its own list                PC 3 ──┘     one list: people, groups, computers, rules
```

| Word | It is |
|---|---|
| **domain** | everything that shares one list. This one is called `lantern.example` |
| **domain controller**, or DC | the server that keeps the list and answers |

There is one in almost every company with more than a few computers. (In the cloud, Microsoft has a cousin of it, called **Entra ID**. Many companies use both.)

Ada looks after the servers of Lantern, and she has a job for you: *in January somebody comes to look at who can do what. I have a paper with the names. Tell me if the directory says the same.*

> **How this room works.** A real domain does not fit in this lab. You have an invented one, and the real PowerShell with a small copy of eight commands of Microsoft. They are written the same, and show the same, as on a real domain.

Press **Start machine**, open PowerShell and go to the folder of the job:

```run
pwsh
cd office
Get-ChildItem
```

## The long name

This is the account of Ada:

```run
Get-ADUser ada
```

You know the `SID`, the number that is the real name of an account. The new one is the first line, `DistinguishedName`. It is an address, and you read it from right to left, like the one of a website:

```
 CN=Ada Marin , OU=IT , DC=lantern,DC=example
 └── who ───┘  └ where┘ └──── the domain ───┘
```

An **OU**, or *organisational unit*, is a folder of the directory. One can be inside another:

```
 lantern.example
 ├── Domain Controllers      DC-1
 ├── IT                      Ada, Carla, the servers
 ├── Office                  Vera
 │   ├── Reception
 │   └── Accounting
 └── Warehouse
```

Do not mix it up with a group. An OU says **where** an account is, and it is only in one. A group says **what it can open**, and it can be in twenty.

[[ou]]

## One password, many doors

Nina logs in once in the morning. Then she opens the shared folder, the printer and the calendar, and nobody asks for her password again. This is why:

```
 NINA'S COMPUTER                 DC-1                        SRV-FILES

  "I am nina"        ─────────►  checks it
                     ◄─────────  a ticket for today
  "I want to go to
   SRV-FILES"        ─────────►  looks at the ticket
                     ◄─────────  a ticket for SRV-FILES,
                                 closed with a key that only
                                 DC-1 and SRV-FILES have
  shows the ticket   ─────────────────────────────────────►  opens it: "it is nina,
                                                              and these are her groups"
```

This is called **Kerberos**. Three things of it are useful every day:

- **Her password never travels.** Her computer uses it to prove that it knows it.
- **The ticket has the groups inside.** If you take Nina out of a group at eleven, her ticket still says the old thing until she logs in again.
- **It needs the clocks to agree.** With more than five minutes of difference, nobody gets in. It is a famous Monday morning.

[[ticket]]

## The computer that knows everybody

To check Nina, DC-1 needs something to compare with. So it keeps a record of the password of **every** person, and the key of every computer.

| If somebody takes… | they have… |
|---|---|
| the laptop of the reception | what is on that laptop |
| `SRV-FILES` | the shared files |
| `DC-1` | the records of everybody, and the power to invent a ticket for anybody |

That is why a domain controller does only that. Nobody reads the email on it, nobody installs a small program there, and its copies are looked after like the machine itself.

[[prize]]

## Groups inside groups

Every domain has a group called **Domain Admins**. Whoever is in it controls all the computers and all the accounts. (In a Windows in Spanish it is *Admins. del dominio*. The name changes, but its SID always ends in `512`.)

A group can have people inside, and also **other groups**. Look at one that is not dangerous. Its name has a space, so it goes in quotes:

```run
Get-ADGroupMember 'Office Folder' | Select-Object Name, ObjectClass
```

There is one person and two groups. Who can really open that folder? With `-Recursive`, PowerShell opens the groups, and the groups inside those, and shows only the people at the end:

```run
Get-ADGroupMember 'Office Folder' -Recursive | Select-Object Name, SamAccountName
```

`SamAccountName` is the short name, the one that people write to log in.

It is a good idea, and it is also how power goes to places where nobody looks. Somebody puts a group inside another one *only for this week*, and three years later it is still there.

[[hidden]]

## Put the list right

These two commands change a group:

| Command | What it does |
|---|---|
| `Add-ADGroupMember 'GROUP' -Members NAME` | puts somebody in |
| `Remove-ADGroupMember 'GROUP' -Members NAME` | takes somebody out. It asks *Are you sure?*, and `Y` is yes |

`NAME` is the `SamAccountName` of a person, or a group. If it has spaces, it needs quotes too.

There is a rule for the groups with a lot of power: **people with their names, and no groups inside**. Then the list says the truth in one look, and nobody gets in through a side door.

Before you take a group out, ask who needed it. Somebody honest may be there because of it.

[[people]]

The person whom you have taken out keeps the old power until they log out, because their ticket was made before. If it is urgent, do not wait until tomorrow.

## The day when somebody leaves

Somebody leaves the company, and nobody tells IT. It happens everywhere. Their account goes on working, and no person is looking at it any more: if somebody else uses it, who will notice?

| Command | What it does |
|---|---|
| `Get-ADUser -Filter *` | all the accounts |
| `Disable-ADAccount NAME` | closes one. Everything stays, but nobody can log in with it |
| `Enable-ADAccount NAME` | opens it again |

Why close it, and not delete it? Because the permissions of its files have the SID, and not the name. If you delete the account, those files belong to a number that nobody knows, and a new account with the same name is **another** person for Windows. So first you close it, and some months later you delete it.

The accounts that are open now:

```run
Get-ADUser -Filter * | Where-Object Enabled -eq True | Select-Object Name, SamAccountName
```

For the closed ones, write `-ne True`. (Here `Enabled` is not a text but a real *true* or *false*, and `-eq False` does not do what it seems.)

The people who pay the salaries have given you `left.csv`, with who has left this autumn.

[[leavers]]

## Rules for all the computers

The directory does not only have names. It also has **rules**, and it sends them to the computers: after how many minutes the screen locks, or if a USB stick can be used. This is **Group Policy**, and each set of rules is a **policy**.

A policy hangs from the domain or from an OU, and it goes down to everything below:

```
 lantern.example    ◄── policy "Everybody":  sound = on    wallpaper = lamp
 └── Office         ◄── policy "Office":     sound = off
     └── Reception

 a computer of Reception has:   sound = off       the nearest one wins
                                wallpaper = lamp  nobody nearer says anything about it
```

The computers ask for their rules when they start, and again about every hour and a half. So one line that is changed here is in the whole company before lunch. That is excellent when the line is good.

`policies.csv` has all the policies of Lantern: where each one hangs (`LinkedTo`), and what it says.

[[screen]]

## Power with another name

*Who are the administrators?* is only half of the question. The other half is: **who can become one?**

The directory lets you give small pieces of power. The people of support can change a password without being Domain Admins, and that is good. But some pieces are bigger than they look:

| Somebody can… | So they can also… |
|---|---|
| change the password of a person | be that person tomorrow |
| change the members of a group | put themselves in it |
| change a policy | decide what happens on **every** computer that it reaches |

The last one is the one that people forget. If a policy hangs from the domain, it also reaches DC-1.

`rights.csv` has these permissions: which group, what it can do, and over what. When you read a line, ask two things: *is it only for reading?*, and *how far does it reach?*

[[helper]]

## Computers that nobody looks at

Computers have an account too, and their OU, and their own password. So the directory is also the best list of what a company has. By default you see only a few fields. You ask for one more with `-Properties`:

```run
Get-ADComputer SRV-FILES -Properties OperatingSystem
```

Each Windows has a day when Microsoft stops repairing it. After that day, every new flaw stays open for ever:

| System | The last repairs |
|---|---|
| Windows 7 | 14 January 2020 |
| Windows 10 | 14 October 2025, and later only for who pays for more time |
| Windows 11 | it is still alive: each version, for some years |

There is almost always one old computer, and there is almost always a reason: *it is the only one that works with the machine of the labels*. The reason can be good. Then the computer goes to a network of its own, and somebody writes down until when.

[[old]]

## What you can do now

You can read a directory: where somebody is, what they can open, and who has the real power behind the names. You have left the most important group with three names on it, and the people who left are out.

Look again at your job. You did not need any strange tool. The flaws were in a list that anybody in the company can read, and nobody had read it for years. Reading it once a month is one of the cheapest defences that exist.

Write your five lines in the notebook. The computers of that directory have their own list of things to close, in **Locking Down Windows**. If you have not done it yet, go to **Windows Remembers**: what Windows writes down when somebody uses one of these accounts at three in the morning. And the whole life of an account, from the first day to the last one, is in **Who Still Has a Key?**
