## A rule that looked good

Last night somebody tried one password against fourteen people of Lantern. Sentinel had a rule for exactly that. It was switched on, its KQL was right, and it said nothing.

A question that works is only half of a rule. The other half is **when** it runs, **how far back** it looks, and **what it makes** when it finds something. Then come the hands that move alone.

Press **Start machine**.

```run
cat NOTES.txt
```

These are the kinds of rule that Sentinel has:

| Kind | When it looks | For |
|---|---|---|
| **Scheduled** | every so often, from 5 minutes to 14 days. You decide | almost everything |
| **NRT** (*near real time*) | every minute | the few things that cannot wait. There can be 50 |
| **Threat intelligence** | alone | compares your logs with lists of bad addresses. You cannot change it: for a table of yours, write a *Scheduled* one with a `join` |
| **Anomaly** | alone | learns what is normal in your house, and marks what is not |
| **ML behaviour analytics** | alone | strange logins by SSH and RDP. You cannot change it |

You will also read about **Fusion**, which joins small signs into one big attack. In the Defender portal it is switched off, because the engine of Defender XDR does that work.

[[kind]]

## Late, but it arrives

A log does not appear at the moment. The computer sends it, it travels, and it is saved. `TimeGenerated` is when it **happened**. `ingestion_time()` is when it **arrived**.

```run
kql 'SigninLogs | extend Late = datetime_diff("minute", ingestion_time(), TimeGenerated) | project TimeGenerated, UserPrincipalName, Late | take 5'
```

[[late]]

Sentinel knows it, and it runs each rule five minutes after its hour. For a line that takes longer, that is not enough.

## Two clocks

```run
cat spray.yaml
sentinel-try rule spray.yaml
```

The names are the ones that Microsoft uses in its own collection of rules. `sentinel-try` is of the lab: it runs the rule over the two days, hour by hour, as Sentinel would have done.

The clocks are `queryFrequency`, *how often*, and `queryPeriod`, *how far back*. With `1h` and `1h`, each run looks at its own hour and at nothing else:

```
 the attack          ·  ·  ·  ·  ·  ·  ·  ·  ·  ·  ·  ·  ·  ·      14 people, slowly

 1h and 1h        [── 5 ──][──── 7 ────][─ 2 ─]                 never ten

 1h and 4h     [──────────────── 14 ────────────────]           it sees it
                  [──────────────── 14 ────────────────]        and again, one hour later
```

The attacker does not know your rule, but goes slowly just in case. So the period has to be **longer than the attack**, and also longer than the delay. It can never be shorter than the frequency.

The price is in the drawing: now each attack rings several times. You will repair that later.

If the problem is only that lines come late, and not that the attack is slow, there is a cleaner cure. Make the period longer, and add `where ingestion_time() > ago(1h)`, with the same time as the frequency. Each line counts once, in the run after it arrives.

There is also the opposite noise. On Mondays, half an office writes the password wrong, and all of them share one address. You do not write that address inside the rule. You put it in a **watchlist**, a small table that people keep up to date, and the rule asks it:

```run
kql '_GetWatchlist("offices")'
```

```
let offices = _GetWatchlist("offices") | project IPAddress;
SigninLogs
| where ResultType == "50126" and IPAddress !in (offices)
```

[[seen]]

## One attack, one incident

Look at what your rule makes now:

```
sentinel-try rule spray.yaml
```

Many incidents, and without entities. Vera would open the same attack four times. There are three things to change, in this order, and a fourth that helps whoever reads:

| In the file | What it does |
|---|---|
| `entityMappings` | says which column is an address, a person or a computer. Without it, Sentinel does not know what your rule is about |
| `aggregationKind: AlertPerResult` | one alert for each line of the answer. With `SingleAlert`, two attacks at the same time go in one alert. One run makes 150 alerts at most, and the last one sums up everything |
| `groupingConfiguration` | puts the alerts with the same entities in one incident, for as long as `lookbackDuration` says |
| `customDetails` | shows in the alert the columns that you choose, so that nobody has to open the logs to read them |

An entity has a type, and a piece that identifies it:

```
entityMappings:
  - entityType: IP
    fieldMappings:
      - identifier: Address
        columnName: IPAddress
```

In the Defender portal there is somebody else: a **correlation engine** that joins incidents when they share entities. For the rules of Sentinel it is switched off at first. You decide it for all of them in the settings, and for one in its *Incident correlation*:

| Value | Who groups the alerts of that rule |
|---|---|
| *Enabled* | the engine too. It can join two incidents, whatever your `groupingConfiguration` says |
| *Disabled* | only your `groupingConfiguration` |
| *Tenant default* | what the settings say for all |

Without entities the engine has little to compare, so the first line of the other table is the one that matters most.

For a person it is `Account` with `FullName`, and for a computer `Host` with `HostName`. A rule can have ten.

`tactics` and `relevantTechniques` do not change anything of the alert. They are for the map of **MITRE ATT&CK**: Sentinel has a page that paints which techniques your rules cover, and the white squares are where you are blind. With *Simulated rules* it also paints what you have and do not use, such as the templates. Press a square, and it also takes you to the hunting queries that exist for it.

[[one]]

> There is an easier cure that is a trap: `suppressionEnabled`, *after an alert, be quiet for five hours*. The repeated alerts go away. The second attack, which began three hours later, goes away too.

One day a rule can appear with `AUTO DISABLED` before its name. Sentinel switched it off, because something that it needs is not there any more: a table, a function, a permission. For a question that was only slow one night, it tries again.

Now, did it work for them? Take the two addresses, and look for a login that went well.

[[fallen]]

## Hands that move alone

An **automation rule** does the small things of each incident: it puts an owner, changes the severity, adds a label, closes it, or starts a playbook. It has four parts:

- **when**: an incident is created, an incident changes, or an alert is created,
- **if**: the conditions. All of them have to be true,
- **then**: the actions, from top to bottom,
- the **order** and the **date** when it stops.

A rule for new incidents looks once, at the beginning. If what matters happens later, such as a new owner, you need *an incident changes*, and the condition says what changed. For a label or an owner you do not need a playbook.

The rules go one after the other, by their order, and **each one sees what the one before has changed**. That is where people make mistakes:

```run
cat automation.yaml
```

```
 an incident of the test, High
   │
   ├─ order 1   Block the address     severity High?  yes  → the playbook blocks it
   │
   └─ order 2   Penetration test      from the test?  yes  → closed

 It is closed, and everything looks fine. But they are already blocked.
```

Read also its second condition: *the title contains scan*. It closes the scan of the testers, and any other scan, for ever. A title is also a bad condition for another reason: when the Defender portal joins two incidents, it can change it. Microsoft asks you to use the name of the analytics rule.

The **playbook** is the other piece. An automation rule decides, and a playbook works: it is a *Logic App*, with a list of steps that can speak with other systems. You did the same with code in **Let the Machine Answer**. Each playbook has one **trigger**, the thing that wakes it up:

```run
ls playbooks
grep Microsoft_Sentinel playbooks/*
```

A rule that begins with an incident can only start a playbook that begins with an incident. One that begins with an *entity* is for a person, who starts it by hand on an address or an account.

Repair the file. The conditions can use `IncidentStatus`, `IncidentSeverity`, `IncidentTitle` and `IPAddress`, and a rule can have `expires: 2027-03-13`. From that day on, it does nothing.

```
sentinel-try automation automation.yaml
```

[[automation]]

Everything is right, and in the real Sentinel the playbook still does not start: *missing permission*. Who needs the permission? Not Nina. The rule moves with the account of **Sentinel itself**, and that account needs a role on the resource group of the playbook. You saw its name in the last room, with a warning next to it.

[[permission]]

Without it, the playbook is grey in the list, and you cannot choose it.

## The ones that learn alone

For *forty people logged in* there is no number that is good for every company. The **anomaly rules** learn your number, and write what they find in the table `Anomalies`. Alone they do not make incidents: you use them as one more sign.

You cannot change one of them. You make a **copy**, change its threshold, and the two work at the same time, so that you can compare them. The copy is in test, and the original in **Production**. When the copy is better, you exchange them. If it finds too much, raise its threshold.

**UEBA** is the cousin. For each person and each computer, it says what is usual: from where, at what time, with which colleagues. It writes in `BehaviorAnalytics`. You also see it in the page of the user: is this strange for this person, and for the people around them?

[[flighting]]

## Do it once in the real one

If you made `rg-practice` in the last room, you still have your 31 days:

1. *Analytics*, *Create*, *Scheduled query rule*. Write the rule of today. In the page of the query, the button *Test with current data* does the work of `sentinel-try`: it draws the last 50 runs, before anybody receives an alert.
2. Look at the page **MITRE ATT&CK** before and after.
3. *Automation*, *Create*, *Automation rule*: when the incident is created, put yourself as owner.
4. *Automation*, *Create*, *Playbook with incident trigger*. One step is enough: *Add comment to incident*. Then start it by hand from an incident.

The [collection of rules of Microsoft](https://github.com/Azure/Azure-Sentinel/tree/master/Solutions) is open. Each one is a file like `spray.yaml`.

[[note]]

## What you can do now

You choose the kind of rule and its two clocks, you count with the logs that arrive late, you make one incident of each attack, you put the automation in an order that does not hurt anybody, and you know why a playbook does not start.

Write your five lines in the notebook. Next comes **The Laptop Two Hours Away**.
