## A folder with eight reports

Lantern has bought **Wick**, four people who make candles. The person who looked after their computers has left, and there is a folder. Inside there are the reports of ten programs, and no explanation.

In **Run the Scanner Yourself** you knew your scanner. That is a luxury. In a real job, the report comes from a supplier, from a customer, or from whoever sat in your chair before you. You do not need to have used the program. You need four questions:

| Ask the report | Because |
|---|---|
| **How** does it know? | reading a version is not the same as trying it |
| **From where** did it look? | from the street, from inside, with an account or without one |
| **When?** | in three months, machines come and go |
| **How sure** is it? | many programs tell you, in a column that nobody reads |

Press **Start machine**. The names of the programs and the shape of what they write are the real ones. The case is invented, and the tables have fewer columns than the real ones:

```run
cd ~/reports
ls -R
```

## Three maps of the same house

The first three programs only make a **map**: which machines are there, and which doors they have open.

| Program | What it is good for | What it does not tell you |
|---|---|---|
| **Angry IP Scanner** | a window and a button: who is alive on this network, in one minute. It saves a CSV file | what is behind each door |
| **Masscan** | very fast: all the 65,535 doors of thousands of machines | the version. And if it goes too fast, it loses answers |
| **Nmap** | slowly and well: which program answers, and its version | by default it asks only the 1,000 most usual doors |

So they are used together: the fast one finds, and the slow one looks.

`[n/a]` in Angry IP Scanner means that there is no name. There is one map of July and one of October:

```run
column -s, -t maps/angry-july.csv
column -s, -t maps/angry-october.csv
```

[[stranger]]

Now the other two, of the same night in October. (`grep -E 'ONE|OTHER'` keeps the lines that have one text or the other.)

```run
cat maps/masscan-october.txt
grep -E 'report|open' maps/nmap-october.txt
```

[[missed]]

A door that is in one map and not in the other is not a mistake of one of them. They answered different questions.

## Nessus: did it have a key?

**Nessus** calls each of its checks a **plugin**, and each plugin has a number. `Risk` comes from the CVSS. It also has a mark of its own, the **VPR**, which goes up when somebody is using the flaw: it is the idea of EPSS and KEV that you know from **From CVE to Decision**.

```run
column -s, -t nessus.csv | less -S
```

(`less -S` keeps each line in one row of the screen, and what does not fit is hidden at the right: move with the arrows, and close it with `q`.)

There is one line that everybody jumps over, because its risk is `None`. It is the plugin **19506**, *Nessus Scan Information*. It says how that machine was looked at. If it says `Credentialed checks : no`, the scanner stayed in the street. It also gives the date of the plugins, `Plugin feed version`. A plugin of September does not know a flaw of November: update, and scan again.

[[blind]]

A short list is a present, or a scanner without a key. You already know which one is more usual.

## OpenVAS: how sure is it?

**OpenVAS**, of Greenbone, is the free one. Two of its columns are worth more than the CVSS:

| Column | What it says |
|---|---|
| **QoD**, *quality of detection* | how sure it is, from 0 to 100 %. 100: it tried the flaw and it worked. 97: it read the list of packages, with an account. 80: it read what the program says about itself. 30: the same, and it is known that this program does not tell all the truth |
| **Solution type** | `VendorFix`: there is an update. `Mitigation` and `Workaround`: you can only make it harder. `WillNotFix`: there will never be one |

Below **70 %** it normally hides the line. The person of Wick had asked to see everything.

This report is of **August**:

```run
column -s, -t openvas.csv
```

[[sure]]

## Four programs that look at a website

| Program | How it looks | Its weak point |
|---|---|---|
| **Nikto** | it asks for thousands of addresses and old files that are usually forgotten | a lot of noise: *this might be interesting* |
| **Nuclei** | small files, the **templates**. Each one asks for one thing and says what the answer must have | a template is as good as whoever wrote it |
| **ZAP** (*Zed Attack Proxy*) | it goes through the pages as a visitor, and tries things in the forms | the same alert, once for each page |
| **Burp Suite** | the one that you know from **Between Browser and Server**. The version that you pay for also scans | it needs somebody who knows how to use it |

Begin with Nikto: `less web/nikto.txt`. The first lines are facts, such as the version and a header that is missing. The long list of *might be interesting* only says that the website did not answer *no*. One kind of line is different: the output of `phpinfo()`. That page shows strangers the versions, the folders and the settings of PHP. Open the address, and if it is real, take the page away. Remember it for a minute.

A line of Nuclei has always the same pieces: `[template] [protocol] [severity] address`. And this is a short template, which somebody at Wick wrote. Read the last lines:

```
id: git-config
info:
  name: the settings of git are public
  severity: medium
http:
  - method: GET
    path: ["{{BaseURL}}/.git/config"]
    matchers:
      - type: status
        status: [200]
```

It says *yes* if the website answers `200`. And what happens with a website that answers `200` to **everything**, also to what does not exist? Somebody at Wick wanted to be kind: instead of *404*, you get the front page.

```run
cat web/nuclei.txt
cat web/answers/0.txt
```

`0.txt` is the answer to an address that nobody has. Always ask for one of those first: it shows you what *no* looks like on this website. The other four, from `1.txt` to `4.txt`, are the answers to the four findings, in the same order. (To compare many files: `grep -l TEXT FILES` writes only the **names** of the files that have that text.)

[[real]]

A good template also asks for a **word** that can only be in the real thing, such as `[core]`. That is how you repair a noisy one. The public template of Nuclei for this same file does it: it asks for the word, and it says no to a page of HTML.

Now the one of ZAP. It has two marks, and they are not the same: **Risk** is how bad it would be, and **Confidence** is how sure ZAP is.

```run
column -s, -t web/zap.csv
```

(To count, take the title away first: `tail -n +2 FILE` begins at the second line.)

[[tickets]]

ZAP can look in two ways. The **passive** scan only reads the answers. The **active** scan attacks: it sends its tests to every form, and a form of a shop makes orders. So run it on a **copy**, and not on the real shop, not even at night.

## Metasploit: a question, or a kick?

**Metasploit** is a box of modules, and its name frightens people. Look at the first word of the module:

| Kind | What it does |
|---|---|
| `auxiliary` | everything that does not leave a payload. Most of them look: they scan, or try a list. But some send rubbish to a service, or make it fall: read what it does **before** |
| `exploit` | it **uses** a flaw to get in |
| `payload` | what stays working inside after an exploit |
| `post` | what is done later, from inside |

Before an exploit, many modules have `check`. It asks *would it work here?*, and it normally does not get in. It has a few possible answers, and they are not equally sure. In a report, somebody will write all of them as *vulnerable*:

```
A   [+] 10.20.5.9:443  - The target is vulnerable.
B   [*] 10.20.5.12:443 - The target appears to be vulnerable.
C   [*] 10.20.5.31:443 - The target is not exploitable.
D   [*] 10.20.5.44:443 - The service is running, but could not be validated.
```

`appears` normally means that it has read the version. `is vulnerable` means that it has a proof. Even a `check` touches the machine, so it needs the same written permission as everything else.

[[check]]

## Two programs that look at people and names

The last two mostly put together what is already public, in the lists of others. (Not always: some of their modules do ask the machine itself. Those need permission, as any scan.)

- **Recon-ng** works like a notebook with tables: `hosts`, `contacts`, `domains`. Each module fills a table with what it finds in one place. A **workspace** is one case.
- **Maltego** draws. Each thing is an **entity** (a name, an address, an email, a certificate), and a **transform** is the question that goes from one to the next: *from this domain, to its email*.

```run
cat people/recon-hosts.txt
```

`old-shop` again. The names stay in public lists long after the machine is gone.

The person of Wick had found two false shops, one that copies Wick and another one that copies Lantern. Are they of the same thief? In Maltego you look for **the node where two roads meet**. This is the graph, written as a table:

```run
column -s, -t people/graph.csv
```

[[joins]]

Two false shops in the same cheap hosting say little: thousands of people are there. An email or a certificate that is the same says much more. And still it is *probably*, and not *proved*.

Now look at these two programs from the other side. The list of names of Recon-ng is what a stranger sees of **your** company: the shop, the mail, and an old shop that somebody forgot. To make that list yourself, again and again, and to close what is left over, is called **attack surface management**. And to know what a machine is by the way in which it answers, is called **fingerprinting**. Nmap does it with the programs (`-sV`) and with the whole system (`-O`): each system builds its packets a little in its own way. With `9100` and `631` open you already say *printer*. With `135`, `139`, `445` and `3389` together you say *Windows, with remote desktop*. It is a good guess, and not a proof.

## The right program for the question

[[tools]]

You have a folder of reports, and Ada has ten minutes. She does not want one summary for each program. Join them: the same machine appears in several, and what counts is what they say **together**.

[[page]]

## What you can do now

You can open the report of a program that you have never used, and ask it how it knows, from where, when, and how sure it is. You can find the machine that nobody knows, the scan without a key, the page that says yes to everything, and a long list of alerts that is only a few repairs.

Write your five lines in the notebook. The reports of the cloud are read with the same four questions: they are in **Someone Else's Computer**. And in **The Guard That Knocks** you start ZAP yourself, with a plan of your own.
