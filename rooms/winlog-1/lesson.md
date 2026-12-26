## Windows writes everything down with a number

On Linux you look for words. On Windows, each kind of thing that happens has an **event number**. There are hundreds of them, and a defender uses about ten every day:

| Id | What happened |
|---|---|
| **4624** | a good login |
| **4625** | a failed login |
| **4688** | a program started |
| **4720** | somebody created a user |
| **7045** | somebody installed a service |
| **1102** | somebody cleared the log |

(4688 is not always on: companies have to turn it on, and also ask for the command line to be saved.)

[[number]]

## One day in one file

You have the events of 22 December, from twelve invented computers and two servers: `FILES`, with the shared folders, and `REMOTE`, for working from outside. Somebody has already put them together in one file.

> On a real Windows you would ask with `Get-WinEvent`. There, the address or the type of login is inside the text of each event, and you have to take it out first. Here that is already done: each one is a column.

Press **Start machine**. Open PowerShell, as in **Windows for Linux People**, and keep all the events in a variable. That way you read the file only once:

```run
pwsh
cd logs
$e = Import-Csv events.csv
$e.Count
$e | Select-Object -First 3
```

In PowerShell a variable **always** has its `$`, also when you give it a value. `$e.Count` says how many events there are, and `-First 3` keeps the first three.

| Column | What it has |
|---|---|
| `Time`, `Id` | when, and the event number |
| `Computer`, `User` | where, and who |
| `LogonType`, `Address` | only for logins: how, and from which address. A `-` means *at the computer itself* |
| `Process`, `Parent` | only for 4688: the program, and the one that started it |
| `Detail` | the rest: the whole command, or the name of a service |

When you leave PowerShell, `$e` is gone, and you have to read the file again.

## Counting by groups

You already know `Where-Object`, `Sort-Object` and `Select-Object`. Here are three new pieces:

| Piece | What it does |
|---|---|
| `Group-Object User` | makes groups and counts them, like `sort \| uniq -c` |
| `Select-Object A, B -Unique` | removes the repeated ones |
| `Format-List` | shows one field per line, for long texts |

*How many events are there of each kind?* In the result, `Count` is how many there are, and `Name` is the value:

```run
$e | Group-Object Id | Sort-Object Count | Select-Object Count, Name
```

*Which computer does each person work on?* Without `-Unique`, you would see each pair again and again:

```run
$e | Where-Object Id -eq 4688 | Select-Object User, Computer -Unique
```

## Two ways of guessing

```
 BRUTE FORCE                         SPRAYING
 one user, many passwords            many users, one password

 mia ← 1234                          mia  ← Winter2026
 mia ← qwerty                        leo  ← Winter2026
 mia ← mia2026                       sara ← Winter2026
 → the account is blocked            → nobody notices
```

In a company with a thousand people, somebody will have chosen that password.

Windows does not write down the password that was tried. You tell the two apart by counting **users**.

[[spray]]

[[inside]]

## Follow them through the night

Now you have a thread: that address and that user. A login also has a **type**, in the column `LogonType`:

| Type | It means |
|---|---|
| 2 | sitting in front of the computer |
| 3 | through the network, for example to open a shared folder |
| 10 | remote desktop: with the whole screen, from far away |

A good login of type 10, at night and from outside, is one of the most interesting lines that you can find.

[[remote]]

[[service]]

[[clear]]

## A page torn out

You have found a 1102. It is the clumsy way of doing it: the whole log is gone, and there is a line that says so. **Log manipulation** has quieter ways: to stop the service that writes, or to take out only some lines. Then what you see is a hole, the **missing logs** of the exams.

But not every hole is an attack. A computer that is switched off does not write either. Two more numbers help you:

| Id | What happened |
|---|---|
| **1100** | the service that writes the log has stopped. It also happens each time that Windows shuts down normally |
| **4608** | Windows is starting |

And the best witness is the copy that you send to another place, because the attacker cannot reach it so easily. If the computer says *nothing happened*, and the copy has two hundred lines of that same hour, somebody is lying.

This is one night in four computers:

| | Its own log | The copy, in another place |
|---|---|---|
| **A** `PC-03` | `1100` at 19:05, nothing all night, `4608` at 08:10 | the same |
| **B** `FILES` | nothing from 21:40 to 22:15, and no 1100 | 214 events between 21:40 and 22:15 |
| **C** `REMOTE` | its first line is of 22:31, and it is a `1102` | everything since January, up to 22:31 and after |
| **D** `PC-09` | about 300 events each hour, as always | the same |

[[hole]]

## Who started that program?

Event 4688 has the program that started (`Process`) and the one that started it (`Parent`). That relationship says a lot:

```
 explorer.exe ──► WINWORD.EXE              normal: a person opens a document
 WINWORD.EXE  ──► powershell.exe           why would a document need a terminal?
```

[[office]]

## A command in disguise

PowerShell accepts commands written in Base64, after the option `-EncodedCommand`. You know Base64 from **Hashes, Keys and Certificates**: there is no key, so anybody can read it. This line reads one **without running it**:

```run
[Text.Encoding]::Unicode.GetString([Convert]::FromBase64String('SABpAA=='))
```

It prints `Hi`. From the inside to the outside: `FromBase64String` undoes the Base64, and `Unicode.GetString` turns the bytes into text. The `::` calls a static method: in Java it would be `Convert.fromBase64String("…")`.

A real one is long, and the screen cuts it into several lines. Copy all of them: the spaces and the new lines in the middle do not matter.

[[word]]

## Who has locked Mia out?

One more number, and this one rings the telephone of the help desk every Monday. Many companies lock an account after some failures, for example ten. It is called an **account lockout**, and Windows writes it with the number **4740**: which account, and **from which computer** the last failure came (*Caller Computer Name*).

It stops whoever is guessing. It also stops the owner of the account, and most of the time there is no attacker at all. So do not only unlock it. Ask how it happened:

| What you see | What it usually is |
|---|---|
| one account, once, from its own computer in the morning | a person with tired fingers |
| one account, again and again, a short time after it is unlocked. It began when the password changed | a telephone that keeps the **old password**, and tries it alone |
| an account of a program, always at the same hour | a task with the old password inside |
| many accounts in a few minutes, from one strange place | somebody guessing, or somebody who wants to leave everybody outside |

A telephone does not appear with its name. It asks the server of the mail, so the 4740 says the name of **that server**. The next step is the log of the mail, to see which device it was.

These are the 4740 of another week:

| | Account | When | From which computer |
|---|---|---|---|
| **A** | `nina` | Monday, 09:02 | `PC-04`, which is hers |
| **B** | `leo`, `sara`, `omar`, `rosa`, `ivan` | Tuesday, from 03:10 to 03:14 | `KIOSK-2`, the screen of the entrance |
| **C** | `mia` | Friday 17:20, 17:51, 18:22, 18:53 and all the weekend | `MAIL`. She changed her password on Friday at 17:00 |
| **D** | `backup-svc` | every day at 02:00 | `FILES` |

[[lockout]]

## Rules for tomorrow

You have found two attacks by hand. In **Rules That Catch** you learnt what a good rule needs: it finds the attack, and it is quiet on a normal day. This time, plain words are enough.

[[rules]]

## What you can do now

You know the numbers that matter, you can tell brute force from spraying and an attack from an old password, you can find a hole in a log, and you can follow an attacker through a Windows network with a few questions.

Learn the six numbers of the first table by heart. They come up in almost every interview for a defence job.

Write your five lines in the notebook. Next comes **Looking for Trouble**: searching when nobody has warned you.
