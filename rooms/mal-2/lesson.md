## An invoice that nobody asked for

A supplier telephones Lantern: *somebody is sending emails with our logo, and we are not sending them.* There is a document in them. Three colleagues have it already. Mia says: *I will open it for a second, and I will tell you what it says.*

No. Today you answer five questions about it, and **you never open it**:

```
 what is it?  ──►  what does it want to do?  ──►  what does it really do?  ──►  who has it?  ──►  how do we stop the next one?
   the box            the macro, read              a closed machine                records            a rule, and a page
```

Press **Start machine**:

```run
cd ~/document
cat README.txt
```

> **Everything here is invented, and nothing can run.** The documents have no macro inside: the lab has put a sentence in its place. The macros are texts, cut where they would start something. The four programs are only tables.
>
> With a real one, you work in a separate machine that has no way out, and **never on your own computer**.

## A document is a box

A Word document of today is a **zip**: a compressed box with several files inside. So are the ones of Excel and PowerPoint. What a program calls *a document* is a folder with good manners.

| Ending | What it is | May it have a macro? |
|---|---|---|
| `.docx`, `.xlsx`, `.pptx` | the normal ones | no |
| `.docm`, `.xlsm`, `.pptm` | the same, with an *m* for *macro* | yes |
| `.doc`, `.xls`, `.ppt` | the ones from before 2007. They are not a zip | yes, and you do not see it in the name |

A **macro** is a small program that lives inside a document. The language is called **VBA** (*Visual Basic for Applications*). Somebody presses a button, and the macro does in a second what took ten minutes. Accountants love them, and with reason.

Every VBA macro of a box is in one file, `vbaProject.bin`. (Excel also has a much older kind, kept in another place, and today it is normally blocked.) To see what is in the box you do not need to open the document:

| You type | It does |
|---|---|
| `unzip -l FILE` | lists what is inside |
| `unzip -p FILE PIECE` | prints one piece on the screen, and leaves nothing on the disk |

The mail server has kept the attachments of this morning with a number, and without their ending. What are they?

```run
file quarantine/*
for f in quarantine/*; do echo "$f"; unzip -l "$f" | grep -c media; done
```

You know that loop from **Make the Shell Work for You**. With `quarantine/*`, `f` is each file of the folder. This one counts the pictures of each box, and it is not what you want. Change it.

[[box]]

Now read what the person would have seen. Put your number in this command:

```
unzip -p quarantine/att-NUMBER word/document.xml
```

It is a **lure**: a text whose only work is that you press a button. No honest document needs you to switch off a protection in order to read it.

## Why can a document start programs?

Because VBA was made for that. In the nineties the idea was good: from Word you call Excel, and from Excel the program of the labels. A macro has the permissions of **whoever opens the document**. It can read their files, and start what they can start.

So nothing is broken here. It is a door, and it works as it was drawn.

To read a macro, people use **olevba**. It is in *oletools*, a free collection by Philippe Lagadec, at `github.com/decalage2/oletools`. It takes the text out of the box and does not run it.

The lab has already done that for you. This is what `olevba -c` prints, only the code, for a letter of Mia:

```run
cat clean/letters.txt
```

And without `-c`, at the end it adds a table with the words that you have to look at:

```
+----------+--------------------+---------------------------------------------+
|Type      |Keyword             |Description                                  |
+----------+--------------------+---------------------------------------------+
|AutoExec  |AutoOpen            |Runs when the Word document is opened        |
|Suspicious|Shell               |May run an executable file or a system       |
|          |                    |command                                      |
|Suspicious|Chr                 |May attempt to obfuscate specific strings    |
|          |                    |(use option --deobf to deobfuscate)          |
|IOC       |envelopes.exe       |Executable file name                         |
+----------+--------------------+---------------------------------------------+
```

Mia's letter is honest, and it has three warnings. Read the word **may**. The tool says what is possible, and you say what it is.

There are three things to look for:

| It… | Words |
|---|---|
| **starts by itself** | in Word: `AutoOpen` and `Document_Open` when it is opened, `AutoClose` and `Document_Close` when it is closed. In Excel: `Workbook_Open` |
| **starts another program** | `Shell`, `CreateObject("WScript.Shell")` |
| **hides something** | `StrReverse`, `Chr` with sums, very long texts that mean nothing |

`Sub` begins a piece of code with a name, like a method in Java, and what comes after `'` is a comment. Now read the one of the document:

```run
cat family/ours.txt
```

[[start]]

Keep that word in your head. In a while it will explain something that looks impossible.

## Texts in disguise

You can see that the macro starts a program, and not which one. Whoever wrote it did not want a simple search to find the name. You have already moved this curtain, in **Safe Dissection**, and the rule is the same: **you print, and you never run**.

These are the usual disguises, and how each one is undone in Python:

| In the macro | What it is | You undo it with |
|---|---|---|
| `"la" & "mp"` | pieces that are joined. `&` is the `+` of texts | `"la" + "mp"` |
| `StrReverse("pmal")` | a text turned round | `"pmal"[::-1]` |
| `"bGFtcA=="` | Base64 | `echo "bGFtcA==" \| base64 -d` |
| `Array(111, 100)`, and later `Chr(n - 3)` | the numbers of the letters, moved | `[chr(n - 3) for n in [111, 100]]` |

`[::-1]` is new. It gives you a text from the end to the beginning. Try it with something that is not from the case. Type `python3`, and then:

```
>>> print(("pm" + "al")[::-1])
lamp
>>> print("".join([chr(n - 3) for n in [111, 100, 112, 115]]))
lamp
```

(`exit()` takes you back to the shell.) Look at the first one: **first** you join the pieces, and **then** you turn the whole round. If you do it the other way, it comes out wrong.

[[program]]

[[server]]

One text is left, in Base64. You know how to do it: `base64 -d`. Write down what comes out. You will meet it again.

> olevba can undo many of these by itself, with `--decode`. Today you did it by hand to know what it does, and for the day when it cannot.

There is also a way with a window: **CyberChef**, a free page that you can use without internet. You put pieces in a line, such as *Reverse* and then *From Base64*, and it shows the result at each change. That line is called a **recipe**, and you can keep it in your notes, so that anybody can repeat it. Use a copy in your computer: what you paste in the website of somebody else may have names of customers.

## The mark that came from outside

If macros are so dangerous, why does Word not stop them? Since 2022, it does.

When a browser or a mail program saves a file from outside, Windows sticks a label on it, called the **Mark of the Web**. It is a second text, behind the file, that you do not see in the folder:

```
 invoice.docm                     what you see
 invoice.docm:Zone.Identifier     what is behind:   [ZoneTransfer]
                                                    ZoneId=3
```

| `ZoneId` | Where it came from |
|---|---|
| 0 | this computer |
| 1 | the network of the company |
| 2 | a site that somebody decided to trust |
| **3** | **the internet** |
| 4 | a site that is forbidden |

With a 3 or a 4, Office shows a red bar and **blocks the macro**. That bar has no button to switch it on. Without the label, the bar is yellow and has the button *Enable Content*: the one that the lure asks for.

On a Windows you read it with `Get-Content FILE -Stream Zone.Identifier`.

But the label lives in the **disk**, and not inside the document. It needs a disk of the type NTFS, the normal one of Windows. Many USB sticks are FAT32, and they have no place for it. The file goes through the stick, and it comes out clean.

Ada has asked all the computers which copies they have. An empty `zone_id` means that there is no label:

```run
head -5 copies.csv | cut -c1-110
```

The name of a file can change, and so you look for the document by its **hash**. `sha256sum` gives it to you.

[[mark]]

## And then they changed the door

The door of the macros was closed, and nobody went home. The document of today is an old trick, and it goes on working where the label is lost. These came later. The table is to recognise them:

| What arrives | Why it is used | What you look for |
|---|---|---|
| a **shortcut** (`.lnk`), with the drawing of a PDF | it can start a program | `powershell.exe` or `mshta.exe` born from `explorer.exe`, just after a download |
| a disk image (`.iso`), or a zip | what is inside may lose the label | an `.iso` in an email. Who needs that in an office? |
| a notebook of **OneNote** with a file inside | it was not Word, and nobody looked. Since 2023 it blocks the dangerous ones | a program born from `ONENOTE.EXE` |
| a page (`.html`) as an attachment | the file is made in the browser, and the mail server only sees a page | an email with an `.html`, and a download with no website |
| a page that says *to prove that you are a person, press these keys and paste* | the person does all the work | the page asks for it. **No honest page does** |

The last one is called **ClickFix**, and today it is one of the most common. There is no file to analyse. Tell it to your colleagues this week, with those same words.

They change the box. Look at the third column: at the end, there is always **a program that starts another one that it has no reason to start**. That is why you learned the trees in **Every Program Leaves a Trail**.

## Let it run, far away

You have read what it **wants** to do. To see what it **does**, somebody has to run it. That is the dynamic analysis, and it is done in a **sandbox**: a virtual machine that is only for this. It opens the file, writes down everything that happens, and is deleted at the end.

| | Name |
|---|---|
| In your house | **CAPE**, free, at `github.com/kevoreilly/CAPEv2`. It was born from **Cuckoo**, the most famous free one, and you will read that name in many old guides |
| On the internet | ANY.RUN, Joe Sandbox, Hybrid Analysis |

The free account of a public one has a price, and you know it from **A Queue of Forty Alerts**: others can see and download what you upload. The document may have the names of your customers. And whoever sent it finds out that you are looking.

So, in this order: the hash first, your own sandbox next, and the public one only if the owner of the document says yes.

This is the report of the first one. It is invented, and it has the parts that all of them have:

```run
cat sandbox/first.txt
```

*1 of 10. Nothing bad was seen.* So Mia was right, and it is only an invoice?

Read the line **What it did**. Then remember the word that starts this macro.

## What a sandbox does not see

It opened the document and waited. It never **closed** it, and this macro begins when the document is closed. The report does not lie. It says *I have seen nothing*, and you read *there is nothing*.

| The program… | And the report says nothing, because… | What you change |
|---|---|---|
| waits for a click, or for somebody to close | nobody did it | do what a person would do |
| waits ten minutes | it was watched for two | more time |
| looks whether it is in a virtual machine: one processor, little memory, a user called `john` | it behaves well while you look | a machine that looks lived in |
| asks its server first | the server did not answer that day | repeat it, and compare |
| only wants your company | the machine is not in your domain | read the code |

This is why you read **and** run. Each one sees what the other one does not. When you had read the macro, you knew what to ask for. Ada has asked for it:

```run
cat sandbox/second.txt
```

Read it in the order of the clock, and not in the order of the page:

1. Word starts the program of your first text, reversed.
2. That program asks for the server of your numbers, and writes a file. Its name is the one that you had in Base64.
3. The file starts, writes itself in a key `Run` in order to come back each morning, and begins to talk.

A first document that only brings the second program is called a **downloader**. If it carries it inside, it is a **dropper**.

Now, the network. A healthy Windows talks all day long with its own servers, so not every name of the list is bad. Look at the second column: **who** asked for it?

And one habit. When you write a bad address in an email or in a report, somebody will press it. So you break it on purpose, and it is called **defanging**, to take out its teeth:

| The address | You write |
|---|---|
| `http://bad.example/x` | `hxxp://bad[.]example/x` |
| `192.0.2.7` | `192[.]0[.]2[.]7` |

[[talk]]

## A suitcase that is closed

And the program that it brought? Your colleagues have found four strange ones in the computers, and one of them could be it. You take one, you use `strings`, and nothing comes out. There is a reason.

A **packed** program travels compressed or encrypted, with a small piece in front that opens it in the memory:

```
 on the disk      [ small piece that opens ][▒▒▒▒▒▒▒▒ closed ▒▒▒▒▒▒▒▒]      a hash that nobody knows
                               │
                               ▼
 in the memory    [ the real program, with its texts and its functions ]    always the same
```

Closed again with another key, it is another file with another hash. It costs nothing, and each victim can receive a different one. But when it opens, it is the same program and it does the same things. **The hash changes, and the behaviour does not.**

How do you know from outside that it is closed? With the **entropy**: how much disorder there is in the bytes, from 0 to 8.

```
 0 ────────── 2 ────────── 4 ──── 5 ────── 6.5 ────── 7.2 ─────────── 8
 all equal                text   data     code            compressed or encrypted
```

What is compressed looks like chance, because everything that was repeated has gone. Leo has written a few lines that measure it:

```run
python3 entropy.py README.txt entropy.py copies.csv quarantine/*
```

The seven documents are almost 8, also the innocent ones: a zip is compressed. **High does not mean bad. It means closed.** Then you ask whether it had a reason to be.

A program of Windows is divided into **sections**, and each one has a name, a size and its own entropy:

| Section | It usually has |
|---|---|
| `.text` | the code |
| `.rdata`, `.data` | the texts and the data |
| `.rsrc` | icons and pictures |

There is another sign. A program asks Windows for functions, and the list is written on it: the **imported functions**. A normal one has a hundred or more. A packed one shows only the few that are needed to open the suitcase, and asks for the rest later. `LoadLibraryA` and `GetProcAddress` are for that.

And a third one: a section with a big `VirtualSize` (its place in the memory) and a `SizeOfRawData` of 0 (its place in the file). It is an empty room, waiting for what will be opened.

One sign alone deceives you. Look for several at once:

```run
tail -n +1 programs/p*.txt
```

[[packed]]

## What could it do?

The sandbox took the program out of the memory when it was already open. You know why that works from **What Was in the Memory**. Now its list of functions is a long one:

```run
cat programs/unpacked.txt
```

The names are from Windows, and the pages of Microsoft explain each one. Read them like the tools in the bag of a stranger:

| Functions | It could… |
|---|---|
| `SetWindowsHookExW`, `GetAsyncKeyState` | follow the keyboard |
| `BitBlt`, `CreateCompatibleBitmap` | take a picture of the screen |
| `OpenClipboard`, `GetClipboardData` | read what you have copied |
| `OpenSCManagerW`, `CreateServiceW` | make a service |
| `CreateToolhelp32Snapshot`, `Process32NextW` | list the programs that are running |
| `RegSetValueExW` | write in the registry |
| `WinHttpSendRequest` | talk with a website |

**Could**, and not *does*. A program of screenshots uses `BitBlt`, and a password manager uses the clipboard. The functions tell you what to look for. The sandbox and the records tell you if it happened.

There is a free tool that does this reading for you, with hundreds of rules. It is called **capa**, and it is at `github.com/mandiant/capa`.

[[can]]

## What is it called, and what is it worth?

A **family** is a group of programs that come from the same code. Each company gives it its own name, so one program can have three. Microsoft writes them like this:

```
 TrojanDownloader:O97M/Donoff.A
 └── what it does ┘└ where ┘└ family ┘└ variant       O97M = macros of Office
```

Do not argue about the name. Use it to look for what others have written: what it does later, and where it hides.

You also have a handful of indicators. You know the **Pyramid of Pain** from **Who Is Out There**, so put each one in its place:

| What you have | How long is it good for? | What you do with it |
|---|---|---|
| the hash of the document | until the next email | look for who has it **today** |
| the two names of servers | days or weeks | block them, and look for who asked for them |
| the name in the key `Run` | until they change a word | clean, and look in the other computers |
| *a macro that starts alone, hides a text and opens a program* | years | **a rule** |
| *Word starts `powershell.exe`* | years | **a rule** |

Block the first three this morning. Then spend your time on the last two.

## A rule for the ones that will come

For *Word starts another program* you need the records of the processes, and a rule of Sigma. You know how to write it from **Rules That Catch**. These are the real names of the fields:

```yaml
logsource:
  category: process_creation
  product: windows
detection:
  selection:
    ParentImage|endswith: '\WINWORD.EXE'
    Image|endswith:
      - '\powershell.exe'
      - '\wscript.exe'
      - '\mshta.exe'
  condition: selection
```

It arrives when the program has already started. To stop it before, you look at the macro. Leo has written a rule of YARA:

```run
cat lure.yar
yara lure.yar family
yara lure.yar clean
```

It has both faults at once: it misses a brother, and it shouts about three colleagues. He used one word of **this** document, and another one that half of the honest macros have.

Think of the three things to look for. Which of your colleagues has all three?

| | starts by itself | starts a program | hides a text |
|---|---|---|---|
| the family | yes | yes | yes |
| `accounts`, `letters` | yes | yes | no |
| `orders` | yes | no | it turns one round |
| `folders` | no, it has a button | yes | it turns one round |

YARA can say that. Two new pieces:

| In the rule | It means |
|---|---|
| `$a = "lamp" nocase` | also `Lamp` and `LAMP`. VBA does not care about capital letters, and the brothers know it |
| `any of ($x*)` | at least one of the texts whose name begins with `$x` |

An example with lamps, which needs a colour **and** a price:

```
    strings:
        $colour1 = "red" nocase
        $colour2 = "blue" nocase
        $price = "euros" nocase
    condition:
        any of ($colour*) and $price
```

Repair the rule of Leo with `nano lure.yar`. Leave out what is only a habit of the lab, such as `[cut by the lab]`: the real ones do not have it.

[[rule]]

> **Where does this rule run?** Not on the `.docm`. The macro is compressed inside the box, and YARA would see only noise. It runs on what `olevba` takes out. A rule that looks in the wrong place is quiet, and it looks like peace.

The best protection is not a rule. It is that there is nothing to catch: macros blocked for everybody, and a signed exception for the two people who need them. Windows also has a switch with a very clear name: *Block all Office applications from creating child processes*.

## Half a page

You know a lot now, and nobody wants to read it. Ada looks after the machines, she has ten minutes, and she has to **do** something. For her you write what it is, who has it, what she blocks, and what you do not know.

Be careful with one sentence. In `copies.csv` you see who opened the document. Does it say that the macro ran?

[[note]]

## What you can do now

You can open a document like a box, read its macro and take off its disguises, see when the label of the internet has been lost, read a report of a sandbox and also its silence, recognise a closed program, and turn one case into a rule for the next ones.

Write your five lines in the notebook. To go on, with invented or old cases:

| Where | What |
|---|---|
| `github.com/decalage2/oletools/wiki` | the guide of olevba, with examples |
| `www.malware-traffic-analysis.net/training-exercises.html` | exercises with the traffic of real infections |
| `cyberdefenders.org` and `blueteamlabs.online` | cases for defenders, many of them free. Look for *malicious document* |

> **Some of those files are real.** Only in a virtual machine that is for this, without your files, without your accounts and without a way out to your network. Never on your own computer, and never on the one of the company. If you do not have that machine yet, do the exercises that only need reading.

This is the end of this branch. You have followed one story in the records, in the disk, in the memory and inside a document. If you have not done it yet, put it all together in **Gate 4: The Long Weekend**. After it, there is a whole company that needs you: **Capstone Blue: Meridian**. And if you are preparing an exam of defence that lasts a day, the rehearsal is **The Long Day**.
