## A computer that takes notes

A week after the queue of forty alerts, a phone rings: *my computer is slow since lunch*. It could be nothing. In the old days you would go there and look at what is running **now**. But what came in this morning may have finished in two seconds.

In **Windows Remembers** you had a small table that somebody had prepared. Today you have what a real computer writes, with its real names.

**Sysmon** (*System Monitor*) is a free program of Microsoft, from the collection Sysinternals. For years somebody had to download it. Since 2026, Windows 11 brings it, but switched off: somebody has to turn it on. It watches from below, and writes a line for each program, each connection, each new file.

Ada put it in three computers, and told it to write **everything**, on Monday and on Tuesday 12 October. The case is invented. The numbers of the events and the names of their fields are the real ones, and all the times are in UTC. Press **Start machine**:

```run
pwsh
cd ~/trail
$e = Get-Content sysmon.jsonl | ConvertFrom-Json
$e.Count
```

You know JSON from **Rules That Catch**: one record in each line. `ConvertFrom-Json` turns each one into an object, and from there on it is the PowerShell that you know. As always, `$e` is lost when you leave.

## Six numbers

Sysmon has almost thirty kinds of event. With six of them you can tell most of the stories:

| Id | It writes when… | Look at |
|---|---|---|
| **1** | a program **starts** | `Image`, `CommandLine`, `ParentImage`, `Hashes` |
| **3** | it opens a **connection** | `DestinationIp`, `DestinationPort` |
| **7** | it loads a **library**, a DLL | `ImageLoaded`, `Signed` |
| **11** | it makes a **file** | `TargetFilename` |
| **13** | it writes a value in the **registry** | `TargetObject`, `Details` |
| **22** | it asks for a **name** in the DNS | `QueryName`, `QueryResults` |

`Image` is the name that Windows gives to the file of a program. It is in all of them, and it says **who** did it. How many are there of each one?

```run
$e | Group-Object EventID | Sort-Object Count | Select-Object Count, Name
$e | Where-Object EventID -eq 1 | Select-Object -First 1 | Format-List
```

There are thousands of number 7, and they are the reason why Sysmon brings 7 and 3 switched off. You will come back to that.

[[numbers]]

## Two notebooks for the same thing

You already know another event that says *a program started*: the **4688**, of the Security log. Windows brings it, and nobody has to install anything. Which one is better? Here is the same start, in the two notebooks:

```run
$s = Get-Content security.jsonl | ConvertFrom-Json
$s | Where-Object EventID -eq 4688 | Select-Object -First 1 | Format-List
```

| | Security **4688** | Sysmon **1** |
|---|---|---|
| Is it there? | in Windows, but it has to be switched on | only if somebody installs it or turns it on |
| The program and its parent | `NewProcessName`, `ParentProcessName` | `Image`, `ParentImage` |
| The command line | empty, until you switch it on **too** | always, and the one of the parent |
| The hash of the file | no | `Hashes` |
| The number of the process | in hexadecimal: `0x1a4` | `ProcessId`, and `ProcessGuid` |

The last row is the important one. Windows uses the numbers of the processes again: the 4216 of this morning is another program in the afternoon. The **ProcessGuid** is never repeated. With it you can follow one program from its first second to the last.

If you arrive at a company without Sysmon, switch on 4688 with its command line. It is much better than nothing.

## Whose child are you?

Every program is started by another one. In a Windows that is well, the tree is almost always the same one:

```
System
└─ smss.exe                       (its copies finish at once)
   ├─ wininit.exe
   │  ├─ lsass.exe                keeps the logins
   │  └─ services.exe             starts the services
   │     └─ svchost.exe  × many   each one with some services inside: -k NAME
   │        ├─ RuntimeBroker.exe, dllhost.exe
   │        └─ taskhostw.exe      a scheduled task
   └─ winlogon.exe                the screen of the password
      └─ userinit.exe             (finishes at once)
         └─ explorer.exe          the desktop: icons, menu, folders
            └─ Word, the browser… what a person opens
```

There are two halves. Below `services.exe` is what works alone. Below `explorer.exe` is what somebody has opened with the mouse. When something is in the wrong half, ask.

It is also how you find a disguise. Anybody can call their program `svchost.exe`. It is much harder to be born in the right family, in the right folder. (Harder, and not impossible: there are ways of lying about the parent. If the tree does not fit with the rest, believe the rest.)

[[parent]]

## Honest programs in bad company

Whoever gets into a Windows does not need to bring many tools. They are already there, signed by Microsoft, and no antivirus deletes them. They are called **LOLBins** (*living off the land*: to live on what the country gives):

| Program | Its honest work | It is strange when… |
|---|---|---|
| `wscript.exe` | runs small scripts, `.js` or `.vbs` | a document starts it |
| `powershell.exe` | administers | a document or a script starts it, hidden |
| `mshta.exe` | opens pages that act as programs | it goes to the internet |
| `rundll32.exe` | runs a piece of a library | the library is in the folder of a person |
| `certutil.exe` | looks after certificates | it brings a file from outside |

The program is never the proof. The proof is **who** started it and **what** they told it: the parent, and the command line. The public list of all of them is called LOLBAS.

The one of the call was working with documents this morning. What has Office started in these computers? To see only the ones of Excel:

```run
$e | Where-Object EventID -eq 1 | Where-Object ParentImage -like '*\EXCEL.EXE' | Select-Object Computer, Image
```

The browser is normal: somebody pressed a link inside a document. Now do it with Word, `WINWORD.EXE`.

[[script]]

## Up and down the tree

You have one process in your hand. Keep it in a variable, and you can walk. This example does it with a normal one:

```run
$p = $e | Where-Object EventID -eq 1 | Where-Object Image -like '*\RuntimeBroker.exe' | Select-Object -First 1
$e | Where-Object EventID -eq 1 | Where-Object ProcessGuid -eq $p.ParentProcessGuid | Format-List
$e | Where-Object ProcessGuid -eq $p.ProcessGuid | Select-Object UtcTime, EventID, ImageLoaded
```

| You want | You ask |
|---|---|
| **up**: its parent | `EventID -eq 1`, and `ProcessGuid -eq $p.ParentProcessGuid` |
| **down**: its children | `EventID -eq 1`, and `ParentProcessGuid -eq $p.ProcessGuid` |
| **its whole life** | only `ProcessGuid -eq $p.ProcessGuid` |

The third one is the most beautiful: everything that one program did, in order, with one question. What it loaded, what it wrote, whom it asked, whom it talked to.

Do it with the script. First keep it in `$p`, and then go up.

[[document]]

The ending `.docm` is a Word document with **macros**, small programs inside. Look also at its whole life: number 7 has a library called `VBE7.DLL`, the one that runs macros.

## What PowerShell has understood

Now go down from the script, and you will find a PowerShell with a long text after `-EncodedCommand`. You already know how to read it by hand. But there is a notebook where it is already read.

PowerShell can write every piece of code that it is going to run. It is the event **4104**, *script block logging*, in its own log. Somebody has to switch it on. (It writes some by itself, the ones that look bad to it.)

```
  -EncodedCommand VwByAGkA…  ──►  PowerShell undoes it  ──►  4104 writes this  ──►  it runs
        what 4688 sees                                       what is going to happen
```

Think about why it cannot hide. To run a command, PowerShell has to understand it first. The disguise is for whoever looks at the command line, and the 4104 is written on the other side.

```run
$b = Get-Content powershell.jsonl | ConvertFrom-Json
$b.Count
$b | Select-Object -First 1 | Format-List
```

`ScriptBlockText` is the code. If it is long, it comes cut into several events, and `MessageNumber` and `MessageTotal` say which piece it is. There is no `ProcessGuid` here, only the `ProcessId`. So you look for the number **and** the computer.

[[decoded]]

## A program that is not on the disk

Think of what you have just read. That code was never a file. It came as a text, PowerShell put it in the memory, and there it ran. An antivirus that looks at files had nothing to look at.

This is **fileless malware**: it works from the memory, with the programs that are already in the computer. It is not the same as the honest programs of before. Those are the **tool**, and a LOLBin can also bring a normal file. *Fileless* says that the malware itself is not on the disk.

It has a weak point: when the computer is switched off, the memory is empty. So, to come back, it has to leave something written: a line of the registry, a task, or a normal file after all. Many cases are half and half: they begin without a file, and end with one.

And it leaves other traces. Where there is no file, you look at **what was run**: the 4104, and the parent in the Sysmon 1. These are four starts from other companies:

| | Who started it | Its 11, new files | Its 4104 |
|---|---|---|---|
| **A** | the person, from `Downloads` | `invoice.exe`, one minute before | nothing |
| **B** | a PowerShell, started by `EXCEL.EXE` | none | a text that asks a server for more code, and runs it without saving it |
| **C** | a PowerShell, started by `explorer.exe` | none | `Get-Service` |
| **D** | a PowerShell, started by `WINWORD.EXE` | `C:\Users\Public\updater.exe`, and then it starts it | a text that asks a server for a program, and saves it |

[[fileless]]

## Four places where things start alone

The computer was switched off at lunch, or at least the person logged out. And after lunch it is slow. So something came back. You know that this is called **persistence**, and in Windows there are four places where you look first:

| Place | Who writes it down | ATT&CK |
|---|---|---|
| the keys **Run** of the registry: at each login | Sysmon **13** | `T1547.001` |
| a **service**: when the computer starts | System **7045** | `T1543.003` |
| a **scheduled task**: at an hour, or every hour | Security **4698** | `T1053.005` |
| **WMI**: when something happens inside Windows | Sysmon **19**, **20** and **21** | `T1546.003` |

(4698 also has to be switched on. The WMI is the most hidden one, and that is why some people like it.)

The number says **how**, and not always **what for**. In ATT&CK, one technique can be under several tactics. `T1053.005` is under *Execution*, *Persistence* and *Privilege Escalation*. So two colleagues can write the same number with different tactics, and both can be right. Look at the evidence: a task that starts at every login is there to stay, and that is *Persistence*. The piece after the point, `.005`, is the sub-technique. It is not the tactic.

One more that you will meet: a strange program reads the memory of `lsass.exe`, which keeps the logins. What for? To steal passwords. That tactic is *Credential Access*.

These are the services and the tasks of the three computers:

```run
Get-Content system.jsonl | ConvertFrom-Json | Format-List
$s | Where-Object EventID -eq 4698 | Format-List
```

A printer, the updates of the browser, the inventory of a colleague. All of them live in `C:\Program Files`. In the registry, Sysmon writes `HKU` and the SID of the person for what you know as `HKCU`.

[[autostart]]

On a real computer there is a free program that looks at these four, and at many more, at the same time: **Autoruns**, also from Sysinternals. It has an option to hide what is signed by Microsoft, and then the list is short. If you take away the tick of a line, it does not start any more, and you can still see it.

To clean, the order is the one of **The Worst Morning**: write down the value and the hash, stop the program, take away what starts it, and at the end the file.

## A conversation every five minutes

You have the name of the program that starts alone. Now ask for its life, as you did before. This time look at 22 and 3: the name that it asks for, and the address where it goes.

[[talk]]

Look at the times between one line and the next. You know that heartbeat from **Looking for Trouble**. Look at 7 as well: for its own file, `Signed` says `false`.

And before you say *it is one computer*: the document came in an email. Emails like that hardly ever go to one person. When somebody looks at an attached file, even only in the small preview, the mail program writes a copy in its folder. And a new file is an 11.

[[other]]

## How you ask on a real Windows

There, the notebooks are files that end in `.evtx`, and the command is `Get-WinEvent`. It is not on this machine, because it only exists on Windows. It is asked like this:

```
Get-WinEvent -FilterHashtable @{
    LogName   = 'Microsoft-Windows-Sysmon/Operational'
    Id        = 1
    StartTime = (Get-Date).AddHours(-4)
}
```

`@{ … }` is a dictionary, like a `HashMap`: which log, which number, since when. Windows looks for them, and gives you only those. The other way, to bring everything and then use `Where-Object`, works too, and can take minutes.

| `LogName` | What is there |
|---|---|
| `Microsoft-Windows-Sysmon/Operational` | Sysmon |
| `Security` | 4624, 4625, 4688, 4698 |
| `System` | 7045 |
| `Microsoft-Windows-PowerShell/Operational` | 4104 |

With `Path = 'C:\case\sysmon.evtx'` in the place of `LogName`, you ask a file that somebody has brought you. An **EVTX** file is not text: inside, it is XML that was packed to use less space. So `grep` finds almost nothing in it. You open it with the Event Viewer or `Get-WinEvent`, or a free program such as **EvtxECmd** changes it into CSV or JSON, and then all your tools work. They live in `C:\Windows\System32\winevt\Logs`. Copy them early: when the file is full, new events are written over the old ones.

Two details. It shows the times in **your** hour, although inside they are in UTC. And the fields come inside a text, `Message`, so many teams send everything to a SIEM, which separates them. That is what somebody has done for you here.

## Two hundred computers

With everything switched on, three computers write five thousand lines a day here. A real one writes many more. With two hundred, nobody can pay for it or read it. So Sysmon has a configuration, a file in XML: tags that open and close, like HTML. Leo wrote this one:

```run
cat config.xml
sysmon-try config.xml
```

`sysmon-try` is a small program of this lab. It says what Leo's file would have written of the two days, and if it would have seen the chain of today. It would not.

Each block has a kind of event, and one word decides everything:

| | It writes |
|---|---|
| `onmatch="include"` | **only** what fits with one of its lines. With no lines, nothing |
| `onmatch="exclude"` | everything, **except** what fits |

```xml
<FileCreate onmatch="include">
  <TargetFilename condition="end with">.exe</TargetFilename>
  <TargetFilename condition="begin with">C:\Temp\</TargetFilename>
</FileCreate>
```

This one writes the new files that end in `.exe`, or that are in that folder. The tag is the name of the **field**, and the condition can be `is`, `contains`, `begin with` or `end with`. (`RuleGroup`, with `groupRelation="or"`, says that one line that fits is enough.) What is between `<!--` and `-->` is a comment.

Leo had a reason for each line: *Office opens the browser all day*, *with 443 there are too many*. Look at what he left out with each one. Open it with `nano config.xml`, change it, and try it again.

[[config]]

On a real computer you load it with `sysmon -c config.xml`. And nobody begins from an empty page: there are two public ones that half the world uses, the one of SwiftOnSecurity and the one of Olaf Hartong. Read them before you use them. They have holes too, and now you can find them.

## Tell it in eight lines

You have walked up and down. Now put it in order, from the first line to the last. A timeline is for whoever was not there: each line has an hour, a computer, what happened, and the event that proves it.

To see the hours together, keep the life of each program that you have found in a variable, and ask for `UtcTime, EventID, Image, TargetFilename, TargetObject, QueryName`.

[[timeline]]

## What you can do now

You can read what a Windows writes with its real numbers. You know who should be the child of whom, you climb a tree from a strange program to the email that brought it, you find what never was a file, you know where to look for what comes back, and you can decide what two hundred computers must write down.

Write your five lines in the notebook. Today you were lucky: Ada had switched everything on the day before. The day that nobody has, the disk still remembers: **What Windows Forgets to Hide**.
