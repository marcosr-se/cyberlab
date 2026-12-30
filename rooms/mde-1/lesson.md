## Leo's laptop is slow

*Since I installed the program for the meetings*, he says. Leo is at home, two hundred kilometres away. You are not going to touch his laptop. You do not need to.

An antivirus looks at files, one by one. An **EDR** writes down everything that a computer does, and lets you go in from far away. The one of Microsoft is called **Defender for Endpoint**. In the companies that use Microsoft, it is where an analyst spends most of the day.

```
 the laptop, with its sensor ──► Defender portal ──► the tables Device…     you ask
                              ◄──────────────────── isolate, collect, clean   you act
```

Press **Start machine**.

```run
cat NOTES.txt
```

Today you do the whole road: prepare the house, investigate, clean, and close the door behind you.

## The switches of the house

They are in *Settings*, *Endpoints*, *Advanced features*. The exam likes them, because many protections do nothing until somebody turns them on:

| Switch | What it does |
|---|---|
| **Tamper protection** | nobody can turn Defender off in the computer, not even an administrator, nor an attacker who is one |
| **EDR in block mode** | Defender stops what the EDR sees, also when the main antivirus is of another company |
| **Live response** | lets you open a session in a computer. Servers have their own switch |
| **Custom network indicators** | lets you block an address or a website for everybody |
| **Allow or block file** | lets you block a file for everybody |
| **Web content filtering** | closes whole kinds of website |

Next to them, in *Rules*, there are the ones that tell the automatic part what to do:

| Setting | What it does |
|---|---|
| **Indicators** | what is always allowed, or always blocked. You make two at the end of this room |
| **Automation uploads** | which files, by their extension, go up to Microsoft to be studied while Defender investigates alone. Its *memory* part does the same with the memory of a strange process |
| **Automation folder exclusions** | folders that the automatic investigation does not touch. The antivirus still looks at them. Write the name of the file too, or an attacker has a good place to hide |

[[feature]]

## Each computer in its group

A **device group** decides two things: who may touch those computers, and how much Defender repairs **alone**. A laptop with a virus is cleaned alone, and nobody minds. The server that pays the salaries is different.

| In `groups.yaml` | Its name in the portal |
|---|---|
| `full` | Full: it repairs everything alone |
| `semi-non-temp` | Semi: it only repairs alone in the temporary folders |
| `semi-core` | Semi: it asks for the folders of Windows |
| `semi-all` | Semi: it always asks, for all folders |
| `none` | it does not repair |

What waits for a *yes* is in the **Action center**, and after seven days it goes away.

`access` is the team that may see and touch those computers. It is a group of Entra ID, and it needs a role in Defender first: the role says **what** they can do, and the device group says **where**. A group without a team is open to everybody who comes into the portal.

A computer can fit in many groups, and it goes into **one**: the one with the best rank. The rank 1 is the best.

```run
cat groups.yaml
mde groups groups.yaml
```

`mde` is a program of this lab. In the portal it is a page with arrows, to go up and down.

[[groups]]

## From watching to blocking

You know the **ASR rules** from **Locking Down Windows**: they stop things that honest programs almost never do. You also know the way: first `Audit`, look at a week, and then `Block`.

Where is that week? In the table `DeviceEvents`, and each rule writes with its own name:

```run
kql 'DeviceEvents | where ActionType startswith "Asr" | summarize count() by ActionType, FolderPath'
mde asr asr.yaml
```

One of those is a program of the house, that opens from Excel every day. The others are not. An **exclusion** is a hole, so make it small: one path, complete, and only in the rule that needs it.

```
  exclusions:
    - C:\Program Files\Something\program.exe
```

[[asr]]

> Look at the line of LSASS. It was in `Audit`, and that is why it is only written down. It is Leo's laptop.

## What happened, minute by minute

The page of a device has a **timeline**: everything, in order. With KQL you make the same one. The tables `Device…` have almost the same columns, so you can put one on top of another with `union`:

```run
kql 'union DeviceProcessEvents, DeviceFileEvents, DeviceNetworkEvents, DeviceRegistryEvents | where DeviceName == "lt-leo" and Timestamp > ago(6h) | sort by Timestamp asc | project Timestamp, ActionType, InitiatingProcessFileName, FileName, RemoteIP, RegistryValueName'
```

Read it like a story: the browser brings an installer, the installer leaves another program with a serious name, and that one writes itself in the place of what starts with Windows, and calls home.

[[dropped]]

Is it only Leo? The name does not help you: in each computer it is another one. The content is the same, and so its **SHA-256** is the same. `DeviceFileEvents` has it.

[[reach]]

## The bag with everything inside

The timeline has a lot, and not all. So you ask the laptop for its **investigation package**. It is a compressed file with some folders, each about one thing. Here it is already open:

```run
ls package
cat package/Autoruns/Run.txt
```

Something that starts with Windows is only one way to come back. The other one has an hour. Look in *Scheduled tasks*, and read what each one starts. The name can say anything.

[[task]]

## Close, look and clean

First you put the laptop in a corner, and then you clean. You have several ways to do it:

| Action | What it does |
|---|---|
| **Isolate**, full | the laptop only speaks with Defender |
| **Isolate**, selective | that, and also with what you leave out, such as Teams |
| **Contain device** | for something that does **not** have Defender: all the others stop speaking with it |
| **Restrict app execution** | only what Microsoft has signed can start |
| **Run antivirus scan** | quick, or full |

[[contain]]

Then you go in. **Live response** gives you a session with its own commands:

```run
live-response lt-leo help
live-response lt-leo processes
live-response lt-leo persistence
```

Without a command at the end, you stay inside, until you write `exit`.

The order matters, and there are two traps:

1. **Copy before you delete.** `getfile` brings the program to `~/evidence`. Without it, nobody can study what it did.
2. **First what brings it back, and then the program.** If you stop the process and forget the task, in half an hour it is there again.

`remediate file` does not destroy: it puts the file in **quarantine**. And that program has a second copy of itself, with another name, in the folder that the task reads.

[[clean]]

> All that you do in a session stays written down, with your name. That is good for you.

## The door behind you

Leo's laptop is clean. The program is still in some others, and tomorrow somebody will download it again. An **indicator** is an order for all the computers at once: this file, this address or this website, *no*.

| Type | Best action |
|---|---|
| `FileSha256` | `BlockAndRemediate`: it does not start, and it goes to quarantine where it already is |
| `IpAddress` and `Url` | `Block` |

You can write them one by one, or bring a file:

```run
cat indicators.csv
```

The SHA-256 of a file comes from `live-response lt-leo fileinfo PATH`, or from `sha256sum` with your copy. The address is in the timeline.

If one indicator allows a file and another blocks the same file, the block wins. And an indicator of a **certificate** wins over the one of a file.

[[indicators]]

## What this lab does not have

Defender for Endpoint needs a licence. Microsoft has a trial, and it asks for an email of a company. If you cannot have one, look at these once:

- [Take response actions on a device](https://learn.microsoft.com/en-us/defender-endpoint/respond-machine-alerts), with a picture of each button.
- **Automatic attack disruption**, which comes now.
- **Custom data collection**, which comes after it.

**Automatic attack disruption.** When Defender is very sure of an attack that is happening now, it isolates a computer or closes an account alone, without waiting for you. You see it with a label in the incident, and you can undo it. To do all that it can, it needs this:

1. Device groups in `full`, or at least in one of the *semi*. A group with *No automated response* stays out.
2. *Device discovery* in *Standard*, so that it can contain a computer that has no Defender.
3. The other products connected, each one for its part: with the sensors of Defender for Identity it can close an account of the domain, and with Office 365 in Defender for Cloud Apps it sees what happens in the mail.

If there is an account that must never be closed, you leave it out in *Settings*, *Microsoft Defender XDR*, *Automated response*, *Identities*. For computers, you do it with their group. Each exclusion is a place where the attack goes on, so Microsoft does not recommend them.

**Custom data collection.** The sensor does not send everything. If you need the files of one folder, you make a rule in *Settings*, *Endpoints*, *Rules*, with four parts:

| Part | For example |
|---|---|
| the table | `DeviceCustomFileEvents` |
| the action, and the conditions | a file is created, and the folder begins with `C:\Plans` |
| which computers | all of them, or the ones with a **dynamic tag**: a tag that a rule puts. The ones that you write by hand do not work here |
| where it goes | a workspace of Sentinel. Without one connected, there is no rule |

Each computer sends 75,000 events a day for each rule, at most. Then that rule is quiet until the next day.

[[note]]

## What you can do now

You decide which computers repair themselves and which ones ask, you take a rule from *watch* to *block* without stopping Accounting, you read a laptop minute by minute, you clean it from far away in the right order, and you close the door for all the others.

Write your five lines in the notebook. Next comes **Four Alerts, One Thief**.
