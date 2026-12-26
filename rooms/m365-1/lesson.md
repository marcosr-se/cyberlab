## An email from the right address

Nina looks after the payments at Lantern. This morning she received an invoice from Vera, the director. The address was the real one. The conversation was a real one too. Only the bank account was new.

Press **Start machine**, and read what Nina has sent you:

```run
cd ~/office
cat nina.txt
```

You know the name of this from **Who Is Out There**: business email compromise. In **Hook, Line and Sinker** the sender was false. Here nothing is false. Somebody is writing from **inside** the mailbox of Vera.

It is a quarter to eleven, and the payments go out at twelve.

The mail, the documents and the accounts of Lantern are not in a machine that you can switch off. They are in **Microsoft 365**, on the computers of Microsoft. The accounts live in **Microsoft Entra ID**, which was called Azure AD until 2023. Many companies in Spain work like this, so it is one of the first things that a junior analyst sees.

```
                         Microsoft Entra ID              who are you? may you come in?
                                 │
          ┌──────────────┬───────┴──────┬──────────────┐
       Outlook       SharePoint       Teams       other programs
       the mail      the documents    the talk    that ask for permission
```

| Word | What it is |
|---|---|
| **tenant** | the part of that cloud that belongs to one company. Ours is Lantern |
| **user** | an account, such as `vera@lantern.example`. That long name is the **UPN** |
| **group** | several accounts together, to give them something at once |
| **role** | what an account may manage. The biggest one is `Global Administrator` |
| **application** | a program that comes in with a permission that somebody gave it |

In the cloud there is no wall of the office. Anybody in the world can open the login page. So the account **is** the wall.

## What a sign-in writes down

You have three tables, from Friday to this morning, and `kql` from **Same Question, Other Words**. The people and the addresses are invented. The names of the tables, of the columns and of the codes are the real ones:

| Table | What is in it |
|---|---|
| `SigninLogs` | who tried to come in |
| `AuditLogs` | what changed in the directory: accounts, second factors, permissions |
| `OfficeActivity` | what was done with the mail and the documents |

```run
kql 'SigninLogs | count'
kql 'SigninLogs | project TimeGenerated, UserPrincipalName, AppDisplayName, IPAddress, Location | take 3'
kql 'SigninLogs | project ClientAppUsed, ResultType, AuthenticationRequirement, ConditionalAccessStatus | take 3'
```

| Column | What it says |
|---|---|
| `TimeGenerated` | when, in UTC. In October, Spain is two hours later |
| `UserPrincipalName`, `AppDisplayName` | which account, and to open what |
| `IPAddress`, `Location` | from which address, and its country, with two letters |
| `ClientAppUsed` | with what kind of program |
| `ResultType` | how it ended, with a number |
| `AuthenticationRequirement` | whether one factor was enough, or more were asked for |
| `ConditionalAccessStatus` | what the rules of the company said. You will write those rules today |

The numbers are the first thing that you learn by heart in this work:

| `ResultType` | It means |
|---|---|
| `0` | it came in |
| `50126` | wrong name or password |
| `50053` | too many failures: the account is locked, or the address is a bad one |
| `50057` | the account is closed |
| `500121` | the password was **good**, and the second step did not finish |
| `53003` | everything was good, and a rule of the company said no |

Look at `500121` again. It is a failure, and it is bad news: somebody has the password.

> In these tables `ResultType` is a text, not a number. It goes in quotes: `ResultType == "0"`.

## A journey that nobody made

Vera cannot be in Lisbon at eight and in Brazil at nine. It is called an **impossible journey** (*impossible travel*), and it is a famous alert. Ask for it yourself: accounts that came in from more than one country. `make_set( … )` writes the different values in one cell.

```run
kql 'SigninLogs | where ResultType == "0" | summarize Countries = dcount(Location), Where = make_set(Location) by UserPrincipalName | where Countries > 1'
```

Six accounts! Do you close the six? Wait. The country is a guess, made from the address, and an address can lie without wanting to:

| What happens | What you see |
|---|---|
| the company pays for a **VPN** that goes out in another country | several people of ours, from one address, every day |
| a **telephone** goes out to the internet where its operator wants | one person, one address, since long ago, and no failures |
| the person is really travelling | one new address, and somebody who can tell you about it |
| somebody has the password | an address that appears one day, with failures before the yes |

So do not look at the country. Look at **the life of the address**: since when, how many people, how many failures. `min( … )` gives the smallest value, and for a time that is the first one.

```run
kql 'SigninLogs | where Location == "ES" | summarize First = min(TimeGenerated), Good = countif(ResultType == "0"), Bad = countif(ResultType != "0"), People = dcount(UserPrincipalName) by IPAddress | take 5'
```

[[door]]

## Is it you? Is it you? Is it you?

The second step of Vera was switched on. And they came in. How?

With the password in their hand, they asked again and again, while she slept. Each time, her telephone lit up. You know it as **MFA fatigue**. It works because people want to sleep.

There is a cure, and today it is on for everybody who uses the application of Microsoft: **number matching**. The page shows two digits, and you have to type them in the telephone. Who only sees the telephone does not know the digits, so a tired *yes* is not enough.

And then they rang her. *I am from Computers. Type the number that I tell you.* The cure was good, and they went round it with a voice. Against that there are two things: a key or a **passkey**, which has no number to say aloud, and a sentence that everybody has heard before: *we never call you to ask for that*.

[[prompts]]

One request at eight in the morning is a person who left the telephone in the kitchen. Several in an hour, in the middle of the night, deserve an alert.

## The door without a second lock

Some programs are older than the second step. They send a name and a password, and they have no place to ask for anything else. It is called **legacy authentication**. For an attacker they are a gift: a stolen password is enough.

Microsoft has closed this for IMAP, POP and ActiveSync, the old ways of reading mail. One was left for longer, because of the printers that send what they scan: **SMTP** with a password. During 2027 Microsoft is switching that one off too. In our story, Lantern still has it open. In the table it is called `Authenticated SMTP`:

```run
kql 'SigninLogs | where ClientAppUsed == "Authenticated SMTP" | summarize People = dcount(UserPrincipalName), Times = count() by IPAddress, Location, ResultType'
```

Many accounts, once each, from far away, and all of them `50126`. You know that shape: password spraying. They choose this door because here nobody asks for the second step.

So you are going to close it. Before you close anything, find out **who still uses it**, and tell them. If not, on Tuesday something stops working, and on Wednesday somebody opens it again *for a moment*.

[[old]]

## What the stranger left behind

A stolen password can be changed. Whoever knows this trade does not depend on it: in the first minutes they leave another way of coming back. Look at `AuditLogs`. In the real one, `InitiatedBy` and `TargetResources` are long pieces of JSON. Here they are only the name.

```run
kql 'AuditLogs | summarize count() by OperationName'
kql 'AuditLogs | where OperationName == "User registered security info"'
```

**A second factor of their own.** Look for Vera in what you have just seen. That new telephone is not hers. With it, they can answer *yes, it is me* by themselves.

**An application with permission.** In **Tokens and Trust** you saw *Continue with…*. The same page can also ask you for things:

```
   ┌─────────────────────────────────────────┐
   │  Colour Helper                          │
   │  unverified                             │  ◄── nobody has checked who made it
   │                                         │
   │  This app would like to:                │
   │   - Read your mail                      │  ◄── Mail.Read
   │   - Maintain access to data             │  ◄── offline_access: also when you are not there
   │                                         │
   │              [ Cancel ]   [ Accept ]    │
   └─────────────────────────────────────────┘
```

To press *Accept* is called **consent**. From then on the application comes in by its own way, without asking for the password. It can also be the whole trick: the page is really of Microsoft, there is no false login, and the person only presses a button.

| | |
|---|---|
| **recognise it** | a new name, no verified publisher, and it asks for much more than its work needs |
| **review it** | who said yes, when, and for what: *Consent to application*, in `AuditLogs` |
| **take it away** | remove its permissions in *Enterprise applications*, and block it for everybody |
| **so that it does not happen again** | people may only say yes to verified publishers, and to small permissions. For the rest, they ask an administrator |

[[app]]

## A rule that hides the post

Your mail has rules: *what comes from the newsletter goes to that folder*. A stranger in a mailbox makes one too. The real supplier may write *we have not changed our bank*, and Vera must not see it.

There are two classics: a rule that **sends a copy outside** (`ForwardTo`, `RedirectTo`), and a rule that **hides** (`MoveToFolder`, `DeleteMessage`, `MarkAsRead`). For the first one there is a switch for the whole company, which forbids automatic forwarding to outside. Have a look at yours: its value by default does not mean the same in all the companies.

In `OfficeActivity` the operation is called `New-InboxRule`, and the column `Parameters` says what it does. This is a normal one:

```run
kql 'OfficeActivity | where Parameters has "news.example" | project UserId, ClientIP, Parameters'
```

(If the person uses Outlook for Windows, the operation has another name, `UpdateInboxRules`. Look for the two.)

[[folder]]

Now the money. In a fraud like this one there is no program and no broken door. There is a person who does their work well, with a wrong number. You have the invoices that go out at twelve, and the account of each supplier, as somebody checked it by telephone:

```run
cat invoices.csv
cat suppliers.csv
```

`grep` can take away everything that you already trust. `-v` is *the lines that do not have it*, and `-F -f` takes the words from a file, as in **Who Is Out There**.

[[invoice]]

This one is closed with a habit, and not with a program: **an account does not change by email**. Somebody rings the supplier, at the number that we already had. For big payments, two people.

## Anybody with the link

One more door, and no stranger opened this one. When you share a document, there are several answers to *with whom?*:

| The link is good for… | |
|---|---|
| these people | they have to say who they are |
| anybody in the company | it is of no use outside |
| **anybody** who has the link | nobody asks for anything. In the log, the user is `anonymous` |

The last one is comfortable, and it travels. Somebody forwards it, and it goes on working. For the catalogue it is right. That is why the folder `Press` of Lantern has them.

The operations are `AnonymousLinkCreated` and `AnonymousLinkUsed`, and `OfficeObjectId` is the document. One customer who opens it thirty times is not a problem. Many different addresses are.

[[file]]

How do you close it? You remove the link, and not only the file from your screen. Then, for the whole company: the links for anybody end by themselves in some days, or are not allowed outside `Press`.

## If … then …

All this week somebody has been deciding by hand. The rules that decide alone, at each sign-in, are called **conditional access**. Each one is an *if … then …*:

```
   IF     who          to what        with what           from where
          everybody    any program    an old program      outside the office
          the admins   the mail       a browser           ...

   THEN   let them in   ·   ask for more: a second step, a computer of ours   ·   block
```

They are looked at **after** the password. And if several fit, all of them have to be happy. A single *block* wins, as in the cloud of Amazon.

They are not in every licence, and you will be asked about it:

| Licence of Entra ID | What it has |
|---|---|
| **Free** | *security defaults*: one switch, for everybody, with no exceptions. It asks for the second step and blocks the old programs. For a small company it is a very good button |
| **P1** (also inside Business Premium) | conditional access, written by you |
| **P2** | besides, the **risk**: *this sign-in looks strange*, as one more condition |

Two habits, before you touch them:

- **First, only write it down.** A policy can be in *report-only*: it is worked out at each sign-in, and it does nothing. You leave it a week, and you look at who would have stayed outside.
- **Two accounts stay out.** You know the account for emergencies from **Who Still Has a Key?**. Microsoft asks for two at least, and no policy that blocks may touch them. If you make a mistake in a rule, they are the only way back. They have a key of their own, in a safe, and each use rings.

## Fifteen situations

Today, at Lantern, the second step is switched on person by person, and there are people without it. Ada is preparing four policies to end with that. Here they are, with the names that Microsoft uses:

```run
less policies.json
```

| Piece | What it says |
|---|---|
| `state` | `enabled`, `disabled`, or `enabledForReportingButNotEnforced`, which is report-only |
| `includeUsers`, `excludeUsers` | for whom, and who stays out. `All` is everybody |
| `includeRoles` | the ones with that role. (In the real one there is a long number here) |
| `includeApplications` | `All`, or only some. `Office365` is the mail and the documents |
| `clientAppTypes` | `browser`, `mobileAppsAndDesktopClients`, and two old ones: `exchangeActiveSync` and `other` |
| `includeLocations`, `excludeLocations` | `All`, or `AllTrusted`: the places that we have marked as ours |
| `builtInControls` | what is asked for: `mfa`, `compliantDevice` (a computer of ours, and healthy) or `block` |
| `operator` | `AND`: all of that. `OR`: one of them is enough |

What Ada wants, in words:

1. **Everybody** gives a second step, for **every** program.
2. **No old program** comes in, of either of the two kinds. Only the printer may.
3. **The printer** comes in from the office, and from nowhere else.
4. **The administrators** need the second step **and** a computer of ours.
5. **The two emergency accounts** come in always.

Microsoft has a button, *What If*, to try a policy with an invented person. Here it is a small program. Alone, it tries fifteen situations. With a number, it says what each policy thinks of that one:

```run
whatif
whatif 13
```

Open the file with `nano policies.json`, and change one thing at a time. A list goes between `[ ]`, with commas and quotes: `["tom", "mia"]`.

[[policies]]

The most common hole is a name in `excludeUsers`. Somebody had a problem on a Friday, and was taken out *until Monday*. So each exception has an owner and an end, and is looked at in the access review.

## Close in the right order

You know enough about last night. Now you get them out of the account of Vera, and the order matters. To change the password first feels right. But think of what the stranger still has:

| They have | Does a new password take it away? |
|---|---|
| the browser that is open now | not always at once. A pass that is already given can last about one hour |
| the telephone that they added | no |
| the rule in the mailbox | no |
| the permission of the application | no. It is still written there |

So:

| | Step | Why here |
|---|---|---|
| 1 | **Block sign-in** | nobody comes in while you work |
| 2 | **Revoke the sessions** | no pass is renewed. In the mail and the documents they end almost at once, and in other programs in about one hour |
| 3 | **Change the password** | the old one is known |
| 4 | **Look at what was added**: second factors, applications, rules, roles | here is their way back |
| 5 | **Open the account again**, with her, and with a second factor that is hers | not before 4 |
| 6 | **Tell people** | whoever received something from that mailbox |

And talk to Vera by telephone. Whoever has her mailbox reads your emails too.

[[order]]

## How long does it remember?

Vera asks if this began on Sunday, or in the summer. You can only answer with what is kept, and it is less than people think:

| Record | How long, if nobody changes anything |
|---|---|
| sign-ins and changes of Entra ID | **7 days** with the free licence, **30 days** with P1 or P2 |
| the audit log of Microsoft 365 (Purview): mail, documents | **180 days**. One year for the people with the biggest licence, E5 |

To buy the better licence today does not bring back last month. So the first thing in a case like this is to **take a copy out**. And for the next case, those records go every day to a place of yours, such as Sentinel. There the first 90 days are free, and you decide the rest and pay for it: up to two years ready to search, and up to twelve in the cheap store.

It is twenty past eleven. Two people are waiting for a call.

[[noon]]

## What you can do now

You can read a sign-in and tell a stolen account from a VPN. You know the four things that a stranger leaves behind, and where each one is written. You can write *if … then …* without leaving yourself outside, and close an account in an order that you can explain. In an interview, *what would you do with a stolen Microsoft 365 account?* is a very common question, and you have just done it.

For the day when it is real, keep the page of Microsoft with these same steps and the button for each one: [Respond to a compromised email account](https://learn.microsoft.com/en-us/defender-office-365/responding-to-a-compromised-email-account).

Write your five lines in the notebook. Today you repaired rules that were written in a file. In many companies, the whole cloud is written like that, and the hole can be found before it exists: **Buildings Written in a File**. And if one day you prepare a certification, the official names of all this are in **The Words of the Exam**.
