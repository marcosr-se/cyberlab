## Who would want to attack us?

In **The Worst Morning** somebody came in, and you put them out. The next question of the boss is always the same: *who was it, and who will be next?* The first half can take years, and often nobody ever knows. The second half can be worked on, and it changes what you do on Monday.

| Who | What they want | What they have |
|---|---|---|
| **Criminals** | money | time, bought tools, and thousands of doors to try. For them it is a job |
| **Insiders** | revenge, money, or nothing: a mistake | the key. They are already inside |
| **States** | secrets, or to break something on the day that suits them | years, and people who only do this |
| **Activists** | to be heard | a cause, and a website to bring down |
| **Beginners** | to see if it works | the tools of other people |

There is also a danger without an enemy: the program that somebody installed because it was handy, and that nobody in the company knows about. It is called **shadow IT**, and nobody updates it.

To know who attacks people like you, and how, is called **threat intelligence**. It is not spying. Most of it is reading what happened to others, and counting. The companies of a sector tell each other their cases, without names. Press **Start machine**, and look at the ones of yours:

```run
cd ~/threats
head -4 sector.csv
```

Now count the doors. The fourth column says how they came in:

```run
cut -d, -f4 sector.csv | sort | uniq -c | sort -nr
```

Is that your answer? Be careful: there are companies in it with three thousand people, and Lantern has forty. In this list, that is a `small` one.

[[door]]

## Tricks for people

You have already read false emails, in **Hook, Line and Sinker**. The same trick works by any other way, and each one has its name:

| By… | Name |
|---|---|
| text message | **smishing** |
| telephone | **vishing** |
| a square to point the phone at | **quishing** |
| an email in the name of the boss or of a supplier, about a payment | **business email compromise** (BEC) |
| asking for the second step until the person is tired and says yes | **MFA fatigue** |
| walking in behind somebody who has a card | **tailgating** |
| something left where you will find it | **baiting** |

All of this together is called **social engineering**. The names help you to talk. To recognise it, look at what is under the story: **hurry**, **fear**, **a boss**, **a favour** or **curiosity**. And then, one thing that you would not do on a quiet day.

This happened at Lantern in one week. Read the eight:

```run
head -20 messages/*.txt
```

Before each one you see the name of its file. To read one alone: `cat messages/3.txt`.

[[honest]]

[[money]]

The defence for all of them is only one, and it is cheap: **check it by another way**. Not with the number that is in the message, but with the one that you already had.

## Families of programs

A program made to do harm is called **malware**. In **Safe Dissection** you took one apart. The names say what each one *does*:

| Name | What it does |
|---|---|
| **virus** | sticks to a file, and travels when people pass it on |
| **worm** | travels alone, from one computer to the next |
| **trojan** | does something useful, and something else that it does not tell you |
| **ransomware** | locks your files and sells you the key. Today it usually takes a copy first, and asks for money for that too |
| **wiper** | destroys. Sometimes it dresses up as a ransomware |
| **spyware** | watches: the keys (a **keylogger**), the screen, the passwords |
| **rootkit** | hides, itself and others, by changing what the system tells you |
| **bot** | waits for orders, together with thousands more. All together they are a **botnet** |
| **logic bomb** | waits for a date, or for something to happen |

One program can be several: a trojan that comes in, and that brings a ransomware the week after. So do not argue about the name. Ask what it does, because that decides what you do. If it travels alone, first you pull out the cable.

The help desk has eight cases:

```run
cat desk.txt
```

[[families]]

## An attack has an order

An attack looks like a moment, and it is a road. In 2011 the company Lockheed Martin drew it with seven steps, and called it the **Cyber Kill Chain**:

| | Step | They… |
|---|---|---|
| 1 | Reconnaissance | find out about you |
| 2 | Weaponization | prepare the tool, at home |
| 3 | Delivery | send it to you |
| 4 | Exploitation | make it run |
| 5 | Installation | make it stay |
| 6 | Command and Control | talk to it from outside |
| 7 | Actions on Objectives | do what they came for |

Why is it useful? Because they need the seven, and you only need to break **one**. And because it tells you how late you are.

It is an old drawing and it has limits: with a stolen password there is no tool to prepare. For the details, today people use ATT&CK, which you know from **Looking for Trouble**. One gives the order of the story, and the other one the names of each trick.

The company Glow sells lamps too. It has told its case, but whoever wrote it mixed up the sentences:

```run
cat glow.txt
```

[[chain]]

[[break]]

## What they leave behind

The group that attacked Glow has a name in the reports, **Grey Heron**. The names of the groups are invented by whoever studies them, and the same one can have four.

What Grey Heron left at Glow can be looked for in your house. You know the word from **Safe Dissection**: **indicators of compromise**. The sector has sent you a list:

```run
column -s, -t indicators.csv | cut -c1-110 | head -8
```

(A hash is very long. `cut -c1-110` keeps only the first 110 characters of each line, so that it fits on the screen.)

And `dns.log` has all the names that your computers have asked for in four days:

```run
head -3 dns.log
```

There are 29 indicators. Do you search for them one by one? `grep` can read its words from a file:

| Option | What it does |
|---|---|
| `-f LIST` | looks for every line of the file `LIST` |
| `-F` | the words are only words: a `.` is a full stop, and not *any character* |
| `-w` | whole words only, so that `1.2.3.4` does not find `1.2.3.45` |

First, a file with the values alone. Then, all of them at the same time:

```run
cut -d, -f2 indicators.csv | tail -n +2 > ~/values.txt
grep -F -w -f ~/values.txt dns.log | wc -l
```

So many lines? Before you wake anybody up, count them by name. The name is the third piece, and the computer is the second one, with a space between them.

[[victim]]

Every indicator has a date of birth and somebody who trusts it more or less. An old one, with low trust, on something that half the world uses, gives you an alarm in every computer. A list that nobody cleans is worse than no list.

## What it costs them

Suppose that tomorrow you block the 29. What does Grey Heron have to do to come back? David Bianco drew the answer in 2013, and it is called the **Pyramid of Pain**:

```
                 ▲
                ╱ ╲        how they work .......... they have to learn again
               ╱───╲
              ╱     ╲      their tools ............ weeks
             ╱───────╲
            ╱         ╲    traces they leave ...... annoying
           ╱───────────╲
          ╱             ╲  names of servers ....... a few euros
         ╱───────────────╲
        ╱                 ╲ addresses ............. minutes
       ╱───────────────────╲
      ╱                     ╲ hashes .............. nothing: one byte changes them all
```

Lists live at the bottom. That is why they grow old so soon. If you want something that lasts, look for a **habit**. Look at the names of the servers in the list, one under the other:

```run
grep 'gives its orders' indicators.csv
```

What will the next one be called? You learned to describe a shape with `grep -E` in **What Happened Last Night**: `[0-9]+` is one digit or more.

[[fresh]]

Now you have two cases. Analysts put each case in a drawing with four corners, the **Diamond Model**:

```
                 adversary
                 Grey Heron
                ╱          ╲
   infrastructure ───────── capability
   the names of             the document with
   its servers              a program inside
                ╲          ╱
                   victim
                the first computer
```

When you know one corner, you walk along a line to the next one: *who else has asked for this name? Where else is this program?* To go from one corner to another is called **pivoting** on it.

[[corner]]

## Who may know it

Glow has told you something that hurts. If tomorrow it is in the newspaper, nobody will tell you anything again. So each document has a label that says how far it can go, the **Traffic Light Protocol** (TLP):

| Label | You may tell it to |
|---|---|
| `TLP:RED` | nobody. Only the people who were in the room |
| `TLP:AMBER+STRICT` | whoever needs it, in your company only |
| `TLP:AMBER` | whoever needs it, in your company and in your customers |
| `TLP:GREEN` | the community: the other companies of the sector |
| `TLP:CLEAR` | everybody |

For machines there is also a common language, **STIX**, so that one program can send a list and another one can read it. **MISP** and **OpenCTI** are free programs that many companies use to keep and share all this. What is inside them is what you have just done by hand: values, dates, trust and a label.

[[label]]

## One page for the boss

There are three kinds of intelligence, because there are three kinds of reader:

| Kind | Who reads it | It answers |
|---|---|---|
| **strategic** | the boss | *who is interested in us, and where do we put the money?* |
| **operational** | the team | *how does this group work, and what are they doing this month?* |
| **tactical** | the machines, and whoever looks after them | *what do I search for today?* |

You have the third one done. The boss wants the first one, and will read one paragraph.

[[profile]]

**For another day.** At `attack.mitre.org/groups` there are more than a hundred real groups, each with its tricks and the reports that prove them. Choose one that has attacked companies like the one where you would like to work, and write its four corners in your notebook.

## What you can do now

You know who attacks and why, you put a name to a trick and to a program, you tell an attack in order, and you know how to use a list of indicators without believing all of it. And you have found what the list did not have.

Write your five lines in the notebook. All your searches of today were with `grep` in a file. In a company they are made in a big program, with its own language, and there are two that you will see in almost every job offer: **Same Question, Other Words**.
