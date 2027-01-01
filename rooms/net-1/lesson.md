## Two machines

Until now you were inside the machine. In real life you almost never start there. You start at **your** computer, and the machine you care about is somewhere else in the network.

In this room the terminal opens on the **attackbox**: a Linux machine with the tools that security testers use. The other machine is the **target**.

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

The command `ip -br addr` (`-br` is *brief*) shows the addresses of the machine where you type it. It answers something like this:

```
lo          UNKNOWN   127.0.0.1/8        ◄── "lo" is the machine talking to itself
eth0@if12   UP        192.168.1.20/24    ◄── "eth0" is the network card
```

`UNKNOWN` is normal for `lo`, and you can ignore what comes after the `@`.

The `/24` at the end says how big the network is: the first three numbers are the network, and the last one is the machine. So `192.168.1.20` and `192.168.1.35` are neighbours.

That number changes the size. Each step up cuts the network in half:

| Ending | Addresses | The blocks begin at |
|---|---|---|
| `/24` | 256 | `.0` |
| `/25` | 128 | `.0`, `.128` |
| `/26` | 64 | `.0`, `.64`, `.128`, `.192` |
| `/27` | 32 | `.0`, `.32`, `.64`, `.96`… |
| `/28` | 16 | `.0`, `.16`, `.32`, `.48`… |

So `192.168.1.32/27` goes from `.32` to `.63`. Machines do not use the first address, which names the network, or the last one, which speaks to all of them. The address `.64` is in the next block, and it may belong to somebody else.

[[my-ip]]

## Names instead of numbers

Nobody remembers numbers. **DNS** is the system that translates names into addresses, like the contacts in your phone. When you open `wikipedia.org`, your computer first asks for its address.

`getent hosts NAME` asks that question and shows the answer. Try it with the name of your own machine:

```run
getent hosts attackbox
```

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

A program that waits at a port is **listening**, and we call it a **service**. Some numbers are a custom: 22 for SSH (a remote terminal), 80 for websites, 443 for websites with a padlock in the browser. But any program can use any port.

In Java it is one line: `new ServerSocket(5000)` listens on port 5000.

## Talking by hand

`nc` (*netcat*) opens a connection to a port. What you type is sent, and what arrives is shown. It only carries text.

```
nc   example   7000
│       │       └─ port
│       └───────── machine
└───────────────── the command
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

When nobody is listening on the port, the port is **closed** and the answer is a different one: `RST`, *nobody here*. So just by knocking, you know which doors have somebody behind them.

## Knocking on every door

`nmap` does exactly that: it knocks on many ports and tells you what answered. It is the first thing in almost every security test.

You write `nmap` and the name of the machine. With an invented machine called `example`, you would see this:

```
Not shown: 998 closed tcp ports      ◄── 998 doors with nobody behind
PORT     STATE  SERVICE
22/tcp   open   ssh
80/tcp   open   http
```

| State | It means |
|---|---|
| `open` | a program is listening |
| `closed` | the machine answers, but nobody listens there |
| `filtered` | there is no answer: something is in the way, probably a firewall |

A **firewall** is a filter that decides which packets may pass.

With UDP there is no hello, so silence is harder to read. A closed port usually sends back an error. An open one may say nothing. When no answer comes, `nmap` writes `open|filtered`: perhaps a program is there, or perhaps a firewall threw the packet away.

> **Remember the first room.** Scanning machines that are not yours, without permission, can get you into trouble. Here everything is yours.

[[ports]]

## Who is behind the door?

The *SERVICE* column is only a guess: `nmap` writes what usually lives at that number. To know which program it really is, ask the program.

- Many programs say who they are as soon as you connect with `nc`.
- `nmap -sV` (*service version*) asks them for you. `-p 80` chooses the port. Without it, `nmap` asks all the open ones, and that takes longer.

```
nmap -sV -p 80 example

PORT    STATE  SERVICE  VERSION
80/tcp  open   http     nginx 1.22.1    ◄── the program is nginx, and its version is 1.22.1
```

When `nmap` does not know a program, it prints a long block of strange text. It is not an error, and you can ignore it.

[[version]]

## What the scan did not say

With no options, `nmap` tries the 1000 most common ports. There are 65535. It says nothing about the others, because it has **not tried** them.

| You type | It tries |
|---|---|
| `nmap -p 22 example` | only port 22 |
| `nmap -p 1-100 example` | from 1 to 100 |
| `nmap -p- example` | all of them |

This is a general lesson for the whole course: always know what your tool did **not** look at.

[[hidden-port]]

[[hidden]]

[[why-hidden]]

## Now you are the administrator

A second tab has opened: **root@target**. You are inside the other machine, as `root`, and it is your job to repair it. The prompt of root ends in `#` instead of `$`.

From the inside you do not need to knock. `ss` asks the system who is listening:

```
ss  -ltnp
     │││└─ p: which program
     ││└── n: show numbers
     │└─── t: only TCP
     └──── l: only the ones that are listening
```

Look at two things in each line of its answer, the port and the PID (the number of the process, from **Who Can Do What**):

```
LISTEN   *:5000   users:(("java",pid=52,fd=7))
            │                         └─ the PID
            └─ the port
```

There are more columns, and you do not need them. Ignore the line with `127.0.0.11` too: it is the DNS of the lab, and other machines cannot reach it.

## Which service is that?

Almost all the services here are Java programs, so the name `java` does not help much. `ps` can show the full command of one process:

```
ps -p 52 -o args
    │       └─ show the full command
    └───────── only the process with PID 52
```

For the weather service it says this. The last two words are the service and its port:

```
java -Xmx32m -cp /opt/station Station weather 5000
```

## Closing a door for ever

The services of this machine are controlled with `station`:

| You type | It does |
|---|---|
| `station list` | shows all the services |
| `station stop NAME` | stops it now, but the machine starts it again |
| `station disable NAME` | stops it, and it does not start again |
| `station enable NAME` | undoes `disable`, in case you closed the wrong one |

On most Linux servers the same job is done with `systemctl`, and with the same words: `systemctl disable --now NAME`.

[[close]]

The best protection for a service that nobody needs is that it does not exist. This idea has a name, **reducing the attack surface**, and you will use it all the time.

## What you can do now

You can find out what a machine offers, talk to it by hand, and close what should not be there.

Write your five lines in the notebook. Next comes **Watching the Wire**: you will see with your own eyes the packets that you have just sent.
