## Two machines

Until now you were inside the machine. In real life you almost never start there. You start at **your** computer, and the machine you care about is somewhere else in the network.

From this room on, the terminal opens on the **attackbox**: a Linux machine with the tools of the trade. The other machine is the **target**.

```
        the lab's private network
   ┌─────────────┐          ┌─────────────┐
   │  attackbox  │ ───────► │   target    │
   │  you        │          │      ?      │
   └─────────────┘          └─────────────┘
```

Press **Start machine**.

## Every machine has an address

An **IP address** is the number that identifies a machine in a network, such as `192.168.1.20`. It has four numbers between 0 and 255, with dots between them. Data travels in small pieces, called **packets**, and each packet carries the address of its destination, like a letter.

`ip -br addr` shows your own addresses:

```
hacker@attackbox:~$ ip -br addr
lo       UNKNOWN   127.0.0.1/8          ◄── "lo" is the machine talking to itself
eth0     UP        192.168.1.20/24      ◄── "eth0" is the network card
```

The `/24` at the end says how big the network is: the first three numbers are the network, and the last one is the machine. So `192.168.1.20` and `192.168.1.35` are neighbours.

[[my-ip]]

## Names instead of numbers

Nobody remembers numbers. **DNS** is the system that translates names into addresses, like the contacts in your phone. When you open `wikipedia.org`, your computer first asks for its address.

`getent hosts NAME` does that question and shows the answer.

[[target-ip]]

## Ports: which door?

One machine can offer many things at the same time: a website, mail, remote access. How does a packet know which program it is for?

By the **port**, a number from 1 to 65535. If the address is a building, the port is the number of the flat.

```
                       target
                 ┌──────────────────┐
  packet to      │  :22   SSH       │  remote access
  target:80 ───► │  :80   website   │ ◄── it goes here
                 │  :5000 weather   │
                 └──────────────────┘
```

A program that waits at a port is **listening**, and we call it a **service**. Some numbers are customary: 22 for SSH (a remote terminal), 80 for websites, 443 for websites with encryption. They are a custom and not a law: any program can use any port.

In Java it is one line: `new ServerSocket(5000)` listens on port 5000.

## Talking by hand

`nc` (*netcat*) opens a connection to a port. What you type is sent, and what arrives is shown. It has no opinions: it only carries text.

```
nc   target   5000
│      │       └─ port
│      └───────── machine
└──────────────── the order
```

Press **Control+C** to leave.

[[talk]]

## TCP and UDP

There are two ways to send data to a port:

| | TCP | UDP |
|---|---|---|
| Like | a phone call | a postcard |
| First | both sides say hello | nothing, it is just sent |
| If something is lost | it is sent again | nobody notices |
| Used for | websites, SSH, mail | DNS, video calls, games |

The hello of TCP has three steps, and it is called the **three-way handshake**:

```
 attackbox                      target
     │ ──── SYN: can we talk? ───► │
     │ ◄─── SYN-ACK: yes ───────── │
     │ ──── ACK: let's go ───────► │
```

This matters for the next step. When the port is **closed**, the answer is a different one (`RST`: *nobody here*). So just by knocking, you know which doors have somebody behind them.

## Knocking on every door

`nmap` does exactly that: it knocks on many ports and tells you what answered. It is the first thing in almost every security test.

```
hacker@attackbox:~$ nmap example
PORT     STATE  SERVICE
22/tcp   open   ssh
80/tcp   open   http
```

| State | It means |
|---|---|
| `open` | a program is listening |
| `closed` | the machine answers, but nobody listens there |
| `filtered` | no answer: something, probably a firewall, is in the way |

The *SERVICE* column is only a guess by the number. To ask the program itself, use `-sV` (*service version*).

> **Remember the first room.** Scanning machines that are not yours, without permission, can get you into trouble. Here everything is yours.

[[ports]]

[[version]]

## What the scan did not say

With no options, `nmap` tries the 1000 most common ports. There are 65535. The rest are not mentioned as open or closed: they were **not tried**.

`-p` chooses the ports: `-p 22`, `-p 1-100`, or `-p-` for all of them.

This is a general lesson for the whole course: always know what your tool did **not** look at.

[[hidden-port]]

[[hidden]]

[[why-hidden]]

## Now you are the administrator

A second tab has opened: **root@target**. You are inside the other machine, and it is your job to repair it.

From the inside you do not need to knock. `ss` asks the system who is listening:

```
ss  -ltnp
     │││└─ p: which program
     ││└── n: show numbers
     │└─── t: only TCP
     └──── l: only the ones that are listening
```

```
State   Local Address:Port   Process
LISTEN        *:5000         users:(("java",pid=52,fd=7))
```

Here all the services are Java programs, so the name does not help much. Ask for the full command with the PID that you have seen:

```
root@target:~# ps -p 52 -o args
```

The services of this machine are controlled with `station`:

| You type | It does |
|---|---|
| `station list` | shows all the services |
| `station stop NAME` | stops it now |
| `station disable NAME` | stops it, and it does not start again |

On most Linux servers the same job is done with `systemctl`, and with the same words: `systemctl disable --now NAME`.

[[close]]

The best protection for a service that nobody needs is that it does not exist. This idea has a name, **reducing the attack surface**, and you will use it all the time.

## What you can do now

You can find out what a machine offers, talk to it by hand, and close what should not be there.

Write your five lines in the notebook. Next in this trial comes **How the Web Talks**: what travels through port 80.
