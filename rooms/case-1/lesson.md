## Nine o'clock, forty alerts

You sit down with your coffee. The colleague of the night has gone home, and the queue has forty lines. Nobody has looked at them. That is a normal morning for a level 1 analyst.

Four words get mixed up, also in job interviews. It is a funnel:

```
  event       a line in a record             thousands every hour
    └─► alert     a rule warned              forty this morning
          └─► case      what you investigate: one or several alerts, one story
                └─► incident   a case that is real, and hurts
```

An alert is a question. An incident is an answer. In between there is a person, and today it is you.

Press **Start machine**. Lantern and its morning are invented, and all the times are in UTC:

```run
cd ~/queue
cut -d, -f1-7 alerts.csv | column -s, -t | less
```

(`q` closes it.) Next to the queue you have the tables that you will need: `assets.csv`, `people.csv`, `whois.csv`, `reputation.csv`, `seen.csv` and `changes.csv`.

## What goes first

You cannot take them from top to bottom. In **A Day in the SOC** you saw the difference: the **severity** is what the rule says, and the **priority** is what you decide. The rule does not know Lantern. You ask four things that it cannot know:

| Ask | It goes up when… |
|---|---|
| **Which machine?** | everybody needs it, or it has the data of the customers |
| **Which person?** | they pay, they command, or they administer |
| **When?** | it is still happening. What is finished can wait |
| **What is it part of?** | there are more alerts with the same name in them |

Start with the loud ones. In `grep -E`, the sign `|` means *or*:

```run
grep -E ',(critical|high),' alerts.csv
cat assets.csv
cat people.csv
```

[[first]]

Look at what has just happened: the only `critical` one goes to the end of the queue. Something bad was found in a laptop that is alone, and it was deleted five hours ago.

## Pull the thread

An attack does not set off *one* alert. It sets off five small ones, with five different names, and each one alone looks like nothing. The most useful thing you can do in a queue is to put them together: one **case**, and not five.

What joins them is a **value** that appears in both: a person, an address, a domain, a file. You pull from one, and new ones come out:

```
  a name ──► 4 alerts, and in them a domain and two addresses ──► more alerts ──► …
```

You know the tool from **Who Is Out There**: a list of words in a file, and `grep -F -w -f`. Try it with a value that does **not** work:

```run
echo svc-copies > ~/thread.txt
grep -F -w -f ~/thread.txt alerts.csv | wc -l
```

More than twenty. That account makes the copies of four machines all night long. A value that is everywhere joins nothing. A good thread is rare.

Now do it with the person of the first question. Write the name in the file, look at what comes out, and add every address and every domain that you see. (`>` begins the file again, and `>>` adds a line.) Stop when nothing new comes out.

[[case]]

Read those lines again, in order, as a story: an email, a login from far away, a rule that hides emails, the VPN, a server. Most of the severities are `low`. The rules did not lie. They only saw one step each.

## Ask about a stranger

You have an address and a domain that you do not know. To find out about them is called **enrichment**: you add to the alert what others know. Three questions, and a table for each one:

| The question | Here | In real life |
|---|---|---|
| Who owns it, and since when? | `whois.csv` | **whois** or RDAP, the public registers of domains and addresses |
| Has somebody said that it is bad? | `reputation.csv` | VirusTotal, AbuseIPDB, and others |
| Have **we** seen it before? | `seen.csv` | your own records |

Look for the domain of your case in the three. This is one of the others, the one of a supplier:

```run
grep -E '^value|glass|vidro' whois.csv
grep -E '^value|glass|vidro' reputation.csv
grep -E '^value|glass|vidro' seen.csv
```

[[age]]

Now compare the two in `reputation.csv`. They say the same: *0 of 90, nothing known*. One is a supplier and the other one is a trap. So learn what a reputation does **not** say:

| It says | It does not mean |
|---|---|
| *nothing known* | that it is good. It may have been born on Friday |
| *bad* | that it is bad **today**, or that it is the same owner. One address can have thousands of websites |
| *31 of 70* | that it is *44 % bad*. Look at **what** they say: advertising is not a thief |

The best table of the three is almost always yours, `seen.csv`. A domain that 25 computers have visited for a month is a habit. One that arrived this morning is a question.

One more piece that a SIEM often puts there alone: **GeoIP**, the country of an address. It is a guess, made from a list. A VPN, or a list that is old, puts anybody in any country. It is good for *this is strange for this person*, and bad for *this comes from the thief's country*.

## Do not ring the bell

There is somebody on the other side, and they are looking too. Some of your questions reach them. To take care of what you give away is called **OPSEC** (*Operational Security*):

| You… | Who finds out |
|---|---|
| look in your own records | nobody |
| look up a domain in a public register, or a hash in a public site | that site, and not the attacker |
| **upload** a file to a public site | whoever pays that site can download it, the attacker too, and with your customers inside |
| open the page of the attacker, or knock at their server | **the attacker**: your address, the time, and that somebody has begun to look |

Many false emails have a link that is different for each person. If you open it *only to see*, you tell them two things: this email was read, and whose it was.

That is why you look for the **hash** first, as in **Hook, Line and Sinker**. If nobody knows it, there are closed machines to open things in, and somebody decides if it may go outside. The label of the document counts too: `TLP:RED` does not go into any website.

[[quiet]]

## Write as if you were leaving

In two hours somebody else may have your case. The notes are for them, and for you on Thursday. Five columns, and one line for each step:

| Time (UTC) | What I saw | What I think | What I did | What is missing |
|---|---|---|---|---|
| 09:12 | the mailbox has a new rule: *invoice* goes to `RSS` | somebody does not want the answers to be seen | nothing yet | who made the rule, and from where |

The important line is the one between the second column and the third. A **fact** has a record behind it, and another person would see the same. An **opinion** is what you make of it. You need both, and never in the same column.

Look at a small thing: *the account of Tom logged in*, and not *Tom logged in*. The record knows the account. It does not know whose fingers they were.

The first version of the notes of your case is already written:

```run
cat notes.txt
```

[[facts]]

## The story that you like

Your head wants to finish, and it plays tricks on you. Two of them have a name:

- **Anchoring.** The first thing that you hear decides the rest. If somebody says *that person must be travelling*, you will spend an hour looking at flights.
- **Confirmation bias.** You look for what says that you are right, and you do not look for what says that you are wrong.

There is a cheap cure, from the CIA of the seventies: the **analysis of competing hypotheses**. You write all the stories, and next to them the evidence. For example, why is the kitchen dark?

| What I see | The bulb is broken | There is no electricity | Nobody has pressed the switch |
|---|---|---|---|
| there is no light | fits | fits | fits |
| the fridge is humming | fits | **does not fit** | fits |
| the switch is down | fits | fits | **does not fit** |

Read it by rows. The first one is the reason why you came, and it helps you with nothing: it fits with everything. And you do not choose the story with more *fits*. You choose the one with **fewer** *does not fit*.

[[rows]]

## What the computers did not see

Leave the queue for a moment, and look at a case of last month. On Thursday 9 September, at 18:44, the computer `pc-14` changed the bank account of a supplier of glass. It was done with the account of Marta, and Marta was at home. No rule warned.

Some witnesses are not in the SIEM. You have to go and ask them:

| Witness | What it can say | Careful |
|---|---|---|
| the log of the doors (*physical access log*) | which **card** opened, and when | a card is not a person, and somebody can walk in behind |
| the camera (*surveillance footage*) | who it was | its clock can be wrong, and it is deleted after some weeks |
| the **accounts** department | if the invoice is real, if it has been paid, and if somebody called the supplier, at the usual number, to ask about the change | they know the money, and not the logins |
| **Human Resources** (HR) | who works here, who is on holiday, who is leaving and on which day | call them as soon as a colleague is part of the story, and **before** you talk to that colleague |

The small boxes also remember, and almost nobody asks them. They keep their notes for a few days only, so ask soon:

| Box | What it writes |
|---|---|
| **printer** | which document, how many pages, from which computer and at what time |
| **switch** | in which plug of the wall something was connected, and when |
| **firewall** | who talked with whom outside, and how much went out |

With HR and a lawyer, somebody decides what is asked and what is looked at. You bring facts, and you tell only who needs to know. If it was a colleague, nobody has warned them. If it was not, you have not accused an innocent person in the corridor.

Here are the doors and the computer, side by side. `keyboard` means that somebody was sitting there:

```
  THE DOOR OF THE OFFICE       pc-14
  08:31  in   marta            08:33  login-ok        marta  keyboard
  08:40  in   joao             17:31  locked          marta
  09:02  in   ines             18:41  login-ok        marta  keyboard
  17:36  out  marta            18:44  new bank account for the supplier
  18:10  out  joao             18:55  logout          marta
  18:20  out  ines
  18:39  in   carla
  18:58  out  carla
```

[[door]]

## Before they are deleted

HR looks up the name of that card. The person has been on holiday since Monday, on another continent, and the card is in the hotel with them. So whose hand was it? Only the camera knows.

Most cameras write over the old days. In Spain, a video of this kind is kept for one month at most, unless it proves an attack on people or things. So ask for it on the **first** day, in writing: the camera, from when to when, a copy, and its hash.

And ask what time the camera thinks that it is. Ada stood in front of it at 10:00, with a good clock in her hand. On the screen it said 10:07.

[[camera]]

The video shows somebody whom nobody knows, with a white card. The cards of Lantern are blue. The accounts department has more: the invoice is real, nobody called the supplier, and the money was going out on the 20th. They stopped it in time.

## Two papers that nobody had read

How do you get a white card that opens? Perhaps it was already written somewhere. Two programs of Lantern write papers alone. The first one looks at every machine for holes that are already known: a **vulnerability scan**. This is the one of 1 September:

| | Machine | Finding | Severity | Plan |
|---|---|---|---|---|
| **A** | `printer-2` | its certificate is out of date | low | none |
| **B** | `door-1`, which makes the cards | the password of the factory still works | critical | October |
| **C** | `pc-14` | one update is missing | medium | this week |

The second one is an **automated report**, which arrives every Monday:

| | Monday | People who work here | Cards that open |
|---|---|---|---|
| **1** | 16 August | 39 | 39 |
| **2** | 23 August | 39 | 39 |
| **3** | 30 August | 40 | 40 |
| **4** | 6 September | 40 | 41 |

An old scan says which door was open **that day**. It does not say that somebody used it. A report does not ring, but two of them together give a **date**: it happened after this one, and before that one.

[[before]]

## How a case ends

Every alert ends with one of these three words, and a sentence that says why:

| You close it as | It means | And then |
|---|---|---|
| **true positive** | it happened, and it should not have | a case, even if it is a small one |
| **benign true positive** | it happened, and somebody had permission | nothing. If it comes back every week, an exception |
| **false positive** | what the alert says did **not** happen | the rule is wrong: repair it |

The middle one is the one that people forget. Leo changes a password, the rule says that a password was changed: the rule is right, and nobody is attacking you. It is a different repair.

To know if somebody had permission, there is one more table:

```run
cat changes.csv
cat to-close.txt
```

[[close]]

## The twenty-first

After thirty alerts, you stop reading them. It is called **alert fatigue**, and it is not laziness: it is how a head works. The same rule, the same account, the same machines. Your finger goes to *Close* alone.

So this is a good job for an assistant, isn't it? It does not get tired. This one has read the forty in two seconds:

```run
cat assistant.txt
```

You know from **Let the Machine Answer** that it can believe what the attacker writes. Here nobody has lied to it. It has done what a tired person does: it has seen that they look the same.

| It may… | It may not… |
|---|---|
| group, count, put in order, and say which alerts it is talking about | close anything alone |
| write the first version of a note | say that something is *benign* without the line that proves it |
| propose what to look at next | receive data of customers, if nobody has agreed to it with its company |

To check it, do not read what it says. Read what it has **not** looked at. In a group of twenty-one, take away the ones that are explained, and see if something is left. The option `-v` of `grep` is exactly this.

[[hidden]]

It is also good at comparing two things that a person cannot hold in the head: *these are the settings of the router in March, and these are the ones of today: what is different?* Or two notes, two versions of a program, two lists of processes. Ask it for the **lines**, with their number, and look for them in the two files yourself. The same when it joins alerts into one story (**correlation**): it may say that two things happened together. That one **caused** the other is something that you prove.

## Who makes so much noise?

`tar` is the program of Linux that packs a whole folder into one file: `tar -czf FILE FOLDER`. The copies use it every two hours. Thieves use it once, just before they leave with your things.

That one was hidden behind twenty that are nothing. If you leave it like this, tomorrow there will be many more. The rule has an exception for the program of the copies. Why does it warn?

```run
cd ~/queue/rule
cat packed.yml
sigma-try packed.yml
```

It is the tool of **Rules That Catch**: `attack` is today until nine, and `normal` is the whole Monday, when nothing happened. Forty-eight warnings on a good day.

Compare the exception with what the alerts say, and with `changes.csv`. An exception is a photo of one day. Nobody remembers it when something moves.

[[rule]]

Now ask it to show the record, because it says something that the alert did not:

```run
sigma-try -v packed.yml
```

(If there is a lot on the screen, the exception is not right yet.)

## Pass it on

You are the first level. Your work is not to finish this case. It is to give it, in good shape and soon, to somebody who can. That is to **escalate**, and it has five pieces:

```
  what happens  ·  how I know it  ·  what I have done  ·  what I need from you  ·  BEFORE WHEN
```

The last one is the one that is missing in most of them. *Could you have a look?* is for Thursday. *I need a yes before 09:30 to close the VPN session. If I do not hear from you, I call Ada* is for now. Every team writes its own times. If yours has none, ask.

The other moment in which things get lost is the **handover**, when the shift changes. Whoever comes in has not seen your morning. They need four things:

1. **What is open**, the most serious first, and in which state.
2. **What I am waiting for**, from whom, and until when.
3. **What I have closed** and could come back.
4. **What changed today** in the rules.

And say it aloud too, with the note in front of you. In hospitals they learned this before we did.

[[handover]]

## What you can do now

You can take a queue of forty and find the five or six lines that are one story. You ask about a stranger without the stranger finding out, you call the witnesses that are not computers, you write facts apart from opinions, you close with the right word, and you repair the rule that makes the noise.

Write your five lines in the notebook. In this case there is one thing that you have not seen: what happened inside the computers. On Windows, somebody can take notes of every single program: **Every Program Leaves a Trail**.
