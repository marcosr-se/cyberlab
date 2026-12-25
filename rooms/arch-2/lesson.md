## A socket on the wall

In the meeting room of Lantern there is a socket for the network, under the table. Anybody who waits there for ten minutes with a laptop can find it. What happens if they plug in?

In **The Map of a Company** you cut the network in zones, and you wrote what may cross. But a firewall only decides about what goes **through** it. Before that there are questions that nobody has answered yet:

```
   the socket          the switch            the firewall         the internet
   who are you? ─────► which zone is ─────►  may this cross? ───► who is at the
                       yours?                (you know this)      door, and how many?
```

Today you walk along that line, from the cable to the street. Press **Start machine**. The case is invented, and the names of the settings are the real ones:

```run
cd ~/net
ls
column -s, -t devices.csv
```

## One switch that is several

You know that with VLANs a switch puts a number on each conversation. Now look at how that number travels between **two** switches:

```
   pc-ada ──── access 10 ┐                              ┌ access 10 ──── pc-tom
                         │ sw-1 ═══ trunk 10,40 ═══ sw-2│
   camera-1 ── access 40 ┘      [10|data] [40|data]     └ access 40 ──── camera-3
```

| Word | What it is |
|---|---|
| **access port** | for one device, with one VLAN. The device does not know that VLANs exist |
| **trunk** | one cable for several VLANs, with a list of which ones may use it |
| **tag** | the number that goes stuck to each message on a trunk. The standard is called **802.1Q**, and the number goes from 1 to 4094 |

When a message leaves by an access port, the switch takes the tag off. So everything depends on the table of the ports. Three mistakes come up again and again:

- **A device in the wrong VLAN.** It hears a zone that is not its own, and between them there is no firewall.
- **A desk on a trunk.** Whoever sits there can write the tag that they want, and choose the zone.
- **A VLAN that is missing at one end** of the cable. This one is not dangerous. Something does not work, and somebody *arranges* it by opening everything.

Here is the table of Lantern, and what Ada wants. Many cameras were moved this month:

```run
column -s, -t ports.csv
cat vlans.txt
```

`sees` is a small program of this room. It tells you who hears a device **directly**, without the firewall:

```run
sees printer
```

[[wrong]]

Now put the table right, with `nano ports.csv`. In each line there are five pieces: the switch, the port, the mode (`access`, `trunk` or `off`), the VLANs with a space between them, and the device. For a port that is off, write `-` as the VLAN.

[[ports]]

## Who are you, before the cable works

The table is right, and the socket of the meeting room is still a socket. It gives the network to whoever has a cable. The solution is that the network asks first. It is called **802.1X**, and there are three characters:

```
   the device             the switch, or the Wi-Fi         the server
   (supplicant)           (authenticator)                  (authentication server)

   "I am nina"   ───────► "wait there"
                          "is this one good?"  ──────────► looks at the account
                          opens the port, in   ◄────────── "yes, and she goes to VLAN 10"
   she has a network ◄─── that VLAN
```

The switch does not know anybody. It is a doorman with a telephone. Until the server says yes, the port lets nothing through except that conversation.

The language between the doorman and the server is **RADIUS**, by UDP, on ports 1812 and 1813. The answer is `Access-Accept` or `Access-Reject`, and with the yes it can also send the VLAN. The Wi-Fi *Enterprise* that you know does the same.

> In an exam you will also see **TACACS+**, on TCP port 49. In one line: RADIUS is for the people who come into the network, and TACACS+ is for the administrators who come into the switches, with a yes or a no for each command.

And the devices that cannot say who they are, such as a printer? For them there is a back door, **MAB**: the switch sends the MAC of the device as if it were its name. But a MAC is not a secret. It is written on a label, and any laptop can say that it has another one.

This is the record of the server, FreeRADIUS, which is free and very common:

```run
head -3 radius.log
```

```
Mon Oct  4 08:02:19 2027 : Auth: (859) Login OK: [sara] (from client sw-2 port 4 cli 02-5B-…)
└───────── when ───────┘               └ result ┘ └who┘              └ which socket ┘ └ its MAC ┘
```

With MAB, the *who* is the MAC. Every other day a visitor tries the socket of the meeting room, and it says `Login incorrect`. That is all right. But one afternoon, in that socket, there was a `Login OK` that cannot be true. Who had the room is in `bookings.csv`:

```run
column -s, -t bookings.csv
```

[[who]]

What do you do with the printers, then? They go in a VLAN of their own, from which they can talk with almost nobody. The day that somebody says *I am the printer*, they receive the life of a printer.

## Who talked with whom

So somebody was in the network for a while as if they were the printer. What did they do? There is no recording of everything that goes through, because it would not fit on any disk. There is something cheaper, which is like the bill of the telephone: **who called whom, when, and how much**. Not what they said.

Each line is a **flow**, and the routers and the switches write them alone. It is called **NetFlow**, and its version as an open standard is **IPFIX**. In this file, the bytes go first:

```run
head -3 flows.txt
sort -nr flows.txt | head -4
```

```
162  2027-10-06 16:54  10.13.20.31  10.13.10.34  53
└ bytes └── when ───┘  └── from ─┘  └── to ───┘  └ port of the service
```

Each direction is a flow of its own: the question is one line, and the answer is another one. And the biggest ones of all are the copy of every night. So *a lot* means nothing without *for this machine*.

What does a printer do in a normal week? It receives paper to print, by port 9100. The only conversations that it begins are small questions to the server of names, by port 53.

[[flow]]

To look at the messages themselves, and not only at the bill, you need a **sensor**, such as the IDS of **Tripwires**. There are two ways of giving it something to look at:

| | What it is | What happens |
|---|---|---|
| **SPAN port** (or *mirror*) | the switch copies the messages of some ports to another port | free, and in a minute. When there is a lot of work, the switch leaves copies out, and does not tell you |
| **TAP** | a small box in the middle of the cable, which divides the signal | it copies everything, and nobody can see it. You buy it, and you unplug a cable to put it in |

And where? In front of what you would not like to lose. A sensor on the side of the street sees a thousand people trying. One between the office and the servers would have seen this printer.

## A tunnel that does not go up

The workshop that cuts the glass needs the drawings, which are in the servers of Lantern. Between the two buildings there is only the internet. For that there is **IPsec**: the two firewalls make a tunnel, and the computers behind them do not notice anything.

```
   tunnel mode       [ new address | ESP |▒▒ old address + data ▒▒ ]     between two buildings
   transport mode    [ old address | ESP |▒▒▒▒▒▒▒▒ data ▒▒▒▒▒▒▒▒▒▒ ]     between two machines
```

`ESP` is the part that encrypts. (Its brother `AH` signs and does not hide anything, and it is hardly used.) Before the first byte, the two sides have to agree. That conversation is called **IKE**, it goes by UDP, on port 500 or 4500, and it has two phases:

| Phase | The question | What has to be the same on both sides |
|---|---|---|
| 1 | *how do we two talk, and are you really you?* | the cipher, the hash, the group for making the keys, and a certificate or a secret |
| 2 | *what goes through the tunnel?* | the cipher and the hash for the data, the mode, and the networks of each side |

(In version 2, IKEv2, the phases have other names, and everybody goes on saying *phase 1* and *phase 2*.)

A tunnel almost never fails because somebody is attacking. It fails because two people on the telephone have written two different things. Look at both papers:

```run
cat ours.conf
cat theirs.conf
```

`aes256-sha256-ecp256` is a **proposal**: a cipher, a hash and a group. `local_ts` and `remote_ts` are the networks of *this* side and of the *other* one, so in the two papers they are the other way round.

`tunnel` makes the two papers meet, and tells you where they stop. In a real machine you would read the same words in the log:

```run
tunnel
```

The other side accepts two proposals, a new one and a very old one. The old one would work too. That is the trap: `3des`, `sha1` and `modp1024` are still in thousands of tunnels, because *they work*.

[[tunnel]]

And the VPN with which you work from home? That one often goes over **TLS**, on port 443, like any website. It passes through the Wi-Fi of any hotel, and it can open only one program, and not a whole network. In general: IPsec between buildings, TLS for people.

## The ones who stand in front

Now go to the street. In front of the shop there is a machine that is not the shop. The word **proxy** means *somebody who speaks for another one*, and there are two that people mix up:

| | It speaks for… | For example |
|---|---|---|
| **forward proxy** | the ones who go **out** | the office visits the internet through it, and it writes down who visits what |
| **reverse proxy** | the ones who are **visited** | the customers believe that they talk with the shop, and they talk with it |
| **load balancer** | several equal machines | it shares out the visits, and stops sending them to the one that does not answer |

The reverse proxy opens the HTTPS, so it can read the letter that the firewall could not. If besides it has rules about what it reads, it is a **WAF** (*Web Application Firewall*). OWASP gives away a good set of them, the *Core Rule Set*.

The WAF of Lantern has one rule: *nobody from outside may ask for a page that begins with* `/admin`. It is there because the panel does not ask for a password. *The WAF looks after it*, somebody wrote.

```run
grep ' 403' waf.log | cut -d' ' -f4 | sort | uniq -c
```

These are the pages that got a `403`, and that is it. (If you see `/old`, it is not of the WAF: the shop itself closed that page.) But an address can be written in more than one way. In the web, `%` and two digits is another way of writing a letter: `%6C` is an `l`, so `/%6Camps` and `/lamps` are the same page. The shop knows it, and turns it back into a letter. And the rule? It compares the text, before that.

```
   /lamps      ──► the WAF reads "/lamps"      ──► the shop reads "/lamps"
   /%6Camps    ──► the WAF reads "/%6Camps"    ──► the shop reads "/lamps"
```

[[passed]]

A good WAF turns the letters back before it compares. But the problem is underneath: **there are two programs reading the same text, and they do not read it in the same way**. There is always one more way of writing it.

So what is it good for? For buying **time**. A flaw is published on a Friday, the repair is on Tuesday, and a rule covers the days in between. It is called a *virtual patch*. It is worth a lot, and it has an end.

## Too many at the door

Sometimes nobody wants to come in. They want nobody else to come in. It is a **DDoS** (*Distributed Denial of Service*): thousands of machines at the same time, almost always stolen from people who do not know it.

| Kind | What it fills | Who stops it |
|---|---|---|
| **of volume** | your cable, with rubbish | whoever has a bigger cable: your provider |
| **of protocol** | the memory of the firewall or the server, with conversations that begin and never go on | the settings of those machines, and the provider |
| **of application** | the program, with pages that look normal and cost a lot of work | you: a limit for each visitor, a copy of the answer already made, a WAF |

The first one has a famous trick, **amplification**. With UDP, nobody checks the address of the sender:

```
   the attacker ── a small question, signed with YOUR address ──► a server of names, badly closed
                                                                       │
   you  ◄──────────── a big answer that you did not ask for ───────────┘

   for each byte of question:   DNS 28 to 54     NTP 557     memcached 10,000 to 51,000
```

This gives you homework too. If you have a server of names that answers to anybody, one day you will be the one who sends the answer.

**What do you do when it comes?** The plan is written before, with the telephone numbers on paper:

1. Is it an attack? Look before you call.
2. Call your **internet provider**, or the company that has your website. The big ones filter it before your cable.
3. Write down what you see: since when, which pages, some of the addresses.
4. Look at the **rest** of the house. Sometimes the noise at the door is so that nobody looks at the window.
5. In Spain, INCIBE helps companies for nothing, at the number **017**.

Step 1 is less easy than it looks. You have four nights of the shop. In September there was also an offer that began at midnight, and it was announced in a newsletter. Each line has the time, the address, the page, the status, and from which site they came:

```run
wc -l nights/*
head -4 nights/*
```

A lot of lines is not an attack. Ask what a person would do: they look at several pages, they download the photos, they come from some place, and some of them pay.

[[night]]

[[page]]

## Names that lie

One piece is missing. The customer writes the name of the shop, and a server of names says the address. And if it says another one?

The server of names of your provider does not ask each time. It keeps the answers for a while, in its **cache**. If somebody manages to put in a false one, everybody who asks there goes to the wrong house, with the right name in the browser. It is called **DNS cache poisoning**. (HTTPS helps you here: the false house does not have the certificate.)

There are two medicines, and people think that they are the same one:

| | What it does | What it does not do |
|---|---|---|
| **DNSSEC** | the owner **signs** the answers, so nobody can change them on the way | it does not hide anything. Everybody still sees what you ask for |
| **DNS over HTTPS** (DoH) | the question goes **encrypted** to your server of names | it does not check that the answer is true. You only trust another server |

And neither of them knows if the name that you have typed is the one that you wanted.

One thing for a company: a browser with DoH switched on by itself no longer asks **your** server of names. The record in which you look for strange names goes blind.

[[dns]]

## A box that repairs?

Vera, the director, has been to a talk. She comes back with a catalogue, and with a sentence: *I will buy a WAF, so that we do not have to repair the shop.* It costs a third of what Leo asks for repairing the panel.

She is not being silly. She has a price on one side and *it will take three weeks* on the other. You have what you saw in `waf.log`.

[[director]]

## What you can do now

You can read the table of a switch and say who hears whom, explain what a network asks before it opens a port, find out who was behind a false name, and make two sides of a tunnel agree. You know what a WAF sees, how to tell an attack from a good day, and what each medicine of the DNS cures.

(For the certifications, all these boxes have a second name: they are together in **The Words of the Exam**.)

At home, go to the page of your router and look at the list of what is connected. Is there something that you cannot name? Write your five lines in the notebook.

Everything that you saw today had a cable and a socket. More and more companies rent all of this, and there the question of who may come in is not answered by a switch, but by a line in a policy: **Someone Else's Computer**.
