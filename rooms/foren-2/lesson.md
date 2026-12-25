## The morning after

*Something is wrong with the list of customers. A shop in another city has it.* Ada looks at the computers of the office. In one of them, a program starts by itself, and nobody knows what it is. The user of that computer says: *I have done nothing.*

Perhaps it is true. A computer cannot tell you who is lying. But Windows writes down what happens in it, in many different places, and almost nobody knows it. Those notes were not made for the police. They are there to make the computer faster, or handier.

In **What the Disk Knows** you copied a whole disk. It can take a night, and there is one person waiting. So first you take a **triage collection**: the few files that remember most.

| | The whole disk | A triage collection |
|---|---|---|
| Size | 500 GB | one or two GB |
| Time | hours | minutes |
| It has | everything, also what was deleted | what Windows wrote down |
| When | a judge is going to read it | you must decide something today |

A well-known tool for it is **KAPE**, from the company Kroll. It has a list of where each thing is, and copies it without changing the dates.

Press **Start machine**. The rules of the chain of custody are the same as always: who, when, from where, and the hashes.

```run
cd ~/disk
cat collection.txt
sha256sum -c hashes.txt
```

> The computer, the people and the files are invented. The names of the tables and of their columns are the real ones, from the free tools of Eric Zimmerman, which investigators all over the world use. You will find them at `ericzimmerman.github.io`.

## Tables that are too wide

Those tools read the files of Windows, and write a CSV. Look how many columns only one of them has:

```run
head -1 mft.csv
```

And some fields have commas inside, between quotes, so `cut -d,` breaks them. Ada has written four lines of Python for this:

```run
cat show.py
```

There is one new thing. `csv.DictReader` reads a table and gives you each line as a **dictionary**: `row["LastRun"]` is the value of the column `LastRun`. In Java it would be a `Map<String, String>` for each line.

You give it the file, and the names of the columns that you want:

```run
python3 show.py prefetch.csv ExecutableName RunCount LastRun | head -4 | column -s, -t
```

What comes out has only the columns that you asked for, so `grep`, `sort` and `cut` work again.

## The registry is a tree in several files

You met the **registry** in **Windows for Linux People**: a big tree of keys and values. On the disk, it is not one file. Each big branch, called a **hive**, has its own:

```
 the registry
 ├── HKLM\SYSTEM      C:\Windows\System32\config\SYSTEM     the machine: devices, services, clock
 ├── HKLM\SOFTWARE    C:\Windows\System32\config\SOFTWARE   the programs installed for everybody
 ├── HKLM\SAM         C:\Windows\System32\config\SAM        the local accounts
 └── HKCU             C:\Users\NAME\NTUSER.DAT              one person: what they open and like
```

The last one matters most to you. What is in the `NTUSER.DAT` of Nina happened **in the session of Nina**.

These are the keys that you will look for first:

| Key | Hive | What it tells |
|---|---|---|
| `USBSTOR` | SYSTEM | the USB sticks that were plugged in, and when |
| `TimeZoneInformation` | SYSTEM | in which time zone the computer lives |
| `Run` | SOFTWARE and NTUSER | what starts by itself |
| `UserAssist` | NTUSER | programs opened with the mouse, how many times, and the last time |
| `RecentDocs` | NTUSER | the last documents that were opened |

Each key also keeps **the last time that something was written in it**. Only the key, and not each value: if there are five values, you do not know which one changed.

The tool RECmd has read the hives. `Description` says which key it is:

```run
python3 show.py registry.csv Description | sort | uniq -c
```

(A curiosity: in `UserAssist`, Windows writes the names of the programs with each letter moved 13 places. It is not security, and the tool puts them back.)

[[hive]]

## Prefetch: the programs that ran

When a program starts, Windows watches it for about ten seconds, and writes down which files it needed. The next time, it loads them before. That note is a small file with the ending `.pf`, in `C:\Windows\Prefetch`.

For you, it is a list of what has run:

| Column | What it is |
|---|---|
| `ExecutableName` | the program |
| `FullPath` | from where. `\VOLUME{…}` is the disk, in the manner of Windows |
| `RunCount` | how many times |
| `LastRun`, `PreviousRun0`… | the last time, and up to seven before it |
| `Volume0Serial` | the **serial number** of the disk where it was |

The best thing is that the note stays when the program is deleted, or when its disk goes away in a pocket.

Its limits:

- It does not say **who** ran it.
- It keeps 1,024 files at most. The old ones go.
- On a Windows Server it is normally switched off.
- So a program without a note may have run too.

```run
python3 show.py prefetch.csv LastRun Volume0Serial FullPath | head -2
```

Every disk gets a serial number when it is formatted. The disk of this computer has one. Is it the same in all the lines?

[[gone]]

## To be there is not to run

Two more lists speak of programs, and here many reports go wrong:

| List | Where it is | What it proves |
|---|---|---|
| **ShimCache** (or *AppCompatCache*) | in the hive SYSTEM | the file was there, and the date of the file. It is written when the computer is switched off |
| **Amcache** | the file `Amcache.hve` | the file was there. It also has its SHA-1 hash, so you can look for it on other computers |

In a Windows of today, neither of them is enough to write *this program ran*. For that you need Prefetch, `UserAssist`, or the events that you saw in **Windows Remembers**, such as 4688.

So put one list against the other. First, the names of what has run, in a file of yours:

```run
python3 show.py prefetch.csv ExecutableName > ~/ran.txt
python3 show.py amcache.csv Name FullPath | head -3
```

Now you need the programs of Amcache that are **not** in that list. You know the pieces: `grep -F -w -f LIST` looks for all the words of a list, from **Who Is Out There**. `-v` turns it round, and `-i` forgets the capitals.

[[present]]

## Which stick was it?

A stick leaves its name in three places, and none of them has everything:

```
 USBSTOR     the number of the maker ·  when it came in and out     74F3…&0
 Prefetch    the serial of the disk  ·  a program that ran          D0B5-2097
 shortcut    the serial of the disk  ·  its name  ·  a file         D0B5-2097  LAMPS
```

They are two different numbers. The one of the maker is in the metal, and it does not change. The one of the disk is written when you format it.

To join them there is something better than a number: **the time**. In `USBSTOR`, the field `ValueData3` has four dates: installed, first installed, last connected and last removed. They come stuck together, because the tool writes them like that.

```run
python3 show.py registry.csv Description ValueData ValueData3 | grep USBSTOR
```

A program ran from a stick. So that stick was in the computer at that moment.

[[stick]]

## Two dates for each file

The **MFT** (*Master File Table*) is the index of the disk: one line for each file, like the index of the book in **What the Disk Knows**. It has something that surprises everybody. Each file has its dates **twice**:

| | `$STANDARD_INFORMATION` | `$FILE_NAME` |
|---|---|---|
| Who sees it | everybody: it is what Windows shows you | almost nobody |
| Who can change it | any program | normally, only Windows |
| In the table | the columns that end in `0x10` | the columns that end in `0x30` |

So whoever wants a new file to look old changes the first one, and the second one stays. The trick is called **timestomping**.

```
 Created0x10   2019-03-04 09:00:00.0000000      ◄── what it says
 Created0x30   2027-09-02 16:41:07.2291740      ◄── when it was put there
```

If the two are the same, the tool leaves `0x30` empty. If the first one is older, the column `Timestomped` says `True`. Do not run to accuse anybody:

```run
python3 show.py mft.csv Timestomped ParentPath FileName | grep True
```

Several of them are programs that everybody has. Many installers put on a file the date on which it was **made**, and it is older than the day when it arrived. `True` is a question, and not an answer.

Look at the zeros too. A normal date has seven strange figures at the end. A person who types a date does not think of them. But some installers do not either.

(And if the dates agree, it is not a proof of honesty. When a file is renamed or moved, Windows can copy the first date over the second.)

Now, the case. In the hive of the user there is a program that starts by itself, and it does not belong to anything that is installed.

[[created]]

## What was opened, and what was thrown away

When you open a document, Windows makes a **shortcut** in a folder called `Recent`, a small file with the ending `.lnk`. You have hundreds, and you have made none of them. The document can go away, and the shortcut stays:

| Column of `lnk.csv` | What it tells |
|---|---|
| `SourceCreated`, `SourceModified` | the first and the last time that it was opened |
| `LocalPath` or `NetworkPath` | where the document was |
| `FileSize` | its size in bytes |
| `VolumeSerialNumber`, `VolumeLabel` | on which disk |

The **Jump Lists** are their cousins: the list that appears when you click a program of the bar with the right button. They say the same, for each program.

And the **Recycle Bin**. When you throw a file away, Windows changes its name and makes a second one:

```
 C:\Users\nina\Documents\prices.xlsx      ──►   $RK3M9QA.xlsx    the file itself, whole
                                          └─►   $IK3M9QA.xlsx    its old name, its size, and when
```

The same six letters say that they go together. What is deleted with *Shift* and *Delete* does not go through here.

```run
python3 show.py bin.csv DeletedOn FileSize FileName | sort
```

There is a compressed file there, and it was made that same evening. Somebody has cleaned. If it was also copied to the stick, perhaps it has another name. What can you compare?

[[out]]

Two more places, to finish. The **browser** keeps its history in a small database for each person. And Windows sometimes makes **shadow copies**: a photograph of the disk of some days ago, with the old files inside. They are the first thing to ask for when somebody has cleaned, and one of the first things that a ransomware deletes.

## One clock, one line

Every place told you a piece. Now, the heart of the work: put them all in **one timeline**. Leo has written a program that reads the six tables:

```run
cat timeline.py
python3 timeline.py | tail
```

It works, and it lies. It has three faults, and you know enough to see them. The first one is of clocks:

| | At seven in the evening, in September, it writes |
|---|---|
| Windows, inside, and these tools | `17:00`, in **UTC**, the clock without summer or winter |
| the table of the browser (read `collection.txt`) | `19:00`, the clock on the wall |

How far is one from the other? The registry says where the computer lives:

```run
python3 show.py registry.csv ValueName ValueData | grep TimeZone
```

*Romance Standard Time* is not about love. It is the name that Windows gives to the time of Madrid, Paris and Brussels: UTC and **one** hour in winter, UTC and **two** hours in summer.

What you need for the repair:

| Piece | What it does |
|---|---|
| `when - timedelta(hours=3)` | three hours earlier. With `+`, later |
| `a or b` | `a`, and if `a` is empty, `b` |
| `events.sort()` | puts a list in order. Here each element begins with its date, so it goes by date |

The other two faults: which of the two dates of a file does Leo read? And in which order does the list come out? Open it with `nano timeline.py`. Change the program, and never the tables: they are the evidence.

[[timeline]]

Now read the evening of the case from top to bottom. In the place of `DAY`, write the day on which the program of the stick ran, like `2027-09-02`:

```
python3 timeline.py | grep DAY
```

Look for the moment when the compressed file is made. In the MFT it is already in the bin, so its name begins with `$R`.

[[visited]]

Do you see what has happened? With the clock of the wall, another page was in that place, and it was seen two hours before. An innocent page would have been in your report.

## What you may write

You have a story. It is good, and that is the danger: a good story fills its holes by itself. So before you write, put each sentence in a box:

| | Example | Because |
|---|---|---|
| **Proved** | *A stick with this number was in the computer at 17:05* | the disk says it, and there is no other explanation |
| **Probable** | *The two compressed files are the same one* | they have the same size, but nobody has seen inside the second one |
| **Not known** | *Nina did it* | it happened in her session. Who was in the chair? |

There are three jumps that everybody makes. From *the session* to **the person**. From *the file was there* to **it ran**. From *they saw the page* to **they sent the file**.

[[proved]]

And how is the third box made smaller? Not by thinking more. By asking for something else: the camera of the door, the record of the firewall, the stick.

[[judge]]

## What you can do now

You can collect in minutes what a Windows remembers, say which program ran and from where, find the real date of a file, and join six witnesses in one line with one clock. And you know how to stop writing where the evidence stops.

Write your five lines in the notebook. Try it at home too: write `shell:recent` in the bar of the File Explorer, and look at everything that you have opened this month.

All this was on the disk. But the program that starts by itself was open when Ada arrived, and there are things that it never wrote anywhere: **What Was in the Memory**.
