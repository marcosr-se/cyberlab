## Do not switch it off

You have found a program that starts by itself, with a date that is a lie. The computer is still on. Vera's hand is already going to the button: *I will turn it off, and that is the end of it.*

**Not yet.** With the button, this goes away:

- the programs that are open, also the ones that **were never on the disk**
- the conversations that are open, and with whom
- what somebody typed, and what a program was about to send
- keys. The one of an encrypted disk is in the memory for as long as the disk is in use

In **What the Disk Knows** you learnt to begin with what disappears first. It is called the **order of volatility**, and the document that everybody quotes, RFC 3227, is from 2002:

| It lives… | What |
|---|---|
| a moment | the memory: programs, conversations, what is typed |
| until somebody cleans | temporary files |
| for years | the rest of the disk |
| longer than you | backups, and paper |

So Ada left the computer on, copied the memory to a disk of hers, and then disconnected the network. For that there are small programs, such as **WinPmem**. If the computer is a virtual one, it is enough to ask for a photograph of it, a *snapshot*.

[[order]]

> To copy the memory changes it a little, because the program that copies has to be in it too. There is no other way. You write it down, with the time, and you go on.

## A program that reads memory

A memory has no index and no folders. It is 16 GB of things in disorder. **Volatility** knows the drawings of Windows, and finds in that disorder the lists that Windows was using. It is free, and it is what almost everybody uses.

Press **Start machine**:

```run
cd ~/memory
cat README.txt
vol -h
```

> **What is real here, and what is not.** A real memory takes several gigabytes, and it does not fit in this lab. Here `memory.raw` is small and invented, and `vol` is a **stand-in**: a small program that shows what the real one would show.
>
> The commands, the names of the plugins and the columns are the ones of Volatility 3. You will find the real one at `github.com/volatilityfoundation/volatility3`.

Each question that you can ask is a **plugin**. The first one is always the same: *what is this, and from when?*

```run
vol -f memory.raw windows.info
```

Look at `SystemTime`. It is the hour of the photograph, in UTC.

The columns are separated by tabs, and there are many of them. You have two tools for that:

| | |
|---|---|
| `vol -r pretty -f memory.raw …` | puts the columns under each other |
| `… \| cut -f1,3` | columns 1 and 3. Without `-d`, `cut` cuts at the tabs |

```run
vol -f memory.raw windows.pslist | cut -f1,2,3,9 | head
vol -r pretty -f memory.raw windows.pslist | cut -c1-110 | head -8
```

`PID` is the number of the process, and `PPID` is the one of its parent. The name is cut at 14 letters, because Windows keeps no more in that place.

## The family of a healthy Windows

You cannot recognise what is strange without knowing what is normal. The good news: a Windows always starts in the same way.

```
 System (PID 4)
 └─ smss.exe
     ├─ (smss.exe) ── csrss.exe, wininit.exe
     │                           ├─ services.exe ── svchost.exe, svchost.exe, svchost.exe …
     │                           └─ lsass.exe
     └─ (smss.exe) ── csrss.exe, winlogon.exe
                                 └─ (userinit.exe) ── explorer.exe ── what the person opens
```

The ones between brackets do their work and go away. So `csrss.exe`, `wininit.exe`, `winlogon.exe` and `explorer.exe` have a parent that is no longer in the list, and it is **normal**.

| Program | Its parent | How many | Where it lives |
|---|---|---|---|
| `services.exe` | `wininit.exe` | one | `C:\Windows\System32` |
| `lsass.exe`, which looks after the logins | `wininit.exe` | one | `C:\Windows\System32` |
| `svchost.exe`, which carries services | almost always `services.exe` | many, with `-k` in their command | `C:\Windows\System32` |
| `explorer.exe`, the desktop | nobody | one for each person | `C:\Windows` |

A bad program wants to look like one of these. Nobody looks twice at the `svchost.exe` number fourteen. Look for three things: a **name** with a letter that is wrong, a **path** that is another one, and a **parent** that does not fit.

`windows.pstree` draws the family with asterisks: each `*` is one step down. It also has the columns `Cmd` (12) and `Path` (13):

```run
vol -f memory.raw windows.pstree | cut -f1,2,3 | head -16
vol -f memory.raw windows.cmdline | head -12
```

[[impostor]]

Write down the `PPID` of the one that you have found. Look for that number in the list. Who is it?

## Two ways of counting

Nobody: the parent is not in the list. And this one is not one of the four that lose their parent. That deserves another question.

Windows keeps its processes in a **chain**: each one knows the next one. There are two ways to count them:

```
 pslist      System ──► smss ──► lsass ──► chrome ──► …        follows the chain
 psscan      …░░[System]░░░[lsass]░░[???]░░░[chrome]░░…        looks at the whole memory, piece by piece
```

If something has been taken out of the chain, `pslist` jumps over it, and the task manager too. `psscan` does not know about the chain. It looks for things **with the shape of a process**.

So what is in the second one and not in the first?

| It is only in `psscan` because… | You see it in |
|---|---|
| it had already finished, and its place has not been used again | `ExitTime` has a date. It is normal |
| **somebody has hidden it** | `ExitTime` is `N/A`: it is still running |

To put one against the other, first a list with the numbers of `pslist`. The first four lines are headings, and `tail -n +5` starts at the fifth:

```run
vol -f memory.raw windows.pslist | cut -f1 | tail -n +5 > ~/listed.txt
vol -f memory.raw windows.psscan | cut -f1,3,10 | head -8
```

The rest you did in the last room: the lines that are not in a list.

[[hidden]]

To take a process out of that chain, you have to write in the **kernel**, the heart of Windows. So whoever did it had all the permissions of the computer. Keep that sentence for the end.

And a warning: `windows.cmdline` and others begin from `pslist`. About the hidden one, they say nothing. Silence is not an answer either.

## Who was it talking to?

`windows.netscan` finds the conversations, also some that had just finished, and each one has its **owner**:

```run
vol -f memory.raw windows.netscan | cut -f3,4,5,6,7,8,9 | head -12
```

| State | It means |
|---|---|
| `LISTENING` | waits for somebody to call |
| `ESTABLISHED` | they are talking now |
| `CLOSE_WAIT`, `CLOSED` | it is finishing, or it has finished |

A firewall tells you that the computer talked with an address. Only this tells you **which program** it was.

[[talks]]

## Loose texts

The memory is also full of texts: pieces of pages, of documents, of what was sent. You know `strings`. Windows has a trap: inside, it writes many texts with **two bytes for each letter**, and `strings` does not see them. For those there is `-e l`:

```run
strings memory.raw | grep -c http
strings -e l memory.raw | grep -i stick
```

There is what Vera was looking for on the internet. It is not evidence of much, but it tells you with whom you are going to talk: with somebody who doubted.

Now, the program. You have the address. An encrypted connection (HTTPS) protects what travels. But before it was encrypted, the text was here, in the open.

[[secret]]

With that password you can open the copies that went out, and know **what** was taken. If Vera had pressed the button, nobody would know it.

And how does it come back every morning? A **service**, you remember from **Windows for Linux People**, starts with the computer and with nobody in front. `windows.svcscan` lists them. Column 7 is the name, and column 10 is the program, as it is in the registry:

```run
vol -f memory.raw windows.svcscan | cut -f7,10 | head -8
```

[[service]]

## Code that came from no file

This is what the disk can never tell you. Normally, the memory of a program is of two kinds:

| | Can be written | Can be executed |
|---|---|---|
| its data | yes | no |
| its code, which came from a file | no | yes |

If a piece can be **written and executed**, and there is no file behind it, somebody has made code there, at that moment. A bad program does it to live **inside** a good one. In the task manager you see only the good one.

`windows.malware.malfind` looks for those pieces. (In older guides it is called `windows.malfind`.) The first lines of each one:

```run
vol -f memory.raw windows.malware.malfind | grep EXECUTE | cut -f1,2,3,6
```

There are five, and it is not that bad. **There are honest programs that compile while they run**, and you know one of them very well. The virtual machine of Java does it, and so do .NET and the JavaScript of a browser. `labelprint.exe` and PowerShell are made with .NET. `malfind` finds what is worth looking at, and you decide.

What do you look at? The first bytes. Look at the last one, whole, with its bytes on the left and its letters on the right (above it there is a bit of another one):

```run
vol -f memory.raw windows.malware.malfind | tail
```

A program of Windows begins with `4d 5a`, which are the letters `MZ`. You know that trick: what a thing really is, is in its first bytes. Code that somebody has just compiled does not begin like that. It has no reason to bring the whole box.

And `windows.dlllist` lists the files that each process has loaded, with their address (`Base`). If the address of a piece is not there, it did not come from a file:

```
vol -f memory.raw windows.dlllist --pid NUMBER | cut -f3,6
```

[[region]]

## Is it somebody we know?

Ada has copied two programs from a strange folder of the disk. They are in `files/`. The first thing that one does with a program is to take its hash, and look for it in a list. The companies of the sector share one:

```run
head -3 known.csv
sha256sum files/*
```

[[family]]

One is known and the other is not, and yet they came together. You know why: one byte changes, and the hash is another one.

And the piece of the memory? Save it in a file, with `--dump`. The option `-o` says in which folder, and it goes before the plugin:

```
vol -o out -f memory.raw windows.malware.malfind --pid NUMBER --dump
ls out
```

Its hash will not be in any list, **not even if the program is famous**. When a program goes up to the memory, Windows changes it: it fills in addresses, and moves pieces. That is why, in memory, you do not look for hashes. You look for marks.

## One mark for the three

In **Safe Dissection** you wrote a rule of YARA: some texts, and a condition. Do it again, with a real problem: three pieces of one family. Two are on the disk, and one was never there.

```
 files/one.bin ─────┐
 files/two.bin ─────┼──►  which texts do the three have?  ──►  and which ones does clean/ have too?
 out/pid.….dmp ─────┘
```

Three things to remember:

- What is in **all** the programs of Windows is no good, such as *This program cannot be run in DOS mode*.
- What **changes** in each copy is no good: the version, the address.
- One text alone can be anywhere by chance. Two or three together cannot.

`strings -n 12 FILE` leaves out the noise. In `clean/` there are three good programs, to see whether your rule is quiet.

[[yara]]

With this rule you can go round the other computers. YARA reads files, and Volatility also has a plugin that takes your rule and looks for it in a whole memory (`windows.vadyarascan`).

## And now, what do we do with it?

Vera is still there. *So you delete those two files, and I can go on working, can't I?*

Look at your notes before you answer: a hidden process, a service, a program inside another one, and somebody who had all the permissions for hours. What have you **not** seen?

[[rebuild]]

## What you can do now

You know what is lost with the button, and in which order it is saved. You can recognise the family of a healthy Windows, find who is missing from the list, give each conversation its owner, tell code that is being compiled from a hidden guest, and write a mark that works where a hash does not.

Write your five lines in the notebook. To practise with the real Volatility, look for **MemLabs** on GitHub: six memories of invented cases, free, from easy to difficult.

One thing is still missing from this story. The two programs of `files/` are written in the language of the processor. The most common thing in a company is simpler, and it arrives by email: **The Document That Runs**.
