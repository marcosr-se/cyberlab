## Who would want to attack us?

In **The Worst Morning** somebody came in, and you put them out. The next question of the boss is always the same: *who was it, and who will be next?* The first half can take years. The second half changes what you do on Monday.

| Who | The official name | What they have |
|---|---|---|
| gangs that work like a company | **organized crime** | bought tools, and thousands of doors to try |
| a country, or a group that works for it | **state-sponsored** | years, money, and people who only do this |
| people with a cause, who want to be **heard** | **hacktivist** | little money, and a website to bring down |
| people with a cause, who want you to be **afraid** | **terrorist** | targets that hurt: hospitals, water, light |
| the other shop of lamps | **competitor** | it knows what to take: your designs, your customers |
| somebody who tries the tools of others | **unskilled attacker** | a free afternoon |
| somebody who works with you, angry **or only careless** | **insider** | the key |

To compare them, ask how much money they have (**resources**), how much they know (**capability**), and if they are **internal** or **external**. Internal means that *you* gave them the key: an employee, or the company that cleans. A thief with the stolen password of Tom is external, although the records say *Tom*.

There is also a danger without an enemy: the program that somebody installed because it was handy, and that nobody in the company knows about. It is called **shadow IT**, and nobody updates it.

To know who attacks people like you, and how, is called **threat intelligence**. Most of it is reading what happened to others, and counting. Press **Start machine**, and look at the cases of your sector:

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

What they do **after** coming in tells you the motive, and the motive tells you what to protect:

| The motive | How it looks |
|---|---|
| **financial** | they sell what they take, or move a payment |
| **extortion** | money, with a threat: *pay, or the data is published, or the website falls down* |
| **espionage** | they read in silence. They want to **know**, and that you never notice |
| **intellectual property** | they take what you invented, to make it without paying for your years of work |
| **influence** | they want to change what **people think**: false news, false accounts |
| **political** | it is about power: a ministry loses its website on the day of a vote |
| **ideological** | it is about a belief: a shop is attacked because it sells fur |
| **fear and chaos** | nobody asks for anything. The damage is the message |
| **notoriety** | they want to be famous, so they sign it |
| **revenge** | there is a story before it: somebody was dismissed |
| **general curiosity** | they look where they should not, and break nothing. It can still be a crime |
| **ethical** | they want it repaired: a researcher who warns you, or a worker who shows the proof of a crime (a *whistle-blower*) |

Careful with the last one: a good heart is not a permission. You know that from **Rules of Engagement**.

One attack can have two. In 2013 the company Mandiant told the case of **APT1**, a group that had entered 141 companies. It took designs, prices and emails (espionage *and* intellectual property), and stayed almost a year on average.

That is an **advanced persistent threat** (APT). *Advanced*: when the bought tools are not enough, they make their own. *Persistent*: they want **you**, stay for months, and come back. *Threat*: they are people with a plan, not a program. Behind it there is usually a state.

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

All of this together is called **social engineering**, and to pretend that you are somebody else is **impersonation**. To recognise it, look under the story: there is **hurry**, **fear**, **a boss**, **a favour** or **curiosity**, and one thing that you would not do on a quiet day.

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

These tricks are harder, because what you see or hear seems to be a proof:

| What arrives | Why you believe it | What you do |
|---|---|---|
| the voice or the face of the boss, made with AI: a **deepfake** | you know that voice | end the call, and phone the number that you had |
| a message with buttons and the logo of your bank, by **RCS** (*Rich Communication Services*), which is taking the place of the SMS | companies that have been checked get a mark. But anybody can put a logo in their photo | do not press the button: open the app of the bank |
| a chat (**instant messaging**, such as WhatsApp): *hello, this is my new number* | it is a friend. Sometimes it is even their real account, stolen | phone the old number, and never send anybody a code |
| a technician with a ladder: a false **contractor** | a uniform, and hurry | phone the company with the number of the contract |

The lips of a deepfake may be late, or the edge of the face moves. Each year there are fewer of these signs. The one that stays is the **request**: secret, urgent, and *do not call me*.

In 2024, somebody who worked for the company Arup in Hong Kong sent about 25 million dollars after a video call with the financial director and other colleagues. All of them were false.

The real people need rules too, so that a false one stands out:

- A **visitor** comes to see somebody: they sign the book, get a badge for one day, and always walk with somebody (an **escort**).
- A **contractor** comes to work, and has another boss: somebody is waiting for them, and their badge **stops on the last day of the contract**.

This is the morning of Tom at the door:

1. The painters finished on Friday. Today one of their badges has opened the store.
2. A video call: the director, with her face and her voice, wants a secret payment before 12:00. She says that nobody can call her.
3. A man with a ladder comes *to look at the server*. Nobody is waiting for him.
4. A customer has an appointment with Nina, and would like to see the workshop.
5. A message with the logo of the bank and a big button: *Unlock my account*.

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

And the ten programs that came with the new laptop, and that nobody asked for? That is **bloatware**. It is not made to do harm, but take it off: it is one more thing to update.

One program can be several: a trojan that brings a ransomware the week after. So ask what it does, because that decides what you do. If it travels alone, first you pull out the cable.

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

It has limits: with a stolen password there is no tool to prepare. For the details there is ATT&CK, which you know from **Looking for Trouble**. One gives the order of the story, and the other one the names of each trick.

The company Glow sells lamps too. It has told its case, but whoever wrote it mixed up the sentences:

```run
cat glow.txt
```

[[chain]]

[[break]]

## Where do you find out?

Glow told its case, and that is luck. Each source is good for one thing:

| Source | Good for | Be careful |
|---|---|---|
| **your own records** | what happens in *your* house | they do not know what comes tomorrow |
| **OSINT** (*open-source intelligence*): news, public reports | beginning today, for free | not all of it is true |
| **an ISAC** (*information sharing and analysis center*): the companies of one sector | cases of people like you | what is said there has rules |
| **a paid service** | somebody has already checked it | perhaps it only talks about banks |
| **the dark web**, the hidden markets | knowing if your passwords are for sale | lies and criminals. A specialist looks, not you |

A list that renews itself, and that a program reads, is a **threat feed**. Any of these sources can have one. Before you connect it, ask: how **old** is what it brings, how many **false alarms** does it give, and does it talk about **companies like mine**?

When something arrives, ask it three things. They are the three marks of good intelligence:

| | The question | A bad one |
|---|---|---|
| **timeliness** | is it in time? | an address that was changed in March |
| **relevance** | is it about us? | a flaw in a program that we do not have |
| **accuracy** | is it true, and exact? | *somebody says that a bank was attacked* |

A source that anybody can read is **open**. One that you pay for, or that needs an invitation, is **closed**. Closed does not mean better: ask it the same three things.

With five sources, nobody can read all of it. A **TIP** (*threat intelligence platform*) puts them together, takes out what is repeated, and gives the list to the SIEM and to the firewall. A free place to begin is **OTX** (*Open Threat Exchange*), where people publish their cases as *pulses*, with the indicators inside.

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

These three heights of the pyramid have names, and you will read them in reports:

- an **atomic** indicator cannot be cut into smaller pieces: an address, a domain, an email.
- a **computed** one comes out of a sum: a hash.
- a **behavioral** one describes what they do: *a document opens a program, and the program calls a new domain*. It is the one that lasts.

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

Say where you start and where you arrive. From a server to another computer that called it: from infrastructure to victim. From a program to the new servers written inside it: from capability to infrastructure.

Three rules keep the drawing honest:

- A corner that you do not know stays **empty**. You can work with the other three. A guess is worse than a gap.
- A corner belongs to **this** attack. If a thief uses the website of an innocent shop against you, that website is *infrastructure* here. The shop is the *victim* of another diamond.
- One equal corner proves little. Thousands of customers can share the address of one hosting company.

And one diamond is one **event**. A whole attack has several: the email, the program that stays, the call to the server. Put each one in its step of the Cyber Kill Chain, and you have both things: the chain says **how far** they got, and each diamond says **who, with what, from where and against whom**.

[[corner]]

### Who was it?

To say *it was Grey Heron* is called **attribution**, and it is the most difficult sentence of the profession. Anybody can rent the same server, copy the program, or write in another language on purpose, so that you look at the wrong country (a **false flag**). So analysts write *probably*, and with what they know: *medium confidence: two servers are the same, and the program is not*.

You will also read **APT** (*advanced persistent threat*): a group with money and time, often behind it a government, that comes in and stays for months without a noise. It is a kind of adversary, and not a kind of virus. For your work, the question is almost never *who*. It is *what will they do next?*, and the habits answer that.

### Which program keeps it?

You have the case. Now it needs a house:

| | What it is | You use it when |
|---|---|---|
| **OTX** | a public website. Each case is a *pulse*, and you can follow the people who write good ones | you begin, and you want to **receive** |
| **MISP** | a program in your own server. A case is an **event**, each piece of data is an **attribute**, and each event says how far it may go | you want to **share** lists with other companies, from machine to machine |
| **OpenCTI** | also yours. It keeps **who is joined with what**: this group uses this program, against this sector | you want to **understand**: *what else does Grey Heron use?* |

They work together: MISP brings the indicators, and OpenCTI draws the story.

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

This work goes round, in the **intelligence life cycle**. You have walked almost all of it today:

| | Step | Today |
|---|---|---|
| 1 | **Direction** | somebody asks something: *who will be next?* |
| 2 | **Collection** | you bring the pieces: `sector.csv`, `indicators.csv`, `dns.log` |
| 3 | **Processing** | you make them easy to use: only the values, in one file |
| 4 | **Analysis** | you say what it **means**: *they have a habit, and there is a second computer* |
| 5 | **Dissemination** | it goes to who needs it, with its label |
| 6 | **Feedback** | *was it useful?* The answer is the next question, in step 1 |

You have the tactical one done. The boss wants the strategic one, and will read one paragraph.

[[profile]]

**For another day.** At `attack.mitre.org/groups` there are more than a hundred real groups. Choose one that attacks companies like the one where you would like to work, and write its four corners in your notebook.

## What you can do now

You know who attacks and why, you put a name to a trick and to a program, you know what to do with a false voice, you tell an attack in order, and you use a list of indicators without believing all of it.

Write your five lines in the notebook. But a record does not say *hello, I am a ransomware*. It has times, names and numbers. How to read in them what has happened is the next room: **What Was That?**
