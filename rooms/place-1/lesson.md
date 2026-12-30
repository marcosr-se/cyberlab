## "Everything to the cloud"

Vera, the director, comes back from lunch with somebody who sells clouds. She has a sentence ready: *let us put everything there.* Next week she will have lunch with somebody who sells servers.

Both of them are right about something, and neither of them has asked the question: **what do we have, and what does each thing need?** This is the house:

| | The thing | What you have to know about it |
|---|---|---|
| 1 | **the shop** | 200 visitors in a normal hour, and 9,000 in the hour when the winter offer opens |
| 2 | **the salaries** | forty people, once a month. Nobody outside must see them |
| 3 | **the photos** | a few lines of code that make a photo smaller. Three seconds, five times a day |
| 4 | **the glass cutter** | a blade, in the workshop. If it stops late, somebody gets hurt |
| 5 | **the thermometers** | thirty boxes of 12 euros in the warehouse, with a battery |

This room has no machine. You need paper, and an hour and a half. At the end you will say where each thing lives, and **why**, in words that Vera can check.

## Where a program can live

You know two of these from **Someone Else's Computer** and **The Map of a Company**. Here is the whole street. Read the last column first, because it is the one that hurts:

| It lives… | What it is | Good for | The price |
|---|---|---|---|
| **on-premises** | your machine, in your building | what must not depend on the internet, or on anybody | you look after all of it, also at three in the morning |
| **in the cloud** | a machine that you rent | what grows and shrinks | you pay every month, and an open permission is seen by the whole world |
| **hybrid** | a part at home and a part rented, joined | keeping one thing near, and renting the rest | two houses to look after, and the **join**: whoever gets into one looks for the corridor to the other |
| **in containers** | the program packed with everything that it needs | running the same thing in any place | they share the kernel, the centre of the system, of one machine. The package grows old, and somebody has to make it again |
| **serverless** | you give only a function. It wakes up, works for a moment and disappears | small jobs, now and then | the machine is not yours to patch, but **your code, its libraries and its permissions are**. And it is tied to that provider |

*Serverless* is a bad name: there are servers. You just never see them.

Two words are under this whole table:

- **virtualization**: one real machine does the work of many. A program, the **hypervisor**, shares out the processor and the memory. **Type 1** goes directly on the machine, as in a data center. **Type 2** is one more program in your computer, such as VirtualBox. Each virtual machine has a system of its own, and that is the difference with a container. The two dangers: somebody gets out of one machine into the hypervisor (**VM escape**), or there are so many that nobody knows whose they are (**sprawl**).
- **cloud native**: a program that was *born* for the cloud, and not moved there. It is cut into small pieces (**microservices**) that live in containers. Nobody repairs a piece: it is thrown away, and a new one is started. So a record that lives only inside the piece dies with it: send the records out.

And some computers do not look like computers:

| | What it is | The price |
|---|---|---|
| **IoT** (*Internet of Things*) | a cheap thing that talks by the network: a camera, a thermometer | a known password, few updates or none, and nobody remembers that it is there |
| **embedded system** | a computer inside a machine, for one job only: a lift, a printer | it lives as long as the machine does. Changing its program can mean a screwdriver |
| **RTOS** (*real-time operating system*) | the system of a computer that must answer **in time, always**: a brake, a blade | nothing may slow it down, so there is no room for an antivirus |
| **ICS** and **SCADA** | the computers that move a factory (*Industrial Control System*), and the system from which a person watches and commands them all | if it stops, people can get hurt. It is updated when the factory stops |

They mix. The glass cutter has an embedded system inside, and it runs an RTOS. *Real time* does not mean fast. It means **never late**.

[[place]]

## Who pays, and whose is it?

First, the half of the decision that is about business. These are the **business considerations**, and the first one is the **cost**. People compare the price of a server with the bill of one month. That compares a house with a night in a hotel. There are four costs, and you ask for them in both cases:

| | Buying | Renting |
|---|---|---|
| **to start** | the machine and its installation: 7,200 € | moving there: 480 € |
| **each month** | electricity, cold and repairs: 100 € | the bill: 430 € |
| **people**, each month | the hours of Ada: 100 € | the hours of Ada: 50 € |
| **to leave** | selling it, or paying somebody to destroy the disks | taking everything out, and changing what only works there |

The last line is the one that nobody asks about. When leaving is so hard that you do not leave, it is called **vendor lock-in**. (In the European Union, from 12 January 2027 a cloud may not charge you for the change to another one. The *work* of changing is still yours.)

[[cost]]

Then, the **ownership**. *It is ours* means three things, and they do not always go together:

| Who owns… | At home | Rented |
|---|---|---|
| **the machine** | you. You can also touch it, open it and unplug it | the provider |
| **the data** | you | you. But they are in the hands of somebody else, so read where, and who else may look |
| **the way out** | you | **what the contract says**: in which format do they give you your data, and how many days do you have? |

And the **risk**. Moving does not take the risk away. It changes it for another one. At home you are afraid of the fire, the thief and the holidays of Ada. In the cloud you are afraid of a wrong permission, a stolen account, and a bad day of theirs that is also yours.

> You can move the **work**, and a part of the **money** (a contract or an insurance pays something). You cannot move the **duty**. If the addresses of your customers get lost, the letter to the customers has your name on it.

[[duty]]

## When everybody comes at once

Now the other half, the **technical considerations**. The shop has one hour a year that is worth a month. Can it grow? That is its **scalability**, and there are two ways:

```
   scale UP (vertical)                 scale OUT (horizontal)

      ┌────────┐                         ┌───┐┌───┐┌───┐┌───┐
      │        │   a bigger machine      │   ││   ││   ││   │   more machines, all the same
      │        │                         └─┬─┘└─┬─┘└─┬─┘└─┬─┘
      └────────┘                           └────┴──┬─┴────┘
   easy: nobody changes the program         somebody in front, who shares out the visitors
   it has a limit, and it is still ONE      it has almost no limit, and one can die
```

Scaling out has a condition: **any copy can serve any visitor**. If the basket of Mia is in the memory of machine 1, machine 2 greets her as a stranger. So the basket goes to a database that all of them can see.

At home, growing means buying for the worst hour of the year, and heating the room with it for the other 8,759. In the cloud there are thousands of machines waiting. You ask for seven more at ten, and give them back at noon. To grow **and shrink** quickly, by itself, is called **elasticity**.

[[scale]]

## What a machine eats

A machine is also a thing. It needs strength, electricity and a place where it does not melt.

**Compute** is how much it can calculate: processor and memory. For a rented machine it is only a number on the bill. For the thermometer of 12 euros it is a wall. It has no strength for modern encryption, and there is no space for a program that watches it, an *agent*. What cannot defend itself needs somebody in front:

```
   thermometer ─── its own zone ───► small box (gateway) ─── encrypted ───► the servers
   weak, no agent                    strong, and it gets updates
```

**Power requirements.** What does it consume, and what happens **without** it?

- A server goes off in the middle of a sentence. A battery (**UPS**) gives it minutes to close well, and a **generator** gives it hours, if somebody has bought diesel.
- An alarm or a smart lock: does it work in a blackout? For how long?
- A thing with a battery pays for each word. Sending, encrypting and listening all eat. So *more security* and *more often* mean *sooner dead*, and somebody has to climb a ladder.

**Environmental requirements.** Ada kept the first server in a cupboard, under the pipe of the bathroom. A machine room asks for:

| | What goes wrong | What is done |
|---|---|---|
| **heat** | it slows down, stops, and dies young | cold air. The usual advice is between 18 and 27 °C where the machine breathes in |
| **humidity** | too wet, it rusts. Too dry, a finger gives sparks | it is measured, and it rings |
| **water and fire** | the pipe above, the river beside | not under a pipe, not in the cellar. Detectors, and a gas in place of water for the fire |
| **space** | no room for the second one, and the floor has a limit of weight | you measure before you buy |

In the cloud, all of this table is work of somebody else, and you pay for it inside the bill.

[[battery]]

## How does it come back?

One day it breaks. **Ease of recovery** is how much work it is to have it again, and it depends a lot on where it lives. The question is: *is it written down how it was made?*

| | To have it again | What makes it slow |
|---|---|---|
| a function or a container | start another one, from the same package | almost nothing, **if the data live in another place** |
| a rented machine | one command, or a file that describes it, and then the data | putting the copy back |
| a server of yours | buy it, wait for the van, install, and then the data | the van. And the only person who knows how it was |
| an embedded or industrial machine | the maker comes, if the maker still exists | a piece that nobody makes any more |

So for the last two you pay **before**: a spare one on the shelf, and a copy of its program and of its settings. A machine that takes three weeks to come back does not need a better antivirus. It needs a brother.

[[back]]

## Can you see inside?

For each box there are two families of programs. The question is not *which one is more secure?* It is *what will I do on the bad day?*

| | **Open source** | **Proprietary** |
|---|---|---|
| **who sees the code** | anybody. That does not mean that somebody has looked | only the maker. You believe what they say |
| **who repairs it** | the people of the project, you, or somebody that you pay | only the maker, on the day when they want |
| **if they get tired of it** | another person can go on with it | it is over. It still runs, with its flaws for ever |
| **cost** | no licence to pay, but you pay with hours, and with people who understand it | a licence, often for each person or each year |
| **support** | a forum, or a company to which you pay for it | a contract and a telephone, if you pay for that one |

In both cases somebody has to look at the published flaws, and put in the updates. An open program that nobody updates is as weak as a closed one.

[[code]]

## A lock that people leave open

In June, Ada put a code of fourteen digits on the door of the warehouse. In July there was a box holding it open. Nobody was bad. They had pallets in their hands.

This is **usability**, and it belongs in the table with the others: how much work it gives to a person who has something else to do. When security is in the way, people walk round it, and then you have the cost **and** no lock. A card that opens with a touch is weaker on paper than fourteen digits, and much stronger than a box.

A good test before you choose: *who will use this with their hands full, in a hurry, on a Monday?* Go and ask them.

[[words]]

## One page for Vera

You have all the questions. Before the answer, an example with the photos (thing 3):

| Question | The photos |
|---|---|
| **Technical** | |
| compute, scalability | very little. If a hundred photos arrive together, a hundred functions wake up |
| power, environment | nothing of ours |
| ease of recovery | the code is written down. It is published again in a minute |
| usability | Leo leaves a photo in a folder, and that is all |
| **Business** | |
| cost | fifteen seconds a day: cents. A machine switched on all month for that would be silly |
| ownership | the code is ours. The way in which it wakes up belongs to that provider: to leave, there is something to write again |
| risk | the permissions of the function. It may read one folder and write in another one, and nothing else |
| **Decision** | **serverless**. We look again if one day there are thousands of photos an hour |

Look at what the table does **not** say: that serverless is good. It is good for *this*. And the last line says what would change your mind.

[[decide]]

## What you can do now

Somebody says *let us put it in the cloud*, or *let us bring it back home*, and you no longer have an opinion. You have eleven questions: compute, power, environment, scale, recovery and usability; cost, ownership, risk, the code that you can see, and the way out.

Write your five lines in the notebook. For your own house: where do your photos live, and how would you take them out of there? Try it with ten of them.

Some of these things will stay in your building. Then somebody can walk up to them, with a coffee in one hand and a card that is not theirs. Next, **Doors, Cards and Radio**. (All the names of today are together in **The Words of the Exam**, for the day when you need them.)
