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

## Rules for tomorrow

You have found two attacks by hand. In **Rules That Catch** you learnt what a good rule needs: it finds the attack, and it is quiet on a normal day. This time, plain words are enough.

[[rules]]

## What you can do now

You know the numbers that matter, you can tell brute force from spraying, and you can follow an attacker through a Windows network with a few questions.

Learn the six numbers of the first table by heart. They come up in almost every interview for a defence job.

Write your five lines in the notebook. Next comes **Looking for Trouble**: searching when nobody has warned you.
