## The question does not change

*Which account has the most failed logins?* You can already ask that in two ways: with `grep` and `uniq -c` in a file, and with LogQL in Grafana. In a job offer you will see two other names, over and over: **Splunk** and **Sentinel**, the one of Microsoft. Each one has its own language, **SPL** and **KQL**.

If you learn them as two lists of words, you will forget them. So look at what they share:

```
 where to look  ──►  keep some lines  ──►  count by something  ──►  put in order
```

| | Files | Splunk (SPL) | Microsoft (KQL) |
|---|---|---|---|
| **where** | `cat FILE` | `index=signins` | `Signins` |
| **keep** | `grep failure` | `result=failure` | `where Result == "failure"` |
| **count** | `cut … \| sort \| uniq -c` | `stats count by user` | `summarize count() by User` |
| **order** | `sort -nr` | `sort -count` | `sort by count_ desc` |
| **the first ones** | `head -5` | `head 5` | `take 5` (any five) |

The pipe is the same one in the four. You already know how to do this.

Splunk is a paid program and Sentinel lives in the cloud, and neither of them fits here. This room has a small search engine, made for it, which understands a piece of both languages. The words, and what they mean, are the real ones.

Press **Start machine**, and then **Open the website**. Under the two names, it shows which records there are: who logged in (`signins`), which programs started (`processes`) and where the computers sent data (`network`). They are of one day at Lantern, the 12th of July.

Everything works from the terminal too. Always put the question between **single** quotes, because inside there are double ones:

```run
spl 'index=signins | head 5'
kql 'Signins | take 5'
```

They are the same records, with the names in the manner of each one. Splunk calls the time `_time`, and Microsoft calls it `TimeGenerated`.

## Splunk: first words, and then pipes

A question in SPL has two parts. Before the first pipe, you **search**, as on the internet: words, and pairs of field and value. From there on, you **work** with what came out.

```run
spl 'index=signins result=failure country=Spain | head 3'
```

| Piece | What it does |
|---|---|
| `index=signins` | in which records |
| `result=failure country=Spain` | both things. A space means *and* |
| `result=failure OR country=Spain` | one or the other. `OR` and `NOT`, in capitals |
| `user=ni*` | begins with *ni* |
| `stats count by app` | how many for each application |
| `sort -count` | in order, the biggest first. Without the `-`, the smallest first |

And the most common one of all:

```run
spl 'index=signins | stats count by app | sort -count'
```

> If you write the name of a field wrong, Splunk does not complain. It answers with zero lines. So, when nothing comes out, first look at how you wrote it.

[[user]]

A total for the day does not tell you if it was little by little or all together. For that you cut the day into pieces, and count in each one:

```run
spl 'index=signins result=success | timechart span=1h count'
```

There is a normal day: nobody at night, a lot in the morning. Now do it with the failures.

[[hour]]

## Microsoft: first the table, and then pipes

KQL begins with the name of a **table**, alone. All the rest goes after a pipe, also to keep some lines:

```run
kql 'Signins | where Result == "failure" and Country == "Spain" | take 3'
```

It looks like Java, and that helps you: two `==` to compare, and the texts in quotes. Capitals matter in the names of tables and columns, and in a value after `==`. To compare without them there is `=~`. `has` and `contains`, which you will see soon, do not look at them either.

| Piece | What it does |
|---|---|
| `where Result == "failure"` | keeps the lines where it is true. With `and`, `or`, `not( … )` |
| `summarize count() by App` | how many for each application. The new column is called `count_` |
| `summarize Times = count() by App` | the same, with the name that you want |
| `sort by Times` | the biggest first. For the smallest first, `sort by Times asc` |
| `top 5 by Times` | in order, and only five |
| `take 5` | any five, without order. Each time they can be others |
| `project User, Address` | only these columns |

```run
kql 'Signins | summarize Times = count() by App | sort by Times'
```

Look at the trap: without saying anything, `sort` puts the smallest first in Splunk, and the biggest first in KQL. Write always which one you want.

You have learned that what is rare deserves a look. From which countries do people log in, and how many times?

[[country]]

## A word that is not found

How many times did PowerShell start? You write a piece of the name:

```run
kql 'Processes | where Program has "shell"'
```

Zero. And it is not true. In KQL there are two ways of looking inside a text:

| | It looks for | `powershell.exe` |
|---|---|---|
| `has "shell"` | a whole word, between dots, spaces, hyphens or other signs | no: the words are `powershell` and `exe` |
| `contains "shell"` | that piece, anywhere | yes |

`has` is much faster, because Microsoft keeps an index of words, like the one at the end of a book. `contains` has to read everything. That is why all the guides tell you to use `has`. They are right, and one day it will hide something from you.

[[shells]]

A search with no results can mean *it did not happen*, or *I asked badly*. Before you write in a report that it did not happen, ask something that you know is there.

## Count people, not lines

An address with thirty failures may be thirty attempts against one account, or one against each of thirty. The second one is called **password spraying**: a common password, tried once with everybody. No account is locked, because each one has failed only once.

To tell them apart you do not count lines. You count **different** values:

| SPL | KQL |
|---|---|
| `stats dc(user) by address` | `summarize dcount(User) by Address` |
| `stats dc(user) as people by address` | `summarize People = dcount(User) by Address` |

```run
spl 'index=signins | stats dc(app) as apps, count by user | sort -count | head 5'
```

(In a big company, both can be out by a little: with millions of values they estimate, to answer sooner.)

[[spray]]

## Translate a rule

A colleague comes from a company with Splunk. This rule worked for them there:

```
index=signins
| stats count(eval(result="failure")) as failures, count(eval(result="success")) as ok by address
| where failures > 20 AND ok > 0
```

In words: *addresses with many failures that got in at least once*. There is only one new piece. `count(eval( … ))` counts only the lines where something is true. In KQL it is called `countif( … )`:

```run
kql 'Signins | summarize Good = countif(Result == "success"), All = count() by App'
```

Here you use Microsoft. Write the translation in a file: `nano ~/rule.kql`. It can have several lines, as above. To try it: `kql -f ~/rule.kql`.

[[rule]]

[[office]]

## And the other way round

Now a colleague gives you this one, in KQL:

```
Signins
| where Result == "failure"
| summarize People = dcount(User) by Address, bin(TimeGenerated, 1h)
| where People > 10
```

*Addresses that fail with more than ten people in the same hour.* `bin(TimeGenerated, 1h)` is the way of KQL to cut time into pieces: 14:07 and 14:52 become 14:00. It always goes down, never to the nearest hour. In SPL it is a step of its own, before you count:

```run
spl 'index=network | bin _time span=1h | stats sum(bytes) as sent by host, _time | sort -sent | head 4'
```

[[back]]

## Follow the thread

You have an account that somebody came into at night. Alone, it is one line. The value of having everything in one place is that you can jump from one table to the next, with what you have just found:

```
 Signins:    which account, at what time   ──►  the user
 Processes:  what that user started        ──►  the program, and the computer
 Network:    what that computer sent       ──►  the destination
```

Use the language that you like more. For the last one you need to add up: it is `sum(bytes)` in SPL and `sum(Bytes)` in KQL.

[[program]]

[[destination]]

## Real cases, with the real language

You have the grammar. The rest is hours of asking, and there are games for that:

- **[KC7](https://kc7cyber.com/)** is free, and you play in the browser with real KQL. You are the analyst of an invented company, and somebody has come in. Begin with a case for beginners.
- **[Boss of the SOC](https://bots.splunk.com/)** is the competition of Splunk, with cases of other years. It asks for more, so leave it for later. Splunk also gives away its [records](https://github.com/splunk/botsv3).

In KC7 you will meet a word that is not here, `join`, which puts two tables together by a column. It does in one question what you have just done by hand in three. And when you do not know how something is said in the other language, Microsoft has a [table with both](https://learn.microsoft.com/en-us/kusto/query/splunk-cheat-sheet).

[[outside]]

## What you can do now

You ask the same question in four languages, you know in which two places they deceive you, and you have carried a rule from one house to another. In an interview, *I have used KQL and SPL* is now true. Say with what: small cases, and a game.

Write your five lines in the notebook. Your rules warn a person, and at three in the morning that person is asleep. In the next room the machine does the first step by itself, and you decide how far it may go: **Let the Machine Answer**.
