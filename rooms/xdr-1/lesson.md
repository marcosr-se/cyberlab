## Four alerts, or one attack?

This morning there are four alerts that matter. One speaks of a click. Another one, of an app. The third, of the domain controller, and the last one, of machines in the cloud. Four people of the night shift opened one each, and each one thought: *strange, but small*.

Nobody attacks a product. They attack a company, and they walk from one place to the next. **Microsoft Defender XDR** is the portal that puts all the products together, so that you can walk behind them:

| Product | What it watches |
|---|---|
| **Defender for Office 365** | the mail, its links, its files, and Teams |
| **Defender for Endpoint** | the computers |
| **Defender for Identity** | the domain controllers: strange tickets, somebody who asks for all the passwords |
| **Entra ID Protection** | the logins of the cloud, and how risky each person is |
| **Defender for Cloud Apps** | what people and apps do in Microsoft 365 and in others |
| **Defender for Cloud** | what you have in Azure, AWS and Google: machines, storage, databases |
| **Purview** | the documents: who sends the secret ones out, and what was done with them |

Press **Start machine**.

```run
cat NOTES.txt
```

[[product]]

## Pull the thread

An **alert** says one thing. Its **evidence** says who, where and with what. They are two tables, with the same `AlertId`:

```run
kql 'AlertInfo | where Severity in ("High", "Medium") | project Timestamp, ServiceSource, Severity, Title'
```

```
kql 'AlertInfo | where Title has "DCSync" | join kind=inner AlertEvidence on AlertId | project Title, EntityType, AccountUpn, DeviceName'
```

[[account]]

When two alerts share an account, a computer, an address or an app, Defender puts them in the same **incident**. If it does not see it, you do it by hand: you move the alert to the other incident. It never joins two incidents with different owners or different classifications, or when one is closed.

Each product may write another hour. Put all of them in UTC before you say what came first.

Do it here on paper. One alert has Mia and an app. Another one has that same address from outside. Follow it from alert to alert, and you have the four.

## An app that Mia opened the door to

Mia pressed the link. It was not a false page: it was the **real** page of Microsoft, and it asked *do you let this app read your mail?* She said yes. It is called **consent phishing**.

```
 a stolen password    ──►  you change it       ──►  the thief is outside
 a permission for an app ──►  you change the password ──►  the app goes on reading
```

The app has its own key, and it lasts until somebody takes it away. The moment is in `CloudAppEvents`, which also has what people do with the files of SharePoint:

```run
kql 'CloudAppEvents | where ActionType == "Consent to application." | project Timestamp, AccountDisplayName, ObjectName'
```

Three people said yes to something this week. Two of those apps are known in the house.

[[app]]

What did it read? Almost everything in Microsoft 365 goes through one door, **Microsoft Graph**, and `MicrosoftGraphActivityLogs` writes down each request: which app, for which person, to which address, and with which answer. It is not on by default. Somebody has to send it to the workspace, in the *diagnostic settings* of Entra.

```run
kql 'MicrosoftGraphActivityLogs | project TimeGenerated, RequestUri, ResponseStatusCode, IPAddress, Scopes | take 4'
```

The address from outside is in the alert of the app. Each email has its own `RequestUri`, that ends in `/messages/` and a number. The app asked for some of them twice, and some requests failed: `200` is *here you are*, `429` is *too many, wait*, and `403` is *you have no permission*. The text of the email is not there, only its address.

[[read]]

Two columns more. `SignInActivityId` is the same value as `UniqueTokenIdentifier` in `SigninLogs`: it joins a request with its login. And if `UserId` is empty and `Roles` has the permission, the app works as **itself**, for no person. Then no new password stops it. Only closing the app does.

Look also at the first thing that it asked: `$search=password`. In her mail there was the password of a service account.

## From the cloud to the house

Service accounts are for programs. They always work from the same place, at the same hours. So a new place is worth more than an alert:

```
kql 'IdentityLogonEvents | where AccountUpn startswith "ACCOUNT" | summarize count(), min(Timestamp) by DeviceName'
```

This table has what the domain controllers see, so it also knows the computers without Defender for Endpoint.

[[device]]

From there, the account asked the domain controller for a copy of all the passwords, as another controller would do. You know it from **Tickets and Old Hashes**: it is a **DCSync**. And one hour later it made four machines in Azure. Now the story is complete, and it has five doors.

These are three alerts of Defender for Identity:

| Alert | Its sign | What follows |
|---|---|---|
| **DCSync** | the one that asks for the copy is not a domain controller | change the password of `krbtgt`, the account that signs the tickets, **twice**. It remembers the last one, and with it they make false tickets |
| **Kerberoasting** | one account asks for the tickets of many services | they guess the passwords of those services at home |
| **Pass-the-ticket** | one ticket, in two computers | the ticket was stolen |

## Close the five

For each thing there is an action, and it is in a different product:

| Entity | Action | What it does |
|---|---|---|
| `User` | `ResetPassword` | the old password does not work any more |
| `User` | `RevokeSessions` | the sessions that were open are closed |
| `User` | `DisableUser` | nobody comes in with it. If the account is in the domain and in Entra, close both. In the domain, the sensor of Defender for Identity does it |
| `User` | `ConfirmCompromised` | tells Entra that the risk was real. If it was a mistake, you *dismiss* it |
| `App` | `DisableApp` | the app cannot come in any more. Then you also take away the permission that Mia gave, in Entra |
| `Device` | `Isolate` | the computer only speaks with Defender |
| `Email` | `SoftDelete` | takes the emails out of all the mailboxes. They can come back |

Begin with the emails, because they are still in the mailboxes of the others. To choose them you need a search. The one of Purview, **eDiscovery**, speaks **KeyQL**:

```
subject:"two words" AND from:some.example AND received>=2027-03-09
```

`AND`, `OR` and `NOT` go in capitals. There is no space after the `:`. With a space, it looks for that word in any place. `participants:` is the sender and all who receive. A search without any condition finds **everything**.

```run
cat search.txt
xdr search search.txt
```

`xdr` is a program of the lab. A search that is too wide takes good emails away from forty people, and those call you.

[[search]]

To look and to delete are two permissions. To delete with `New-ComplianceSearchAction -Purge` you need the role **Search And Purge**, and it does not touch the chats of Teams. And if the only member of a case leaves the company, an **eDiscovery Administrator** can open it: a *Manager* only sees their own.

Defender for Office 365 also does it alone, for two days after an email arrives: if it learns later that it was bad, it goes back for it. It is the **zero-hour auto purge**, or *ZAP*. What it did is in `EmailPostDeliveryEvents`. The older emails are your work.

Now write the whole answer in `~/response.csv`. For the emails, the value is the name of your search: `Email,search.txt,SoftDelete`. There is already one line, that somebody of the night shift wrote. It is not bad. It is not enough.

[[response]]

> When Defender is very sure and the attack is happening, it does part of this alone: it is the **automatic attack disruption**. You see what it did in the **Action center**, and you can undo it: you enable the user again from the incident. To know if it is still in force **now**, look at *Policy status*, in the tab *Activities* of the incident. To *contain a user* is not to close the account: the computers with Defender refuse it.
>
> In the tab *Evidence and Response*, *Pending approval* means that Defender waits for your *yes*.

## An alert that nobody reads any more

On the same morning there were nine alerts about PowerShell. They come each night, and they are Hugo's inventory. Nobody opens them now, and that is the problem: one of those nights, one will be real.

**Alert tuning** is a rule for what you already know. It has conditions, and an action:

| Action | What happens |
|---|---|
| `Hide alert` | it does not make an incident, and it is not in the queue. Only for alerts of Defender for Endpoint |
| `Resolve alert` | it arrives closed. You can count it |
| `Set as behavior` | it is not an alert any more. It goes to the table `BehaviorInfo`, for whoever hunts. Not for alerts of Office 365 or Defender for Cloud |

```run
cat tuning.yaml
xdr tuning tuning.yaml
```

It catches something that is not Hugo's. The conditions can look at `Title`, `CommandLine`, `Account`, `Device` and `FileName`, with `Equals`, `Contains` or `StartsWith`. All of them have to be true.

In YAML, a value with a `\` goes between single quotes.

[[tuning]]

## What the law will ask

In two weeks somebody will ask: *what did they read?* The answer is in the **audit** of Purview, which keeps what each person did in Microsoft 365. With `MailItemsAccessed` you see which emails were opened. Its type matters:

- **Bind**: one message, and its ID is there.
- **Sync**: a mail program copied the whole folder. Count all of it as read.

`SendAs` is another useful one: a colleague with permission sent an email in the name of that mailbox.

But it does not stay for ever:

| | It stays |
|---|---|
| Audit (Standard) | 180 days |
| Audit (Premium) | one year for the mail, the files and the logins. Up to ten, if you pay. Other services, such as Teams, stay 180 days until you write a *retention policy* |

A better licence does not bring back what is already gone.

You need the role *Audit Logs*, or *View-Only Audit Logs*, and then you fill in a form: from when until when, in **UTC**; which activities, by their name; and which people. The answer takes a while, and you can take it away as a CSV. What happened in the last hour may not be there yet. In PowerShell, the same search is `Search-UnifiedAuditLog`. This is the form, in a file:

```run
cat audit.yaml
xdr audit audit.yaml
```

Ask only what you were asked: **what was opened in the mailbox of Mia, on the 9th and the 10th of March**. More than that is to look at the work of a person without a reason.

[[audit]]

An incident with many hands also needs a **case**: who does what, until when, with what proof. You did it by hand in **A Queue of Forty Alerts**. The portal has two kinds:

| | It begins | To work on it you need |
|---|---|---|
| **incident case** | alone, from an incident. If you resolve it, its alerts are resolved too | permission to manage the data of security |
| **generic case** | you create it, for example for a hunt. In *Linked objects* you add incidents and indicators | permission to manage the alerts |

Both have an owner, a status, a priority, tasks with a date, comments and files. All that anybody does stays written down in the *activity history*: who, what and when.

**Security Copilot** is in many of those pages: it summarises an incident, explains a script with its techniques of ATT&CK, and writes KQL for you. Read it as you read a new colleague. It is fast, it writes well, and sometimes it is wrong. Before you do what it says, look at the line of the log that proves it.

And so that an incident like this does not wait until the morning: in *Settings*, *Microsoft Defender XDR*, there is *Email notifications*. It has a tab for incidents, one for the actions that somebody or something takes, and one for the new reports of threats. Choose the severity, and send it to a group and not to one person.

[[note]]

## Once, in the real one

These things need licences that a student does not have. Look at them where Microsoft shows them:

- [The page of the SC-200](https://learn.microsoft.com/en-us/credentials/certifications/security-operations-analyst/) has the study guide, a practice test, and a copy of the screen of the exam, to try its buttons.
- The [ninja training of Defender XDR](https://techcommunity.microsoft.com/blog/microsoftthreatprotectionblog/become-a-microsoft-defender-xdr-ninja/1789376) puts in order the videos and the pages.

## What you can do now

You know which product sees each step, you join four alerts into one attack, you take away the permission of an app, you find the emails without taking the good ones, you close all the doors and not only one, and you silence an alert without going blind.

Write your five lines in the notebook. Next comes **A Year in One Question**.
