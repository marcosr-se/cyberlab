## The computers of the office

Servers on the internet are mostly Linux. The computers of a company are mostly Windows: reception, accounting, the laptop of the boss. Sooner or later you will have to look at one.

The questions are the ones that you already know: *who are the users, what may they do, what is running?* Only the names change.

> **How this room works.** A real Windows does not fit in this lab. You have the lists that somebody exported from an invented computer, the one at reception, and the real **PowerShell**, which also runs on Linux. The orders of this room work the same on Windows.

Press **Start machine**.

## A small dictionary

| Idea | Linux | Windows |
|---|---|---|
| The most powerful account | `root` | `SYSTEM`, also called `LocalSystem` |
| A person who administers | member of the group `sudo` | member of the group `Administrators` |
| A path | `/home/ada/a.txt` | `C:\Users\ada\a.txt` |
| Settings | text files in `/etc` | the **registry**, a big tree of keys and values |
| Programs that run in the background | services (`systemd`) | services |
| The usual shell | `bash` | PowerShell |

[[root]]

## PowerShell: things, and not lines

Type `pwsh` to open it, and `exit` to leave. Then go to the folder with the lists:

```
student@target:~$ pwsh
PS /home/student> cd pc-reception
PS /home/student/pc-reception> Get-ChildItem
```

All the orders are a **verb and a noun**: `Get-ChildItem` lists the files, `Get-Content` reads one, `Get-Service` lists services.

There is a big difference with `bash`. In `bash`, lines of text travel through the pipe, and you cut them with `cut` or `awk`. In PowerShell, **objects** travel, with their fields. It is very close to the streams of Java:

```
Import-Csv users.csv |                    users.stream()
  Where-Object Enabled -eq True |           .filter(u -> u.enabled.equals("True"))
  Select-Object Name                        .map(u -> u.name)
```

| Piece | What it does |
|---|---|
| `Import-Csv file` | reads a table. Each row becomes an object |
| `Where-Object FIELD -eq VALUE` | keeps the ones that match |
| `Select-Object A, B` | keeps only those fields |
| `Sort-Object FIELD` | sorts |
| `Measure-Object` | counts: look at `Count` |

The comparisons are written with letters: `-eq` (equal), `-ne` (not equal), `-like '*text*'` (contains) and `-notlike`. The `*` means *anything*. They do not care about capital letters.

## Services

A **service** starts with the computer and runs with nobody in front of it. Each one uses an account, the `StartName`. If somebody takes control of a service that runs as `LocalSystem`, that person has taken control of the computer. That is why it is good to know how many there are.

[[system]]

## Accounts: the name is only a label

Windows does not recognise accounts by their name. It uses a number, the **SID**:

```
S-1-5-21-1604012920-311576647-1801674531-500
└──────────── this computer ────────────┘ └┬┘
                                      the account
```

| It ends in | It is always |
|---|---|
| `500` | the built-in administrator |
| `501` | the guest |
| `1000` or more | accounts created by people |

Some administrators rename the first one, to make life harder for attackers. You already know what happens with things that are only hidden.

[[renamed]]

[[intruder]]

## Where things live

On Windows, a serious program is in one of these folders, where a normal user cannot write:

- `C:\Windows\…`
- `C:\Program Files\…`

A program that runs from `C:\Users\Public`, from `Temp` or from *Downloads* deserves a question. It is not always an attack. It is always worth looking.

[[service]]

## Coming back after a restart

An attacker does not want to start again every morning. So they leave something that starts by itself. This is called **persistence**. The best-known place in the registry is this one:

```
HKCU\Software\Microsoft\Windows\CurrentVersion\Run
└┬─┘
 HKCU: only for this user        HKLM: for the whole computer
```

Everything written there starts when the user logs in. Many honest programs use it too.

[[autorun]]

[[compare]]

## What you can do now

You can find your way around a list of accounts, groups, services and programs of a Windows computer, and ask it questions with PowerShell. The defence stage will come back to Windows with its records, the **event logs**.

Write your five lines in the notebook. After this comes **Gate 1**.
