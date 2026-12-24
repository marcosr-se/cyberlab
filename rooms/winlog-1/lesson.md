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

> **How this room works.** You have the events of one day, from twelve invented computers and two servers, `FILES` and `REMOTE`, already collected in one file. On a real Windows you would ask with `Get-WinEvent`, and from there on the orders are the ones of this room.

Press **Start machine**, open PowerShell, and keep all the events in a variable. That way you only read the file once:

```
pwsh
cd logs
$e = Import-Csv events.csv
$e.Count
$e | Select-Object -First 3
```

You already know `Where-Object` and `Select-Object`. There are two new ones:

| Piece | What it does |
|---|---|
| `Group-Object User` | makes groups and counts them, like `sort \| uniq -c` |
| `Format-List` | shows one field per line, for long texts |

And one more option: `Select-Object A, B -Unique` removes the repeated ones.

Try: *how many events are there of each kind?*

```
$e | Group-Object Id | Sort-Object Count | Select-Object Count, Name
```

## How did they get in?

A login has a **type**. It is the column `LogonType`:

| Type | It means |
|---|---|
| 2 | sitting in front of the computer |
| 3 | through the network, for example to open a shared folder |
| 10 | remote desktop: with the whole screen, from far away |

A good login of type 10, at night and from outside, is one of the most interesting lines that you can find.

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

[[spray]]

[[inside]]

Now you have a thread: that address and that user. Follow it through the night.

[[remote]]

[[service]]

[[clear]]

## Another morning, another door

Event 4688 has the program that started (`Process`) and the one that started it (`Parent`). That relationship says a lot:

```
 explorer.exe ──► WINWORD.EXE              normal: a person opens a document
 WINWORD.EXE  ──► powershell.exe           why would a document need a terminal?
```

[[office]]

PowerShell accepts orders in Base64. To read one without running it:

```
[Text.Encoding]::Unicode.GetString([Convert]::FromBase64String('SABpAA=='))
```

From the inside to the outside: `FromBase64String` undoes the Base64, and `Unicode.GetString` turns the bytes into text.

[[word]]

[[rules]]

## What you can do now

You know the numbers that matter, you can tell brute force from spraying, and you can follow an attacker through a Windows network with a few questions.

Learn these six numbers by heart. They come up in almost every interview for a defence job. And write your five lines in the notebook.
