## Who would want to attack us?

In **The Worst Morning** somebody came in, and you put them out. The next question of the boss is always the same: *who was it, and who will be next?* The first half can take years, and often nobody ever knows. The second half can be worked on, and it changes what you do on Monday.

| Who | The official name | What they have |
|---|---|---|
| gangs that work like a company | **organized crime** | time, bought tools, and thousands of doors to try |
| a country, or a group that works for it | **state-sponsored** | years, a lot of money, and people who only do this |
| people with a cause, who want to be **heard** | **hacktivist** | a website to bring down, and little money |
| people with a cause, who want you to be **afraid** | **terrorist** | few tools of their own, and targets that hurt: hospitals, water, light |
| the other shop of lamps | **competitor** | it knows exactly what is worth taking: your designs, your prices, your customers |
| somebody who tries the tools of others | **unskilled attacker** | a free afternoon |
| somebody who works with you, angry **or only careless** | **insider** | the key |

To compare them, ask three things: how much money they have (**resources**), how much they know (**capability**), and if they are **internal** or **external**. Internal means that *you* gave them the key: an employee, or the company that cleans. A thief with the stolen password of Tom is external, although the records say *Tom*.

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

## What do they want?

The same open door is used in different ways. What they do **after** coming in tells you the motive, and the motive tells you what to protect.

| The motive | How it looks |
|---|---|
| **financial** | they sell what they take, or they move a payment |
| **extortion** | money too, but with a threat: *pay, or the files stay locked, the data is published, the website falls down* |
| **espionage** | they read in silence. They want to **know**, and that you never notice |
| **intellectual property** | they take what you invented: a design, a recipe, the code. Somebody will sell your lamp without paying for your years of work |
| **influence** | they want to change what **people think**: false news, false accounts, stolen emails published before an election |
| **political** | it is about power: a ministry loses its website on the day of a vote |
| **ideological** | it is about a belief: a shop is attacked because it sells fur |
| **fear and chaos** | nobody asks for anything. The damage is the message. Terrorists, and some states in a war |
| **notoriety** | they want to be famous: they sign it, and they show it to their friends |
| **revenge** | it hurts one person or one company, and there is a story before it |
| **general curiosity** | they look where they should not, and take nothing. It is still a crime in many countries |
| **ethical** | they want it repaired: a researcher who warns you, or a worker who takes out the proof of a crime (a *whistle-blower*) |

Careful with the last one. With your permission, it is a job. Without it, a good heart is not a permission: you know that from **Rules of Engagement**.

One attack can have two motives. In 2013 the company Mandiant told the case of a group, **APT1**, that had entered 141 companies. It took designs, prices and emails: espionage *and* intellectual property. It stayed almost a year on average, and nothing was broken.

A group like that is an **advanced persistent threat** (APT). *Advanced*: if the bought tools are not enough, they make their own. *Persistent*: they want **you**, they stay for months, and they come back. *Threat*: they are people with a plan, and not a program. There is usually a state behind.

Six things that could happen at Lantern:

1. The front page of the shop says *ZED WAS HERE*. Zed has put the photo in three forums.
2. For eight months, somebody has read the emails about the lamps of a ministry. They changed nothing and asked for nothing.
3. *We have your list of customers. 5,000 euros, or tomorrow everybody has it.*
4. One week before the elections, two hundred false accounts say that the mayor was paid to buy your lamps.
5. The drawings of the lamp for the spring were copied in January. In March, another shop sells it.
6. *Your form shows the orders of other people. I have told only you. Please repair it.*

[[motive]]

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

All of this together is called **social engineering**, and to pretend that you are somebody else is **impersonation**. It is inside almost all of them. The names help you to talk. To recognise it, look at what is under the story: **hurry**, **fear**, **a boss**, **a favour** or **curiosity**. And then, one thing that you would not do on a quiet day.

This happened at Lantern in one week. Read the eight:

```run
head -20 messages/*.txt
```

Before each one you see the name of its file. To read one alone: `cat messages/3.txt`.

[[honest]]

[[money]]

[[tricks]]

The defence for all of them is only one, and it is cheap: **check it by another way**. Not with the number that is in the message, but with the one that you already had.

## A voice, a logo and a ladder

Those eight are old tricks. These ones are harder, because what you see or hear seems to be a proof:

| What arrives | Why you believe it | What you do |
|---|---|---|
| **The voice or the face of the boss**, made with AI: a **deepfake** | you know that voice | end the call, and phone the number that you had |
| **A message with a logo and buttons**. It is **RCS** (*Rich Communication Services*), which takes the place of the SMS | the name of a bank and its logo. Companies that have been checked get a mark, but anybody can put a logo in their photo, or draw a mark | do not press the button: open the app of the bank yourself |
| **A chat**, in WhatsApp or in Teams (**instant messaging**): *hello, this is my new number* | it comes from a friend. Sometimes it is even the real account, stolen | phone the old number. Never send a code of six numbers to anybody |
| **A technician with a ladder**, a false **contractor** | a uniform, and hurry | phone the company with the number of the contract. The person waits outside |

How do you recognise a deepfake? The lips are late, the edge of the face moves, the voice does not breathe. But each year there are fewer of these signs. The one that stays is the **request**: secret, urgent, and *do not call me*.

In 2024 a worker of the company Arup, in Hong Kong, had a video call with his director and several colleagues. He sent about 25 million dollars. All the others in the call were false.

And the real people who come to the office? They need rules too, so that a false one stands out:

| | **Visitor** | **Contractor** |
|---|---|---|
| Why they are here | to see somebody | to work, for another company |
| At the door | they sign the book, with the hour, and somebody comes for them | somebody is waiting for them, and there is a contract |
| The badge | of another colour, and it goes back the same day | with their name, **and it stops working on the last day of the contract** |
| Inside | always with somebody (an **escort**) | with somebody in the rooms that matter |

This is the morning of Tom at the door:

1. The painters finished on Friday. Today one of their badges has opened the store.
2. A video call: the director, with her face and her voice, wants a secret payment before 12:00. She says that nobody can call her.
3. A man with a ladder comes *to look at the server*. Nobody is waiting for him.
4. A customer has an appointment with Nina, and would like to see the workshop.
5. A message with the logo of the bank and a big button: *Unlock my account*.

And these are the answers:

- **A.** It can be a false contractor: he waits outside, and you phone his company.
- **B.** It can be a false RCS: you open the app of the bank yourself.
- **C.** It is a visitor: the book, a badge for today, and an escort.
- **D.** It is a contractor who is not one any more: close the badge, and look at what it has opened.
- **E.** It can be a deepfake: end the call, and phone the number that you had.

[[voice]]

## Families of programs

A program made to do harm is called **malware**. In **Safe Dissection** you took one apart. The names say what each one *does*:

| Name | What it does | What you notice |
|---|---|---|
| **virus** | sticks to a file, and travels when **people** pass it on and open it | programs that have grown |
| **worm** | travels **alone**, from one computer to the next | many computers in one day |
| **trojan** | does something useful, and something else that it does not tell you | almost nothing. *It worked so well* |
| **ransomware** | locks your files and sells you the key. Today it usually takes a copy first, and asks for money for that too | a note |
| **wiper** | destroys. Sometimes it dresses up as a ransomware | a note, and a key that never works |
| **spyware** | watches you: the screen, the places, the contacts | data that goes out |
| **keylogger** | a spyware for one thing: it writes down **each key** that you press | a file that grows when you type |
| **adware** | shows you advertisements, and lives on them | windows with offers, and another start page |
| **rootkit** | hides, itself and others, by changing what the system tells you | two answers that do not agree |
| **bot** | waits for orders, together with thousands more. All together they are a **botnet** | a slow computer, visits to strange places |
| **logic bomb** | waits for a date, or for something to happen. Often the author worked there | nothing, until that day |

And the ten programs that came with the new laptop, and that nobody asked for? That is **bloatware**. It is not made to do harm. But each one is one more thing to update, so take it off.

One program can be several: a trojan that comes in, and that brings a ransomware the week after. So do not argue about the name. Ask what it does, because that decides what you do. If it travels alone, first you pull out the cable.

The help desk has eleven cases:

```run
cat desk.txt
```

[[families]]

[[quiet]]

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

## Where do you find out?

Glow told its case, and that is luck. Where does the rest come from? Each source is good for one thing:

| Source | Good for | Be careful |
|---|---|---|
| **your own records** | what happens in *your* house | they do not know what comes tomorrow |
| **OSINT** (*open-source intelligence*): news, public reports, the list of flaws in use | beginning today, for free | there is a lot, and not all of it is true |
| **an ISAC** (*information sharing and analysis center*): the companies of one sector | cases of people like you | what is said there has rules |
| **a paid service** | somebody has already checked it, and answers the telephone | it costs, and perhaps it only talks about banks |
| **the dark web**, the hidden markets | knowing if your passwords are for sale | full of lies, and of criminals. A specialist looks, not you |

When a source is a list that renews itself, and that a program reads, it is a **threat feed**. There are free ones, paid ones, and the ones of an ISAC. Before you connect one, ask: how **old** is what it brings? How many **false alarms** does it give? Does it talk about **companies like mine**?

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

And this work never ends: it goes round. It is the **intelligence life cycle**, and you have walked almost all of it today:

| | Step | Today |
|---|---|---|
| 1 | **Direction** | somebody asks something: *who will be next?* |
| 2 | **Collection** | you bring the pieces: `sector.csv`, `indicators.csv`, `dns.log` |
| 3 | **Processing** | you make them easy to read: only the values, in one file |
| 4 | **Analysis** | you say what it **means**: *they have a habit, and there is a second computer* |
| 5 | **Dissemination** | it goes to who needs it, with its label |
| 6 | **Feedback** | *was it useful?* And the answer is the next question, in step 1 |

People mix up 3 and 4. A list in order is still not an answer.

You have the tactical one done. The boss wants the strategic one, and will read one paragraph.

[[profile]]

**For another day.** At `attack.mitre.org/groups` there are more than a hundred real groups, each with its tricks and the reports that prove them. Choose one that has attacked companies like the one where you would like to work, and write its four corners in your notebook.

## What you can do now

You know who attacks and why, you put a name to a trick and to a program, you know what to do with a false voice, you tell an attack in order, and you know how to use a list of indicators without believing all of it. And you have found what the list did not have.

Write your five lines in the notebook. Today you looked at people: who they are, what they want, and how they lie. But a record does not say *hello, I am a ransomware*. It has times, names and numbers. To read in them what has happened is the next room: **What Was That?**
