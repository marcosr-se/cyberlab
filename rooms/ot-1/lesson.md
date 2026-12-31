## A pump that obeys

The supplier of glass of Lantern has a problem. On Tuesday a pump stopped for four seconds, and one hundred lamps went to the bin. Nobody had touched the pump. The screen said that all was well.

Nobody got past a password, because there was no password. A box in the network said *stop*, and the pump stopped. Half of the things in this room are like that pump. They were built to **obey**, by people who thought that nobody else would ever be there.

This room is about them: the machines of a factory, the radio, the cards and the phones. For each one, four questions: what it believes, what goes wrong, what it leaves behind, and what closes it. All the examples are invented, and there is nothing to attack here. In a real factory a careless test can hurt a person.

## Floors of a factory

In **The Map of a Company** you put the factory apart. Inside, it has floors too. The best-known drawing is the **Purdue model**:

```
 5  the company: email, internet                 ┐
 4  the office: orders, stock, invoices          ┘  IT
────────── 3.5  the industrial DMZ ──────────────
 3  the plant: plans of the day, records         ┐
 2  the screens where a person watches (SCADA)   │  OT
 1  the PLC: the small computer that decides     │
 0  the things that move and measure: pump, probe┘
```

A **PLC** (*programmable logic controller*) reads a probe, decides, and moves something, many times each second. The rule of the drawing is simple: **each floor speaks only with the next one**. Nothing goes from the office to a PLC in one jump. What both sides need, such as the numbers of the day, waits in 3.5.

[[floors]]

## Languages without a password

The protocols of the factory are old, and most of them were born in a cable where only friends lived. By default they have no encryption and do not ask who is speaking:

| Protocol | Usual port | Where you meet it |
|---|---|---|
| **Modbus TCP** | 502 | factories, everywhere. The oldest and the simplest |
| **DNP3** | 20000 | electricity and water, over long distances |
| **BACnet** | UDP 47808 | buildings: heat, air, lifts |
| **MQTT** | 1883, and 8883 with TLS | small things that publish numbers: thermometers, meters |
| **CoAP** | UDP 5683 | a kind of tiny HTTP for things with a small battery |
| **CAN bus** | no port: it is a cable | cars, lorries, machines |

A PLC keeps its numbers in **registers**, small numbered boxes. In Modbus, a message says a **function** and a box: function `3` reads registers, `6` writes one, and `16` writes several.

To write in a register without permission is **register manipulation**, and it lies to a factory in two ways. One is to write an order: *pump, stop*. The other is worse: to change the number that the person sees. The oven is at 900 degrees and the screen says 700. To read or change these messages on their way, because they are not encrypted, is called a **plaintext attack**.

In the **CAN bus** the messages say *what* they are about, and not *who* sends them. The brakes cannot know if the message came from the pedal or from the radio with the music. That is why a modern car has a **gateway** between the radio and the brakes, which lets only a few messages pass.

This is a piece of what a sensor wrote on Tuesday. The screens of the plant are `10.60.2.10`, and only they give orders:

```
09:14:02  10.60.2.10  → 10.60.1.7:502   function 3   register 40   read
09:14:03  10.60.2.10  → 10.60.1.7:502   function 3   register 41   read
09:14:31  10.60.4.23  → 10.60.1.7:502   function 3   register 40   read
09:14:33  10.60.4.23  → 10.60.1.7:502   function 6   register 40   value 0
09:14:37  10.60.2.10  → 10.60.1.7:502   function 6   register 40   value 1
```

[[pump]]

What closes it, if the PLC cannot be changed until the stop of August? **Around** it: a firewall that lets only the screens write, a sensor that shouts when anybody else uses a function that writes, and one door only for whoever comes from outside to repair.

And how do you test a place like this? First **listen**: a copy of the traffic, from a **SPAN** port of the switch or, better, from a **TAP**, a small piece in the cable that only copies and cannot disturb. Then you read the drawings and the settings. An active scan is done on a spare machine, or in the stop, with somebody of the plant beside you.

[[test]]

## What the air says

A Wi-Fi network shouts its name about ten times each second. So a map of the air can be made without joining anything:

| Program | What it is for | What it cannot say |
|---|---|---|
| **inSSIDer** | a window with the networks around: name, channel, strength, protection | who is inside |
| **Kismet** | listens and says nothing. It also finds networks with a hidden name, and it can work as a sensor for you | the content of an encrypted network |
| **Aircrack-ng** | a box of tools: one records, one sends messages, one tries passwords against a recorded greeting | anything about a WPA3-only network with a recorded greeting |
| **WiGLE** | a public map of the world, with the names of the networks and their place | what is inside |
| **WiFi-Pumpkin** | makes a false access point, for tests with permission | |

To drive around writing down networks is **wardriving**, and WiGLE is made of the walks of thousands of people. There is a lesson of privacy in it: if your network is called `Lantern-Vera-home`, the map says where Vera lives.

Networks share the air in **channels**. In the band of 2.4 GHz only 1, 6 and 11 do not step on each other. A sensor has to visit them all, one after another: that is **channel scanning**. And with the **strength** from three places you can find where a box is: it is near the place where the number is closest to zero.

And some things do not look for a flaw. They push:

| Attack | What you see | What closes it |
|---|---|---|
| **deauthentication** | everybody falls off the network at once, and there are hundreds of *goodbye* messages | protected management frames (WPA3 has them always) |
| **evil twin**, often with a false **captive portal** | the name of your network with another box behind, and a page that asks for the password of the company | an account for each person that checks the certificate of the network. Your Wi-Fi never asks for the password of the email on a page |
| **jamming** | nothing is heard on a channel, by anybody | a cable for what matters. It is a crime almost everywhere |
| **WPS PIN** | many tries of PIN against one box | WPS switched off |

The first two go together. First they throw you out, and then your phone looks for the name that it knows, and finds the stronger one.

[[air]]

## Cards and small radios

You know from **Doors, Cards and Radio** that a card is a number. Now the names that a tester uses:

- The old cards work at **125 kHz**. They say their number to whoever asks, so a cheap device makes a copy: **badge cloning**. Many newer ones work at **13.56 MHz**, and some of them prove a secret without saying it. The number of MHz is not enough: some old cards of 13.56 are broken too, so ask for the **model**.
- **Bluetooth spamming** fills the phones around with windows, *do you want to pair?* It steals nothing. People get tired, and one of them says yes. The answer is to switch Bluetooth off for a while, and to update.
- **Lock picking** opens a lock without its key and often without a mark. A tester does it only if the page of permission says so. The report does not say *I am good with my hands*. It says which lock, how long it took, and that nobody noticed.
- A **site survey** is done before all that: which doors, which cameras, at what time people smoke, where the bins are. To look from the street is usually allowed. To photograph people or film a door for days may not be. So it goes on the page of permission too.
- **Surveillance** is the same done by somebody without permission, and for days: who has the keys, at what time the cleaner comes. The signs are a car or a person that is there again and again, and somebody who asks strange questions. Say it at the reception, change the hours of what is valuable, and do not leave the plan of the shifts on a window.

**BlueStrike** is a name that is in the list of the exam, for tests of Bluetooth. What you have to know is what such a test looks for: devices that let themselves be found, old ones with flaws, and pairings that nobody asked for. In your phone you see a device or a window that you did not begin. It is closed as before: off, not discoverable, updated.

[[card]]

## The phone on the table

A phone is a good safe while nobody has opened it. To take away the limits of the maker is called **jailbreak** on an iPhone, and **rooting** on Android. After that, an app can no longer trust the box where it lives. And a tester does it on **their own** phone, to look at the app from inside:

| Program | What it does | What the owner of the app does about it |
|---|---|---|
| **MobSF** | takes the package of the app and writes a report, without running it (it can also run it) | reads the report before the customers do |
| **ADB** (*Android Debug Bridge*) | the official cable between a computer and an Android: files, records, installing | nothing: it is a tool of the maker. Whoever has the phone keeps *USB debugging* off |
| **Drozer** | plays the part of another app of the same phone, and knocks at the doors that your app left open | closes the doors that nobody needs: components that are `exported` |
| **Frida** | changes a program **while it runs**: *this function will always answer yes* | does not let the phone decide. The server checks again |

The last line is the important one, and you know it from **The App in Your Pocket**: a check that lives in the phone belongs to the owner of the phone.

Two more names, for packets. **Scapy** is a library of Python that builds packets piece by piece, also impossible ones, and reads them. To build them like this is **packet crafting**. In a capture they are easy to see: flags that never go together, sizes that do not add up, an answer without a question. A firewall that remembers the conversations throws them away. In the air, the false *goodbye* is a crafted packet too, and protected frames close it. And to send thousands of them, each one a little wrong, to see if the program on the other side falls, is **protocol fuzzing**: only on a table, never in a plant that works. From the other side you see hundreds of messages with a bad shape, and a service that starts again and again. It is closed by a program that checks what it reads, by updates, and by a wall. **tcpreplay** sends again a capture that you already have. Ada uses it for something very useful: she records the bad Tuesday once, and plays it each month in front of her sensor. *Did it ring?*

These lines are from a small program that somebody left on a laptop of the plant:

```python
from scapy.all import IP, TCP, sr1
for n in range(1, 255):
    r = sr1(IP(dst=f"10.60.1.{n}") / TCP(dport=502, flags="S"), timeout=1, verbose=0)
    if r and r.haslayer(TCP) and r[TCP].flags == "SA":
        print(n)
```

`S` is the flag SYN, and `SA` is SYN and ACK, as in **Talking to Machines**. `sr1` sends one packet and waits for one answer.

[[script]]

[[match]]

## One page for the factory

[[page]]

## What you can do now

You can draw the floors of a factory, and say why a pump obeys anybody. You can read a few lines of Modbus and find the one who had no reason to write. You know what the air tells a stranger, and the names of the programs that listen to it.

Write your five lines in the notebook. Later, in **Names in the Night**, come the other programs that leave a mark: the ones for websites, for the cloud and for people.
