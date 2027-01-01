## You know what to do. Where is it?

In the last rooms you did the work with your hands. In a real company, and in the exam SC-200, there is one more difficulty that has nothing to do with security: the portal has more than sixty pages, and the question is *where do you go, and what do you press?*

This room is a walk through the pages that you have not seen, with two small repairs on the way.

Press **Start machine**.

```run
cat NOTES.txt
```

## The laptops that send their own events

In **Who Pays for the Logs?** there was a server whose events came through another Windows. It is *Windows Event Forwarding*, and today you set it up. It is good for many laptops: they need no agent, only Windows. The agent goes only on the collector.

```
 lt-ada ──┐
 lt-leo ──┼──►  srv-collect, the collector  ──►  agent of Azure  ──►  table WindowsEvent
 lt-mia ──┘     log ForwardedEvents
```

There are two ways to begin, and the exam asks which one:

| Type | Who calls | For |
|---|---|---|
| `CollectorInitiated` | the collector goes to each computer. You write a list | a few servers |
| `SourceInitiated` | each computer calls the collector. A policy of the domain tells it where | many, and the new ones begin alone |

On the collector, `wecutil qc` prepares the service, and `wecutil cs subscription.xml` creates the subscription from a file. On the laptops you need `winrm qc`, and a policy, *Configure target Subscription Manager*, with the address of the collector.

This is the file. `wef-try` is of the lab, and it sends one hour of events through it:

```run
cat subscription.xml
wef-try subscription.xml
```

The filter is XPath, as the one of the agent, but the log goes in its own place: `Path="Security"`.

[[wef]]

Now the logs of the system arrive, and `Security` stays empty. It is the classic problem. The one that reads and sends is a service, *NETWORK SERVICE*, and it may not read the log of security. You put it in a local group of each laptop, by policy. The group has the name of what it lets you do: *read the logs of events*.

[[group]]

## The map with white squares

Sentinel has a page, **MITRE ATT&CK**, that paints your rules on the map of techniques. By default it shows the rules that are **switched on**. In *Simulated rules* it also paints the ones that you could have: templates that you have installed and nobody has activated.

Here, the same thing in two tables: your rules, and the techniques of a report about attackers of your sector.

```run
kql 'Rules | summarize count() by Status'
kql 'ThreatReport | sort by SeenInIncidents'
```

```
kql 'ThreatReport | join kind=leftanti (Rules | where Status == "Enabled") on Technique'
```

Three techniques of the report are without eyes. But they are not the same work:

| Your rule is | You |
|---|---|
| `Disabled` | ask why somebody switched it off |
| `Template` | activate it, and try it |
| it does not exist | have to **write** it |

[[blind]]

The page believes what each rule says of itself. If nobody wrote the technique in the rule, its square stays white.

One square with a rule is not a square that is safe. It says that there is a rule, and not that it works.

## Eight pages

| Page | You go there when |
|---|---|
| **Threat Explorer** | you have an email, and you want to know who has it, who opened it, and to take it out. The small version is called *Real-time detections* |
| **Data loss prevention** | something secret goes out: cards, passports, plans. It is of Purview |
| **Insider risk management** | the problem is a person of the house, and what they do in weeks. It is of Purview, and very few people may see it |
| **Risky users** | Entra believes that an account is not in the hands of its owner |
| **Defender for Cloud** | the problem is a machine, a database or a storage of Azure, AWS or Google |
| **App governance** | the problem is an app with permissions. It is in Defender for Cloud Apps |
| **Threat analytics** | Microsoft has written about an attack. The report says how it works, and if it has touched you: *Related incidents*, *Impacted assets*, *Endpoints exposure* |
| **Workbooks** | you want graphs, from a template or your own. A person who only looks needs the role *Workbook Reader* |

In `pages.csv` there are eight situations. Write the page of each one after the last comma.

[[pages]]

Five of them need a little more:

- **Threat Explorer.** An email can be *Phish* and *Delivered*. Look at **Primary override**: an order that won over Defender. *Allowed by organization policy* is a rule or a list of the company, and *Allowed by user policy* is the list of that person. Repair that, or the next one comes in. To approve that an email is taken out, you need the role **Search and Purge**.
- **Threat analytics.** *Analyst report* is the long text, with the steps of the attack and ideas for hunting. *Impacted assets* already have an alert. *Endpoints exposure* counts the ones that **could** fall, because they have the weakness. *Not available* in *Vulnerable devices* means that the threat has no known weakness, and not that you are safe. For the exposure you need to read *Vulnerability management* and *Exposure Management*. You can link your own detection rule to a report, and its incidents appear there.

- **Workbooks.** You take a *template* from the content hub, and *Save* makes a copy that is yours. The template does not change. If it is empty, look at which data it needs: perhaps nobody has connected them. Inside there are pieces: text, and questions in KQL that become a graph. At the top there is a **parameter**, such as the time, and each question uses it with `| where TimeGenerated {TimeRange}`: you change it once, and the whole page changes. To share it, you give a role on the workbook, *Workbook Reader* or *Workbook Contributor*. The other person needs permission to read the logs too.
- **Insider risk management.** An alert is confirmed, and becomes a **case** of one person. You look at *User activity*, what they did in weeks, and then you choose: *send a notice*, *escalate for investigation*, which opens a case of eDiscovery, or *resolve*, as benign or as a real violation. The page of a user in Defender shows this risk only if *data sharing* is on here.
- **Data loss prevention.** In the alert you see the policy, the file and the kind of secret. You can take away the link that was shared, put a label on the file, or delete it. **Activity explorer** shows what people did with the documents that have a label, for 30 days: copied to a USB, printed, sent.

The ones of Purview have a surprise. Since October 2026, what *Data loss prevention* sees does not make alerts in Defender: a rule of alert tuning, that comes already made, turns it into **behaviours**. They are not in the queue. They are in two tables, `BehaviorInfo` and `BehaviorEntities`, for whoever goes hunting. If you want the alerts back, you switch that rule off.

[[behavior]]

**Defender for Cloud** has a plan for each kind of thing, and each one asks for its own answer:

| The alert is about | You |
|---|---|
| a **Key Vault** | ask the person, also if you know the name: it may be a stolen account. If the secrets were read, change them all |
| a database, *successful brute force* | hurry. *Successful* means that they have a login |
| a **storage** | *on-upload* scanning looks at each file when it arrives, and *on-demand* when you ask |
| a **container** | *Isolate pod* cuts its network and keeps it to study. *Terminate pod* loses it |
| strange operations in a subscription | open the **Azure Activity log**: what was created, and by whom |

## Seven buttons

| Button | What it does | Can you go back? |
|---|---|---|
| **Confirm compromised** | tells Entra that the risk is real. The account goes up to high risk, and your policies act | yes |
| **Dismiss risk** | tells Entra that it was not. It does **not** change the password. With *Leaked credentials* the password must change, also without a strange login | |
| **Soft delete** | takes an email out of the mailboxes | yes |
| **Hard delete** | the same, and people cannot bring it back. An administrator can, with luck | almost no |
| **Suppression rule** | in Defender for Cloud, similar alerts go to *Dismissed* and do not call you. Add the entity, such as one scanner, or you silence too much. It is in the tab *Take action* of the alert | yes |
| **Email notification rule** | sends an email when there is an incident of the severity that you choose, for the groups of computers that you choose. It can send only one for each incident. Its page has three tabs: *Incidents*, *Actions* (what was done, alone or by hand, and if it failed) and *Threat analytics* (a new report) | yes |
| **Session policy** | in Defender for Cloud Apps: a person comes in, and there is something that they cannot do, such as download. It needs *Conditional Access App Control* | yes |

The tab *Take action* of Defender for Cloud has more: *Mitigate the threat*, for today, *Prevent future attacks*, for the next time, and a button that starts a Logic App.

Now `buttons.csv`. One of the seven is not used.

[[buttons]]

## The one that writes for you

**Security Copilot** is included with the licences Microsoft 365 E5 and E7. It arrives in phases, so a company with E5 may not have it yet. It brings an amount of work for each month. The other companies buy it by the hour. A page shows how much you have used. These are the words that they ask:

| Word | It is |
|---|---|
| **prompt** | what you ask |
| **promptbook** | some prompts in order, for a work that repeats: *investigate an incident* |
| **plugin** | where it can read: Defender, Sentinel, Entra, and others |
| **agent** | does a whole work alone, such as reading the emails that people report, with a verdict and its reasons. It does not look at alerts that a tuning rule has already resolved |
| **Security Compute Unit**, or SCU | what is spent. Without E5 or E7, it is bought by the hour |
| **guided responses** | cards in an incident, in order: triage, containment, investigation, remediation. You press the button, or not |

[[scu]]

## Three small things about rules

- A **custom detection rule** of Defender has its own page. There you see when it ran for the last time and if it failed, and you can run it now, change it or switch it off. *Triggered actions* is what it has done. To change it, you need permission for all its computers. A rule that has failed for a month does not make noise. Look at that list on Mondays.
- What Defender wants to do alone waits in the **Action center**: *Pending*, with *Approve* and *Reject*, and *History*, where you can undo. *Action source* says who gave the order: a person, or attack disruption. In the computers, the device group decides if it waits. In the mail, it always waits for your *yes*, unless somebody has changed that. Since 1 September 2026, Defender for Endpoint does not have a separate *automated investigation* that you can start: it is part of the antivirus.
- An **incident** is closed with a classification: *true positive*, *informational* (expected, as a test) or *false positive*. Do not leave it empty: it is how the rules get better.

[[note]]

## What you can do now

You bring the events of many laptops without an agent, you know which square of the map is white and what it costs to paint it, and for each problem you know the page and the button.

This was the last room of the road of Microsoft. If you want the certificate, this is the moment: sit down with the [study guide](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/sc-200), and mark what you could not explain to a friend.

Write your five lines in the notebook. Next comes **Who May Plug In?**.
