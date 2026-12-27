## A camera and the salaries

Somebody bought four cameras for the warehouse, on offer. They have a password that is on the internet, and nobody will ever update them. Does it matter? It depends on one thing: **what can the camera see?**, and I do not mean the warehouse.

At Lantern, everything is plugged into the same network. The camera, the printer, the phone of a visitor and the database of the orders say hello to each other. It is called a **flat network**, and it is how almost all of them are born.

Press **Start machine**. You have the drawing of the office, and two small programs that ask it questions without touching any network:

```run
cd ~/map
column -s, -t devices.csv
```

`doors` are the ports where something answers. `blast` tells you how many of them a machine can knock at. It is what you lose if that machine falls, and it is called the **blast radius**:

```run
blast camera-1 | head -5
```

[[flat]]

## Seven floors

Before you cut the network, a list that you will hear all your life: the **OSI model**. It says that a conversation has seven floors, and each one only talks with the one below. You already know almost all of them:

| Floor | | What you have seen of it | In TCP/IP |
|---|---|---|---|
| 7 | Application | HTTP, DNS, what the programs say | application |
| 6 | Presentation | how it is written: UTF-8, JPEG, encrypted or not | application |
| 5 | Session | keeping a conversation open | application |
| 4 | Transport | TCP, UDP and the **ports** | transport |
| 3 | Network | the **IP** addresses, and the routers | internet |
| 2 | Data link | the **MAC**, the number of the network card, and the switches | link |
| 1 | Physical | the cable, the radio | link |

The last column is the shorter list, the one with which the internet was really built: the **TCP/IP model**, with four layers. It puts 5, 6 and 7 together, and also 1 and 2. When somebody says *layer 7*, they are counting with OSI.

The seven floors are of use for one thing: to say *where*. *The firewall works on 3 and 4. The one that reads the pages works on 7. This problem is on 1: it is unplugged.*

[[layers]]

## Cut it in pieces

A big house with no doors burns down in one night. So the network is cut into **zones**, with a firewall between them. In the same building and with the same cables it is done with **VLANs**: the switch puts a number on each conversation, and the ones with different numbers do not see each other.

There is a stronger way, **physical segmentation**: other cables and other switches, and nothing in common. If there is no cable or radio to any other network at all, it is **air-gapped**. The control of a power station can be like that. But somebody has to bring the updates by hand, and a USB stick has crossed that gap before.

| | With VLANs | With separate machines |
|---|---|---|
| to change it | a line in the switch | a person with a ladder |
| what can go wrong | one mistake in one switch joins two zones | somebody has to plug in a cable |
| for | almost everything in an office | what can hurt people, or must never meet the rest |

These are the zones of Lantern:

```
   internet ──► [ firewall ] ──► dmz       the shop, which everybody can visit
                     │
                     ├────────► servers   what we really care about
                     ├────────► office    people, with their computers
                     ├────────► cameras   what nobody can update
                     └────────► guests    only the way out
```

The **DMZ** is the zone for what is seen from the outside. If the shop falls, they are in the DMZ, and between them and the servers there is still a wall.

And how do you know which doors to leave? It is not guessed: **you ask what each thing needs**. Ada has done it:

```run
column -s, -t needs.csv
```

Now, the rules. In this one there is only one line, and it says yes to everything:

```run
cat rules.txt
reach guests orders-db 5432
```

Each rule has four words: `allow` or `deny`, from where, to where, and the port. From and to can be a zone or one machine, and `any` means *whatever*. **The first line that fits decides.** What no line mentions is not allowed: it is called **deny by default**, and it is the most important sentence of a firewall.

Write yours with `nano rules.txt`. Take away the one that says yes to everything.

[[rules]]

Look again at what the camera sees now:

```run
blast camera-1
```

The other cameras are still there. Inside a zone, the conversations do not go through the firewall. That is why a zone is only as strong as its weakest machine.

The next step is a wall around **each machine**, or each program, with its own short list of who may talk to it: **micro-segmentation**. A VLAN separates groups. This separates neighbours, and the second camera no longer hears the first one.

## Fewer doors, less behind them

The website of Lantern had five open doors in January: the shop (443), an old copy of it (8080), the machine itself (22), a panel (9000) and an FTP that nobody remembered (21). Now the street sees one, 443. All the points where somebody can try to come in are the **attack surface**, and Ada has made it smaller, as you did in **Talking to Machines**.

There are three ideas here, and they answer three questions:

| | The question | You improve it when… |
|---|---|---|
| **attack surface** | in how many places can they try? | you close or take away something |
| **blast radius** | if one falls, what else falls? | you put a wall behind it |
| **diversity** | does one flaw open everything? | the pieces come from different makers |

About the third one: Lantern has two firewalls, one behind the other, of the same maker and model. The day that a flaw is published, whoever passes the first one passes the second one too. Two equal machines help you when one **breaks**. Two different ones help you when one **has a flaw**. The price: Ada has to learn two.

[[change]]

## An address that nobody was looking at

You have not typed an address into your phone in your life. When it arrives on a network, it shouts *does anybody have an address for me?*, and a server answers. It is **DHCP**. Look at the danger: the computer believes the first one that answers, and that answer also says which is the way out and who knows the names. The good switches only let the real server answer.

And there are two families of addresses. The ones that you know, **IPv4**, ran out years ago. The new ones, **IPv6**, are longer, `2001:db8::25`, and almost all the computers have both of them switched on, also when nobody has asked for it.

So a machine has two doors to the street. Ada closed port 22 of all the servers, and tried it from the office with their IPv4 addresses. Here is what answers by each one:

```run
diff open4.txt open6.txt
```

[[six]]

## Somebody in the middle

On floor 2, the computers find each other by asking aloud: *who has 10.13.10.1?* And whoever has it answers with its MAC. It is called **ARP**. Nobody checks the answer. It is a protocol of 1982, when everybody in the room knew each other.

If somebody answers *it is me* without being it, your conversation goes through their computer, and from there on to its place. You notice nothing. It is called being **in the middle** (*on-path*), and in the drawing it looks like this:

```
  you ──────────────► the way out          as it should be
  you ──► somebody ──► the way out         and they read what is not encrypted
```

`10.13.10.1` is the way out of the office. In the log is who has said that they have each address:

```run
grep 'is at' arp.log | head -4
grep '10.13.10.1 ' arp.log | cut -d' ' -f2- | sort | uniq -c
```

The way out has two different cards. That cannot be.

[[liar]]

The switches have a guard for this, *dynamic ARP inspection*, which is almost always switched off.

And what do they do there? Often they only listen, which is called **sniffing**: reading the messages that go by. In a Wi-Fi without a password they do not even have to be in the middle, because the radio reaches everybody. What they get depends on the protocol:

| They read everything | Its brother, encrypted |
|---|---|
| **HTTP**, 80 | HTTPS, 443 |
| **Telnet**, 23, a terminal from far away · **FTP**, 21, files | SSH and SFTP, 22 |
| mail: **SMTP**, 25 · **POP3**, 110 · **IMAP**, 143 | the same with TLS: 465 · 995 · 993 |
| **LDAP**, 389, the directory of the people of a company | LDAPS, 636 |
| **SNMP** versions 1 and 2c, 161, how a machine is doing | SNMP version 3 |

With the second column they still see who talks with whom, and how much.

[[sniff]]

## The network that goes through the walls

With Wi-Fi nobody has to come into the building. These are the ways of protecting it:

| | How you come in | For |
|---|---|---|
| **open** | without anything | nobody |
| **WPA2 / WPA3-Personal** | the same password for all | home, or the visitors |
| **WPA2 / WPA3-Enterprise** | each one with their account or their certificate (it is called **802.1X**) | a company |

With one password for everybody, the day that somebody leaves you would have to change it on forty phones. Nobody does it.

And the phone is a trusting animal: if it knows a network by its name, it joins the strongest one that has that name. Whoever puts up one with the same name has an **evil twin**.

```run
column -s, -t wifi.csv
cat our-wifi.txt
```

(The strength goes the other way round: -39 is stronger than -80.)

[[twin]]

The exam calls each aerial an *access point*. The evil twin copies your name. A **rogue access point** is any one in your building that nobody allowed, such as the cheap one that somebody of the office plugs in *because the signal is bad*. It is a door to your network, without a lock.

You found it with a list. At three in the morning a **WIPS** does it (*Wireless Intrusion Prevention System*): its sensors listen to the radio, compare with the list of our aerials, and **cut**. They throw the phones off the false network, or close the socket where it is plugged in. If it only warns, it is a *WIDS*, with a D for *detection*. And the Wi-Fi of the café is strange, but it is not yours: cutting that one is against the law in many countries.

## Where is the inside now?

This drawing has walls, and an idea underneath: *inside there are good people*. Then came the cloud, the laptops, and working from the kitchen.

A **VPN** makes a tunnel from your kitchen to the office. What goes inside is encrypted, and you are as if you were there. That is its strength, and its problem: whoever steals your key is **also** there, and can knock at everything.

**Zero trust** changes the question. It does not ask *where are you?* For each thing that you open, it asks *who are you?*, *is this computer healthy?* and *do you need this one?* It is not a product, although it is sold as if it were. It is three habits: check always, give little, and think that somebody is already inside.

[[trust]]

## Which guard stands where?

Ada has money for some guards, and an empty drawing. A guard only sees what passes in front of it, so the place matters as much as the box:

| The piece | Its work | Its place |
|---|---|---|
| **firewall** | who may cross | on every border between zones |
| **WAF**, a firewall for websites | it opens the HTTPS of the shop, and reads what each visitor asks | just in front of the website, behind the firewall |
| **IDS**, from **Tripwires** | it reads a copy, and warns | beside the wire that goes to what matters. In the street it would shout all day |
| **jump server** | the only machine from which the servers are managed. It records everything | alone in a zone |
| **VPN gateway** | the end of the tunnel | where the street can reach it, and never among the servers |
| sensors of the **WIPS** | the radio | where the people and their phones are |

This is the drawing, with letters in place of the names:

```
  internet ──[ A ]──┬──[ B ]──► dmz: the shop
                    ├─────────► office           C, on its ceilings
                    ├─────────► D, a zone with one machine, for managing
                    ├─────────► E, where the people at home arrive
                    └────┬────► servers
                         └ F, looks at a copy of this wire
```

[[place]]

## Things that move

There is one network that you must treat in another way. In a factory, computers move arms, open valves and measure temperatures. It is called **OT** (*Operational Technology*), and the priorities are the other way round:

| | An office | A factory |
|---|---|---|
| what comes first | that nobody reads it | that **nobody gets hurt**, and that it does not stop |
| updates | every month | in the stop of August, if there is one |
| how long a machine lasts | five years | twenty-five |
| a fast scan with `nmap` | nothing happens | something can stop |

So it goes apart, with one door only, and looked at by somebody who knows the factory. Never try anything there on your own.

[[map]]

## What you can do now

You can say how far a fall reaches, and make it shorter with nine lines. You know the seven floors, the second address that nobody was looking at, what somebody in the middle can read, and how to recognise a network that has the name of yours. You can put each guard in its place, and you know what *zero trust* really is.

Write your five lines in the notebook. If tonight you want to use it at home: put your television, your lights and your cameras on the network of the guests. Your router can already do it.

The walls are in their place. Two questions are left: who may plug a cable in, in **Who May Plug In?**, and whose keys are still open, in **Who Still Has a Key?**
