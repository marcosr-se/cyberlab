## A Sentinel that somebody switched on in a hurry

In **Seven Tables, One Story** the logs were already there. Somebody had to bring them, pay for them, and decide who can look.

At Lantern, that somebody pressed *Next* ten times. Now the bill is high, one server is invisible, and everybody can delete everything. **Microsoft Sentinel** is a SIEM in the cloud, and its pieces are these:

| Piece | What it is |
|---|---|
| **workspace** | the box where the tables live. It is a *Log Analytics workspace*, and you put Sentinel on top |
| **content hub** | the shop. A *solution* brings a connector, rules, and drawings, all together |
| **data connector** | brings the logs of one thing to its table |
| **analytics rule** | a question that repeats alone, and makes incidents |
| **workbook** | a page with graphs |
| **playbook** | a list of steps that runs alone. Inside, it is a *Logic App* of Azure |

The order is always the same: a workspace, Sentinel on it, a solution of the content hub, and then its connector.

Press **Start machine**.

```run
cat NOTES.txt
ls
```

Besides the notes, there are five files. They have the shape of the real thing, but they do not touch any cloud.

> You will see old videos with Sentinel inside the Azure portal. After 31 March 2027 it is only in the **Defender portal**, `security.microsoft.com`. The pieces have the same names.

## Who may do what

You know the idea from **Who Still Has a Key?**: only what the work needs. These are the roles:

| Role | It can |
|---|---|
| Microsoft Sentinel Reader | look at everything, and change nothing |
| Microsoft Sentinel Responder | that, and work on the incidents: owner, status, comments |
| Microsoft Sentinel Contributor | that, and create rules, workbooks and solutions |
| Microsoft Sentinel Playbook Operator | see the playbooks and start them by hand |
| Logic App Contributor | build and change playbooks |
| Microsoft Sentinel Automation Contributor | **not for people**. It is for Sentinel, so that its rules can start a playbook |

A role has a second half: the **scope**, or *where*. On the subscription, it opens everything that the company has in Azure. On the resource group of Sentinel, only that.

And roles add up. If somebody needs two things, they get two small roles, and not one big one.

```run
cat roles.csv
```

[[roles]]

## What do we pay for?

You pay for each gigabyte that comes in. Sentinel has a table about itself, `Usage`: how many megabytes each table received, hour by hour. `IsBillable` says if you pay for it, because some are free, such as the activity of Azure.

```run
kql 'Usage | take 4'
```

Two traps. A free table can be the biggest one. And one bad day last week can hide what happens today.

[[biggest]]

## One server that nobody sees

A computer that has the agent of Azure says *I am alive* every minute, in the table `Heartbeat`. Compare it with `SecurityEvent`:

```run
kql 'Heartbeat | where TimeGenerated > ago(1h) | summarize count() by Computer'
kql 'SecurityEvent | summarize count() by Computer'
```

[[unseen]]

Where are its events? This server does not have its own collection. It sends them to another Windows that collects for many, with *Windows Event Forwarding*. And what comes that way goes to **another table**:

```run
kql 'WindowsEvent | take 3'
```

Nothing is broken, and no light is red. But a rule that asks `SecurityEvent` will never ring for that server. So choose the connector by the table that you need:

| What sends | Connector | Table |
|---|---|---|
| Windows, with the agent | Windows Security Events via AMA | `SecurityEvent` |
| Windows, through a collector | Windows Forwarded Events | `WindowsEvent` |
| Linux, as text | Syslog via AMA | `Syslog` |
| firewalls and VPNs, in the format CEF | CEF via AMA | `CommonSecurityLog` |
| what people do in Azure | Azure Activity | `AzureActivity` |
| logins of Entra ID | Microsoft Entra ID | `SigninLogs` |
| lists of bad addresses | Threat Intelligence - TAXII, and others | `ThreatIntelIndicators` |
| your own program | Logs Ingestion API | one that you create. Its name ends in `_CL` |

**AMA** is the *Azure Monitor Agent*. A computer that is not in Azure needs **Azure Arc** first: it gives it a name inside Azure. A firewall cannot have an agent, so it sends to a Linux that has one, by the port 514. That Linux is the *log forwarder*.

Two of them have a little more behind:

- **Bad addresses** arrive in three ways. The connector of *Microsoft Defender Threat Intelligence* is the list of Microsoft. **TAXII** is the language in which organisations share theirs: you need the address of the server (*API root*), the number of the collection, and how often you ask. And with the *upload API*, a program of yours sends them. An **ingestion rule** looks at each one as it arrives, and changes it: *if it comes from our sector and its confidence is more than 80, it is good for 30 days more*, or it puts a label on it.
- **Your own program** needs a table first. You create it with its columns, and one of them is always `TimeGenerated`. The name ends in `_CL`. Then a collection rule says how each field goes into its column, and gives you an address to send to. The program comes in with an identity that has the role *Monitoring Metrics Publisher* on that rule. In old guides, and in private networks, there is one more piece: the *data collection endpoint*. When you create the table you also choose its **plan**: *Analytics*, or a cheaper one for what you almost never ask.

`connectors.csv` has seven sources. Write the connector of each one after the last comma.

[[connectors]]

## Ask only for what you use

The agent does what a **data collection rule** says, a *DCR*. It is a JSON with three parts:

```
 dataSources  ──────►  dataFlows  ──────►  destinations
 what to pick up       what goes where     which workspace
 (and what not)        (and changed how)
```

`dcr-try` sends one hour of logs through a rule, and tells you what would arrive. This command is of the lab:

```run
cat windows-rule.json
dcr-try windows-rule.json
```

`5156` is *the firewall let a connection pass*. It is more than a third of the bill, and nobody has ever asked it.

`Security!*` means *of the log Security, everything*. After the `!` goes a filter in **XPath**:

```
Security!*[System[(EventID=4624 or EventID=4625)]]
```

Each query can have twenty conditions. The list can have many queries, and an event comes in if one of them says yes. The numbers that Nina needs are in `NOTES.txt`. Change the file with `nano`, and try it.

[[windows]]

> On a real Windows you can try the filter before: `Get-WinEvent -LogName Security -FilterXPath '*[System[(EventID=4624)]]'`. Without the `Security!`.

## The same line, twice

```run
dcr-try linux-rule.json
```

In `CommonSecurityLog` there are the lines of the firewall and the VPN. That part is good. But look at `Syslog`: the same lines are there again, and you pay for both.

[[twice]]

A syslog line has a **facility**: the drawer where it comes from, such as `auth` or `cron`. The rule picks them up by their names in `facilityNames`, and `*` is all of them. That is the first cure: ask only for the drawers that you need.

It is not enough here. The old VPN puts its CEF in `auth`, the same drawer as `sshd`. For that, there is `transformKql`: a small piece of KQL that looks at each line **before** it is saved. The stream is called `source`:

```
"transformKql": "source | where SyslogMessage !contains \"CEF:0\""
```

Inside a JSON, each quote of the KQL goes with a `\` in front.

[[linux]]

What the transform throws away is lost. Nobody can ask for it later, so be careful with that `where`.

## How long, and where

| | **Analytics tier** | **Data lake tier** | **XDR tier** |
|---|---|---|---|
| For | rules, hunting, workbooks | a lot of data that you almost never ask | the tables of Defender, such as `Device…` |
| The rules can use it | yes | **no** | yes, the ones of Defender |
| Price to come in | normal | small | it is in the licence |
| Until | 2 years | 12 years | **30 days** |

If you need a table of Defender for longer than 30 days, you bring it to Sentinel, and from then on it has the prices of Sentinel.

A table has two numbers. The first is how many days it stays in the quick place, and the second is the **total**. What is over goes on in the lake: *90 quick, 365 in total*.

If you move a table to the lake, the rules that ask it stop. To ask the lake there are *KQL jobs* and notebooks, and they take their time.

```run
cat tables.json
```

With `"tier": "lake"` there is no `analyticsDays`.

[[tables]]

## Azure, all of it, without going one by one

`AzureActivity` says who created, changed or deleted something in Azure. A company can have forty subscriptions, and next month somebody creates another one. So its connector does not work by hand. It uses **Azure Policy**: *every subscription must send its activity to this workspace*.

Nina assigns the policy, and one day later she has the activity of the new subscription only. The forty old ones say nothing. A policy looks at what is created **from now on**. For what was there before, there is a box in the assignment, in a tab of its own.

`AzureActivity` says who changed a thing, from outside. What happens **inside** each thing is another log: who opened the vault of the passwords, which questions the database received. They are the *resource logs*, and by default nobody keeps them. In each resource you create a **diagnostic setting**, with two answers: which logs (*audit*, or all of them) and where they go: a workspace, a storage account, or an *event hub* for another program. A resource can have five. For forty databases, a policy does it for you, as before.

[[remediation]]

## Do it once in the real one

You need an Azure account and an email of your own. Students get a credit without a card with [Azure for Students](https://azure.microsoft.com/free/students). Sentinel gives 31 days with up to 10 GB each day for free, and this practice uses very little.

1. In the Azure portal, create a **resource group** only for this. Call it `rg-practice`.
2. Before anything else: *Cost Management*, *Budgets*, and a budget of 5, with an email when it arrives.
3. Create a *Log Analytics workspace* in that group, and add Microsoft Sentinel to it.
4. In the *Content hub*, install **Azure Activity**, and connect it with the wizard of the policy. Tick the box that you have just learned.
5. Install the **[Microsoft Sentinel Training Lab](https://github.com/Azure/Azure-Sentinel/tree/master/Solutions/Training/Azure-Sentinel-Training-Lab)**. It brings old logs with attacks inside, and a guide for each part. Its pictures are of the old portal.
6. Ask `Usage` the question of today.
7. When you finish, **delete the resource group**. All of it goes away, and the bill too.

Look also at **SOC optimization**, in the menu. Each day it tells you which tables you pay for and do not use, and which attacks you have no rule for. It is what you have done today by hand.

[[note]]

## What you can do now

You give each person their role and its scope, you know which table each connector fills, you leave the noise at home, you do not pay twice, and you decide what is quick and what sleeps in the lake. In the exam of Microsoft, this is the biggest part.

Write your five lines in the notebook. Next comes **The Rule That Stayed Silent**.
