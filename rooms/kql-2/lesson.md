## Seven tables and one story

In **Same Question, Other Words** you learned the grammar of KQL: a table, and then pipes. The tables there were ours. Today they have the **real names and columns** of Microsoft Defender and Sentinel, and a question almost never fits in one table.

Press **Start machine**.

```run
cat NOTES.txt
```

The first thing that an analyst has to know is not a command. It is **where to look**:

| Table | Each line is | Who fills it |
|---|---|---|
| `SigninLogs` | somebody who tries to log in | Entra ID |
| `EmailEvents` | an email that arrived, or that was stopped | Defender for Office 365 |
| `EmailUrlInfo` | a link that was inside an email | Defender for Office 365 |
| `UrlClickEvents` | a click on a link of an email or of Teams | Defender for Office 365 |
| `DeviceInfo` | the state of a computer, again and again | Defender for Endpoint |
| `DeviceProcessEvents` | a program that starts | Defender for Endpoint |
| `DeviceNetworkEvents` | a connection of a computer | Defender for Endpoint |
| `CloudAppEvents` | what somebody does in Exchange, SharePoint, Teams… | Defender for Cloud Apps |
| `IdentityLogonEvents` | a login that the domain controllers or the cloud saw | Defender for Identity, and for Cloud Apps |
| `IdentityQueryEvents` | somebody who asks the directory, such as *give me all the users* | Defender for Identity |
| `IdentityDirectoryEvents` | a change in the directory, such as a new password | Defender for Identity |

The names help: what begins with `Device` comes from a computer, and what begins with `Email` comes from the mail. There are more, and `Alert…` has the alerts of all of them.

`getschema` tells you the columns of a table, and `take` shows you some lines. Do both before you ask anything:

```run
kql 'DeviceProcessEvents | getschema'
kql 'EmailEvents | take 3'
```

[[table]]

In `UrlClickEvents`, `ClickBlocked` is not always the end. If `IsClickedThrough` is true, the person saw the warning and went on.

> The column of the time has two names. In the tables of Sentinel, such as `SigninLogs`, it is `TimeGenerated`. In the ones of Defender it is `Timestamp`. Half of the errors of the first week are this.

## From now back

Nobody writes dates by hand. `ago(1h)` is *one hour before now*, and you can use `m`, `h` and `d`:

```run
kql 'UrlClickEvents | where Timestamp > ago(2h) | count'
```

In `SigninLogs`, `ResultType` is a **text** with a code. `"0"` is that they came in. Everything else is a reason why not, such as `"50126"`, a wrong password. It goes between quotes, although it looks like a number.

[[recent]]

`extend` adds a column that you calculate, and it leaves the others. `project` keeps only the ones that you say. Here, how long ago each click was:

```run
kql 'UrlClickEvents | extend HoursAgo = datetime_diff("hour", now(), Timestamp) | project HoursAgo, AccountUpn, ActionType | take 3'
```

After a `project`, the other columns do not exist any more, so the `where` goes before it. It is also cheaper: first the time, then the other filters, and the heavy work, such as opening a JSON, at the end.

For a graph with a line for each country, you count by two things: `summarize count() by bin(TimeGenerated, 1d), Location`.

## Only the last word counts

Each computer sends its state twice a day. So `DeviceInfo` has six lines for each one, and five of them are old:

```run
kql 'DeviceInfo | where DeviceName == "lt-leo" | project Timestamp, DeviceName, ExposureLevel'
```

If you look for `High`, you find computers that were repaired two days ago. You need **the last line of each one**. That is `arg_max`: *the line where this column is the biggest, and bring me also these others*.

```
DeviceInfo
| summarize arg_max(Timestamp, ExposureLevel) by DeviceName
                    └───┬───┘  └─────┬─────┘     └───┬────┘
                    the biggest   and with it,     for each
                                  this column      computer
```

The other column comes from that same line. It is not the highest one. With a `*` in the second place, it brings all the columns.

[[exposed]]

The order matters: first the last line of each one, and then the `where`. The other way round, you ask for *the last time that it was High*, and all of them were, one day.

## A box inside a box

Some columns are not a text. They are a whole JSON, and their type is `dynamic`. Look at one:

```run
kql 'CloudAppEvents | where ActionType == "New-InboxRule" | project AccountDisplayName, RawEventData | take 2'
```

They are rules that people have made in their mailbox. You go in with a dot, `RawEventData.ClientIP`. But `Parameters` is a **list**, and each line has a list of a different length. `mv-expand` opens it: one line for each thing in the list.

```run
kql 'CloudAppEvents | where ActionType == "New-InboxRule" | mv-expand P = RawEventData.Parameters | project AccountDisplayName, P.Name, P.Value'
```

What comes out of a JSON is still `dynamic`. You can compare it, but `summarize … by` and `join` do not accept it. Then you turn it into text with `tostring`:

```run
kql 'CloudAppEvents | where ActionType == "New-InboxRule" | mv-expand P = RawEventData.Parameters | summarize count() by tostring(P.Name)'
```

You know from **The Office in the Cloud** what a thief does first with a mailbox: a rule that sends a copy out. It is called `ForwardTo`. A rule that sends to a colleague is normal here.

[[outside]]

## Two tables, one question

Now the invoice. The emails are in one table and the clicks in another. Both have `NetworkMessageId`, the number of the message, so you can put them side by side. It is called **join**:

```
 EmailEvents                             UrlClickEvents
 Subject       Recipient   Message       Message   Who    Action
 Invoice 4471  ada          m1   ───┐
 Invoice 4471  leo          m2   ───┼───  m2       leo    ClickAllowed
 Friday        mia          m3      └───  m2       leo    ClickAllowed
```

And before that, `let`. It gives a name to a piece, so that you can read the question. Each one ends with `;`:

```run
kql 'let bad = EmailEvents | where Subject == "Invoice 4471 is overdue"; bad | summarize count() by DeliveryAction'
```

What stays when a line has no partner? You decide it with `kind`:

| `kind=` | What comes out |
|---|---|
| `inner` | only the pairs. **All** of them |
| `leftouter` | everything of the left. If there is no partner, the other side is empty |
| `leftanti` | the ones of the left that have **no** partner |
| `leftsemi` | the ones of the left that have a partner, without the columns of the right |
| nothing (`innerunique`) | the pairs, but first it takes away the repeated ones **of the left** |

The last one is the trap. If you write nothing, KQL keeps only one line of the left for each key. Leo pressed twice, and you see it once. So write the `kind` always.

```
let bad = EmailEvents | where Subject == "Invoice 4471 is overdue";
UrlClickEvents
| where ActionType == "ClickAllowed"
| join kind=inner bad on NetworkMessageId
```

Questions like this one go in a file: `nano q.kql`, and then `kql -f q.kql`. Try it with `kind=inner` and without it, and count.

[[clicks]]

> Two columns with the same name cannot live together. The one of the right gets a number: `Timestamp1`. If you need both, give one of them a name before, with `project ClickTime = Timestamp, …`.

## Who is missing?

`leftanti` is for the question that nobody asks: what is **not** there? A computer that sends its state, and has not started one program in a whole day, is strange. Either it is switched off, or something is not working in its agent.

The left is all the computers, once each (`distinct DeviceName`). The right goes between brackets, because it is a small question: the programs of the last day.

[[silent]]

## From the click to the machine

You know who pressed. Now, in whose computer did something happen? The two tables do not have the message in common. They have the person, `AccountUpn`, and the **time**:

```
 click, 08:40  ──►  a program that starts in the next ten minutes, of the same person
```

A `join` only looks for what is equal. The time goes after it, with `between`. This says *from the click, and for ten minutes*:

```
let bad = EmailEvents | where Subject == "Invoice 4471 is overdue";
let clicks = UrlClickEvents
  | where ActionType == "ClickAllowed"
  | join kind=inner bad on NetworkMessageId
  | project ClickTime = Timestamp, AccountUpn;
DeviceProcessEvents
| join kind=inner clicks on AccountUpn
| where Timestamp between (ClickTime .. 10m)
| project Timestamp, DeviceName, InitiatingProcessFileName, FileName, ProcessCommandLine
```

`InitiatingProcessFileName` is the father, and `FileName` is the child. You know from **Every Program Leaves a Trail** which families are strange.

Be careful with a colleague who used PowerShell that morning **before** pressing. Without the time, you would accuse them.

[[laptop]]

Then follow that computer in `DeviceNetworkEvents`.

[[address]]

And if you do not know in which table an address is? `union` puts several tables one under the other, and `withsource` adds a column with the name of the table of each line:

```run
kql 'union withsource=From DeviceProcessEvents, DeviceNetworkEvents | summarize count() by From'
```

## From a question to a rule

You have found it because you were looking. A question that works can stay awake for you. In Defender it is called a **custom detection rule**, and it is made of some things:

- **The columns.** Microsoft recommends the time (`Timestamp`), `ReportId`, and something that says **who** it is about. In the tables `Device…` that is `DeviceId`. Without them there can be an alert, but with no tree of processes and no group of computers.
- **How often.** You choose it, and **Defender chooses how far back it looks**. So do not write `ago`: you would lose lines.

| It runs every | It looks back |
|---|---|
| hour | 4 hours |
| 3 hours | 12 hours |
| 12 hours | 48 hours |
| 24 hours | 30 days |
| moment (*Continuous*) | what is arriving. Only one table, without `join` or `union` |

If the rule only asks tables of Sentinel, you choose both, and it can run from every 5 minutes to every 14 days.

- **What it does.** Only an alert, or also an action, if its columns are there. To isolate a computer, `DeviceId`. To move an email, `NetworkMessageId` and `RecipientEmailAddress`. With an account, you can disable it, or *mark the user as compromised*: its risk goes up to high in Entra ID, and your policies do the rest.
- **Where.** The *scope* is the groups of computers that it reads and touches. Leave out the ones that must never stop.
- **Who.** You need permission to manage the product of each table that it asks.

A rule of Sentinel would not work here: it only sees the tables that are in its workspace.

And one thing about names. For Windows, `WINWORD.EXE` and `winword.exe` are the same program, and for `==` they are not. `=~` compares without looking at the capitals, and `in~` does the same with a list:

```run
kql 'DeviceProcessEvents | where FileName in~ ("WINWORD.EXE", "EXCEL.EXE") | summarize count() by FileName'
```

In `~/detection.kql` there is a rule that somebody left half done. Finish it: *an Office program starts a shell*. The names of the programs are in `NOTES.txt`.

[[rule]]

## Is it like the real one?

[[note]]

The real one has limits. An answer has 100,000 lines at most, so to know how many there are, count inside the question. The whole company shares a quota of CPU, which begins again every 15 minutes. The *Query resources report* says which questions and rules spend the most.

This engine is ours, and it knows only a part of the language. The words and the results are the real ones. What you should see once in the real place:

- Microsoft has a free cluster with invented data, [the help cluster](https://dataexplorer.azure.com/clusters/help). You need a Microsoft account, and nothing else.
- **[Must Learn KQL](https://github.com/rod-trent/MustLearnKQL)** is a free course, from the beginning.
- In the real one there are pieces that are not here, such as `make-series`, `parse` and `render`, which draws the graph.

## What you can do now

You know which table answers which question. You ask for the last state and not for an old one, you open a JSON, you join two tables without losing lines, you ask who is missing, and you turn a question into a rule that Defender can work with.

Write your five lines in the notebook. Next comes **Who Pays for the Logs?**.
