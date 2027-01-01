## They were already inside

Nina has an idea that does not let her sleep: *somebody was here before we had Sentinel*. No alert says so. Nothing rings. That is why it is a **hunt**, and you know the method from **Looking for Trouble**: an idea that can be false, the data, and an answer.

What is new today is the size. You had one day. Now you have more than a year, and in a year nobody can ask everything of everything.

Press **Start machine**.

```run
cat NOTES.txt
```

| | How much | How you ask |
|---|---|---|
| the quick place, *analytics* | here, seven days | `kql`, now |
| the **data lake** | 400 days | a job that you leave working |

Before the question, the table. In *Advanced hunting* the ones of the computers are these, and each one answers another thing:

| Table | It has |
|---|---|
| `DeviceProcessEvents` | programs that start |
| `DeviceFileEvents` | files that are created or deleted |
| `DeviceImageLoadEvents` | the DLLs that a program loads |
| `DeviceNetworkEvents` | connections |
| `DeviceRegistryEvents` | changes in the registry of Windows |
| `DeviceLogonEvents` | who logged in to the computer, also with an account that only exists there |
| `DeviceEvents` | what does not fit in the others: ASR, the antivirus, a USB drive… |
| `DeviceTvmSoftwareVulnerabilities` | which computers have each CVE, and the update that repairs it |

[[table]]

Two details:

- Windows uses the number of a process again for another one. To join a parent with its children, use `ProcessUniqueId`. In the line of the child it is `InitiatingProcessUniqueId`.
- `invoke FileProfile("SHA1", 500)` says how common each file is in the world. Without the number, it only looks at 100 lines. The most is 1000.

## What others already know

**Threat intelligence** is what other people have seen before you: addresses, websites and files of attackers. In Sentinel it arrives at the table `ThreatIntelIndicators`:

```run
kql 'ThreatIntelIndicators | take 3'
```

The easy hunt is a `join`: *has anybody spoken to one of these?* But an address is like a flat for rent. Last month a thief lived there, and today a photographer does. So there are two rules:

1. The same indicator arrives many times. Only its **last** line counts, and you know how to take it.
2. That line has to say `IsActive`, and its `ValidUntil` has to be later than now.

```
let good = ThreatIntelIndicators
  | summarize arg_max(TimeGenerated, *) by Id
  | where IsActive == true and ValidUntil > now();
DeviceNetworkEvents
| join kind=inner good on $left.RemoteIP == $right.ObservableValue
| project Timestamp, DeviceName, InitiatingProcessFileName, RemoteIP
```

When the column has a different name in each table, you write `$left` and `$right`.

If you forget the two rules, two computers come out, and one of them only looked at some photos.

[[ti]]

Write down the address. When you find something in a hunt, the *Hunting* page of Sentinel lets you keep the line, with the question that found it and a note of yours. It is called a **bookmark**. You make it in the Azure portal: the Defender portal only shows the old ones, and *Advanced hunting* does not have them. For KQL, they are in the table `HuntingBookmark`. Later you can put it in an incident, or make one with it. A *hunt* in Sentinel is a folder with your idea, your questions and your bookmarks. Its questions are copies: if you change them, the other hunts stay the same.

That page also has hundreds of questions ready. With *Run all queries* you ask all of them, and two columns tell you where to begin:

| Column | It says |
|---|---|
| *Results* | how many lines came out in the last 24 hours. *N/A* is that you do not have that log: it is not a zero, so connect it |
| *Results delta* | how many more, or fewer, than in the 24 hours before |

To add one of your own, go to *Queries*, *New query*: a name, the KQL, the entities, and the technique of ATT&CK, as in a rule. You cannot change the ones that came with a solution, but you can *clone* one and change the copy. Your *favorites* run alone each time that you open the page.

A question that gives 200 lines every day is the noise of the house. One that goes from 0 to 6 is the first that you open. In old books there is also the *livestream*, a question that stays awake. It does not exist any more: now you use a rule (NRT, if it cannot wait), or a job.

[[bookmark]]

## A question for a whole year

Seven days say that somebody spoke to that address this week. Nina's question is another one: **since when?** That is in the lake.

A **KQL job** is a question that you leave there. It reads the lake for as long as it needs, once or each night, and it writes the answer in a table of the quick place. You ask that one as always.

```run
cat job.yaml
```

- The new table ends in `_KQL_CL`.
- `lookbackDays` says how much it reads. (This word is of the lab. In the portal you choose the time on the page.)
- Bring **only** what you need: the quick place is the expensive one.

`lake` is a program of this lab. In the portal it is a page, in *Data lake exploration*.

The real one has some surprises:

| What happens | What you do |
|---|---|
| a `TimeGenerated` older than two days is changed | save the time in one more column |
| a new line takes up to 15 minutes to be in the lake | the question ends at `now() - 15m` |
| after one hour it stops, perhaps with half of the answer | several jobs, each with less time |
| it adds to a table with other columns, and fails | the same columns, always |
| it cannot create a new table | the identity of the lake needs *Log Analytics Contributor* |

For what was archived before the company had the lake, there is the *search job*, one table each time.

```
lake job job.yaml
kql 'OldVisits_KQL_CL | summarize count(), min(TimeGenerated), max(TimeGenerated) by DeviceName'
```

[[job]]

[[first]]

Look at the name of the computer in the first line. It is not the one that you found before. If you had only cleaned that one, they would still be inside.

## Drop by drop

Another way to be inside is to leave slowly: 25,000 bytes each hour, for a month. No hour is strange, and no line is strange. It is the sum.

But to sum a month of the proxy each morning is slow and expensive. So you make a **summary rule**: each hour, or each day, it adds up what has come in, and writes a few lines in a table of its own. The mountain stays in the lake, and your questions go to the small table.

```run
cat summary.yaml
```

It is not a summary yet. `binSize` is the size of each piece, in minutes, from 20 to 1440. The time is not written in the query, because the rule puts it alone: `_BinStartTime` is when each piece begins. The query has to add up, with `summarize`. And Nina wants a line for each **day**, computer and website.

```
lake summary summary.yaml
kql 'BytesOut_CL | take 5'
```

[[summary]]

It has limits. It only looks at the last 24 hours, so the past needs a job. Bytes can be added up later, but *different people* cannot: the same person is in many hours. If one day is missing, the reason is in `SummaryLogs`, a diagnostic setting that you switch on before.

The small table is in the quick place, so a rule can ask it. The end of a name tells you who made it: `_KQL_CL` is a job, `_CL` can be a summary rule, and `_SPRK_CL` is a notebook. Without the `_CL`, it is in the lake, and rules do not see it.

Now ask your small table: who has sent the most in the whole month? And look at the other one that has a high number, with one single day. It is a video.

[[leak]]

## When KQL is not enough

To know if something has **rhythm** you have to compare each visit with the one before, for each pair of computer and website. In KQL it is hard. In Python it is ten lines, and you wrote them in **Looking for Trouble**.

A **notebook** is a page with pieces of Python and their answers. The ones of Sentinel open in Visual Studio Code, and they read the lake with *Spark*, which divides the work between many computers. The first piece takes some minutes, because Spark has to start. A notebook can also be a job: to change it, edit it there and submit it again. This one is a simple file, and the idea is the same:

```run
python3 notebook.py
```

*tremble* is how much the time between two visits changes. Near zero, it is a clock. People are never near zero.

[[beacon]]

You can also ask in plain words. The **MCP server** of Sentinel is a door for assistants of artificial intelligence: from Visual Studio Code or from Security Copilot, you write *which computers spoke to this address in the last year?*, it writes the KQL, and it asks the lake with **your** account and your permissions (*Security Reader* is enough). You add it as an HTTP server, with the address of a **collection** of tools: *Data exploration* asks the lake, and *Triage* works with incidents. Keep the question that it wrote, and read it, above all its time. It is yours now.

## What could they reach?

You know where they were. The boss asks something else: *how bad could it be?* A table does not answer that well. A **graph** does. The points are people, computers and groups, and each arrow says *from here you can go there*.

```run
blast lt-leo
```

Everything that can be reached from one point is its **blast radius**. In the portal, you ask for it from the graph of an incident. The *hunting graph* does not need an incident, and has questions ready: *all the ways to the domain administrators*, or the *entity relationship map*, which shows what touches one thing when you have no destination. In KQL, each arrow is a line of `ExposureGraphEdges`: from where, which relation, to where.

An arrow says what **could** happen. To write that it happened, you need a log. And a colleague with more permissions can see more ways.

Both graphs need a lake that was switched on before 23 September 2026, and permission to read *Exposure Management*.

Many ways pass through the same step. That is the **choke point**. If you take that one away, all of them fall.

Write it in `cut.txt`, with the two names and an arrow, and try it:

```
blast lt-leo cut.txt
```

[[cut]]

## Close the hunt

A hunt ends in one of three ways, and all three are good:

| What you found | What you do |
|---|---|
| it was true | an incident, today |
| it was not true, and you can prove it | mark the hypothesis as *invalidated*, and write down the data that you looked at |
| you could not know | you were missing a log. Ask for it |

And if your question can find it again, make a rule of it, as in **Seven Tables, One Story**.

[[note]]

## What you can do now

You choose the table before the question, you do not trust an old indicator, you ask for a whole year without paying for it twice, you see a leak that no hour shows, and you find the one step that closes all the ways.

Write your five lines in the notebook. Next comes **Which Page, Which Button?**.
