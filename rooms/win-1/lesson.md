## The computers of the office

Servers on the internet are mostly Linux. The computers of a company are mostly Windows: reception, accounting, the laptop of the boss. Sooner or later you will have to look at one.

The questions are the ones that you already know: *who are the users, what may they do, what is running?* Only the names change.

> **How this room works.** A real Windows does not fit in this lab. You have the lists that somebody exported from an invented computer, the one at reception, and the real **PowerShell**, which also runs on Linux. The commands of this room work the same on Windows.

Press **Start machine**.

## A small dictionary

| Idea | Linux | Windows |
|---|---|---|
| The most powerful account | `root` | `SYSTEM`, also called `LocalSystem` |
| A person who administers | member of the group `sudo` | member of the group `Administrators` |
| A path | `/home/ada/a.txt` | `C:\Users\ada\a.txt` |
| Settings | text files in `/etc` | the **registry**, a big tree of keys and values |
| The usual shell | `bash` | PowerShell |

The members of `sudo` and of `Administrators` can do **everything** on their computer. That is why those two lists are the first ones to check.

In a Windows path, `C:` is the main disk, and `\` separates the folders.

[[root]]

## PowerShell: a verb and a noun

`pwsh` opens PowerShell, and `exit` leaves it. Open it and go to the folder with the lists:

```
student@target:~$ pwsh
PS /home/student> cd pc-reception
PS /home/student/pc-reception> Get-ChildItem
```

The commands are a **verb and a noun**. They do not care about capital letters:

| You type | It does | Like |
|---|---|---|
| `Get-ChildItem` | lists the files | `ls` |
| `Get-Content FILE` | shows a file | `cat` |

The lists are **CSV** files: tables written as text. The first line has the names of the columns, and commas separate the values:

```
PS /home/student/pc-reception> Get-Content users.csv
```

## Things, and not lines

In `bash`, lines of text travel through the pipe, and you cut them with `cut` or `awk`. In PowerShell, **objects** travel, with their fields. It is very close to the streams of Java:

| Piece | What it does | In Java |
|---|---|---|
| `Import-Csv FILE` | reads a table: each row becomes an object | `stream()` |
| `Where-Object FIELD -eq VALUE` | keeps the rows that match | `filter(…)` |
| `Select-Object FIELD, FIELD` | keeps only those fields | `map(…)` |
| `Sort-Object FIELD` | sorts the rows | `sorted(…)` |
| `Measure-Object` | counts: look at `Count` | `count()` |

Try them, one more piece each time:

```run
Import-Csv users.csv
Import-Csv users.csv | Where-Object Enabled -eq True
Import-Csv users.csv | Where-Object Enabled -eq True | Select-Object Name
```

For two conditions, write `Where-Object` twice, with a pipe between them.

If a value ends in `…`, it did not fit on the screen. Ask for fewer fields with `Select-Object`.

## Services

In **Talking to Machines**, a service was a program that listens on a port. On Windows, a **service** is any program that starts with the computer and runs with nobody in front of it. In `services.csv`, the field `State` says whether it is running, and `StartName` says with which account.

If somebody takes control of a service that runs as `LocalSystem`, that person has taken control of the computer. That is why it is good to know how many there are.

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

`Where-Object` has more comparisons:

| You write | It keeps the rows where the field |
|---|---|
| `-ne VALUE` | is not equal |
| `-like '*TEXT*'` | contains the text. The `*` means *anything* |
| `-like '*TEXT'` | ends in the text |
| `-notlike 'TEXT*'` | does not start with the text |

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

## Three questions for any computer

| The question | What you looked at here | On Linux |
|---|---|---|
| Who has power? | the group `Administrators` | the group `sudo`: `getent group sudo` shows its members |
| What is running? | the services | `ps aux`, from **Who Can Do What** |
| What comes back after a restart? | the key `Run` | you will see it in **What Happened Last Night** |

[[compare]]

## What you can do now

You can find your way around a list of accounts, groups, services and programs of a Windows computer, and ask it questions with PowerShell. The defence stage will come back to Windows with its records, the **event logs**.

Write your five lines in the notebook. Next comes **Gate 1: Night Shift**: an exam with everything that you have learnt so far.
