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

| Floor | | What you have seen of it |
|---|---|---|
| 7 | Application | HTTP, DNS, what the programs say |
| 6 | Presentation | how it is written: UTF-8, JPEG, encrypted or not |
| 5 | Session | keeping a conversation open |
| 4 | Transport | TCP, UDP and the **ports** |
| 3 | Network | the **IP** addresses, and the routers |
| 2 | Data link | the **MAC**, the number of the network card, and the switches |
| 1 | Physical | the cable, the radio |

It is of use for one thing: to say *where*. *The firewall works on 3 and 4. The one that reads the pages works on 7. This problem is on 1: it is unplugged.*

[[layers]]

## Cut it in pieces

A big house with no doors burns down in one night. So the network is cut into **zones**, with a firewall between them. In the same building and with the same cables it is done with **VLANs**: the switch puts a number on each conversation, and the ones with different numbers do not see each other.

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

This is one more reason for HTTPS everywhere: if they are in the middle, they only see noise. And the switches have a guard for this, *dynamic ARP inspection*, which is almost always switched off.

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

## Where is the inside now?

This drawing has walls, and an idea underneath: *inside there are good people*. Then came the cloud, the laptops, and working from the kitchen.

A **VPN** makes a tunnel from your kitchen to the office. What goes inside is encrypted, and you are as if you were there. That is its strength, and its problem: whoever steals your key is **also** there, and can knock at everything.

**Zero trust** changes the question. It does not ask *where are you?* For each thing that you open, it asks *who are you?*, *is this computer healthy?* and *do you need this one?* It is not a product, although it is sold as if it were. It is three habits: check always, give little, and think that somebody is already inside.

[[trust]]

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

You can say how far a fall reaches, and make it shorter with nine lines. You know the seven floors, the second address that nobody was looking at, how somebody puts themselves in the middle, and how to recognise a network that has the name of yours. And you know what is sold as *zero trust*, and what it is.

Write your five lines in the notebook. If tonight you want to use it at home: put your television, your lights and your cameras on the network of the guests. Your router can already do it.

The walls are in their place. Two questions are left: who may plug a cable in, in **Who May Plug In?**, and whose keys are still open, in **Who Still Has a Key?**
