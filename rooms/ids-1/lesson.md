## A wall and a guard

```
             FIREWALL                       IDS
          who may come in?        what are they doing in here?
 ─── x ──►│
 ─── ✓ ──►│ ──────────────────────►  👁  ──────►  website
 ─── x ──►│                        "that one is looking for /admin"
```

- A **firewall** looks at the envelope: from where, to where, to which port. It is quick, and it does not read the letter.
- An **IDS** (*Intrusion Detection System*) reads the letter and compares it with a list of known tricks. It does not stop anything: it warns.

You need both. This room has three machines, and a tab of the terminal for each one:

| Tab | Who you are |
|---|---|
| `root@target` | the owner of the server. Here you build |
| `office@office` | a colleague in the office, `10.13.37.20` |
| `hacker@attackbox` | anybody outside |

Press **Start machine**.

## Before the wall

Look at what anybody can see from outside. Open the tab `hacker@attackbox`:

```
hacker@attackbox:~$ nmap target
```

Four open doors: the shop (80), the logins (22), a panel with the stock (9000) and a **database** (5432), which should never be seen from outside.

In **Talking to Machines** you closed a door by turning off the program. Here you cannot: the shop needs its database. The door has to stay open for the machine itself, and closed for the rest.

## How a firewall reads

It reads its rules from top to bottom. **The first one that fits decides.** If none of them fits, the **policy** decides:

```
 packet ──► rule 1? ──no──► rule 2? ──no──► rule 3? ──no──► policy
              │yes            │yes            │yes
            accept          accept          accept
```

The policy is one word: `accept` lets the packet in, and `drop` throws it away without an answer.

[[default]]

## Build the wall

On modern Linux the firewall is called **nftables**. In the tab `root@target`, open its file:

```
root@target:~# nano /etc/nftables.conf
```

You only change two things. The rest of the file says that this list of rules, called a **chain**, is for the packets that come in.

1. The policy. Now it says `policy accept;`, and it can also be `policy drop;`
2. The rules: one on each line, where it says *write your rules here*.

| Rule | It lets in |
|---|---|
| `iif "lo" accept` | what the machine says to itself (already there) |
| `ct state established,related accept` | answers to conversations that are already open (already there) |
| `tcp dport 443 accept` | anybody who goes to port 443 |
| `tcp dport { 25, 110 } accept` | anybody who goes to one of these ports |
| `ip saddr 192.0.2.7 tcp dport 443 accept` | only if it comes **from** that address |

Save it, load it, and look at the result:

```
root@target:~# nft -f /etc/nftables.conf
root@target:~# nft list table inet wall
```

> On a server that is far away, a mistake here can leave **you** outside. People keep a second terminal open for that reason. In this lab, you only need to press **Reset**.

[[wall]]

## Look at it from the two sides

With the wall up, the colleague in the office can still open the panel. Anybody else waits for an answer that never comes (press Control+C):

```
office@office:~$ curl http://target:9000/
hacker@attackbox:~$ curl http://target:9000/
```

Now scan again:

```
hacker@attackbox:~$ nmap target
```

Read the line *Not shown*. Before, the other ports were *closed*: the machine said no. Now they are *filtered*: your firewall does not even say no. It stays silent.

## The guard

Port 80 is open for everybody, and that includes the attackers. Somebody has to look at what goes in through there.

**Suricata** and **Snort** are the two best-known free IDS. Snort is older, and the rules of both are written almost in the same way. This is one for Suricata, in a single line:

```
alert http $EXTERNAL_NET any -> $HOME_NET any (msg:"…"; http.user_agent; content:"nikto"; nocase; sid:1000001; rev:1;)
└─┬─┘ └┬─┘ └────────┬────────┘  └─────┬─────┘  └──┬───┘ └──────┬───────┘ └──────┬──────┘ └─┬──┘  └────┬────┘
 warn  web    from outside         to us      the message   in this part   this text   capitals  its number
                                                                                       or not    and version
```

- `$HOME_NET` is your house: every address that starts with `10.` is in it.
- `$EXTERNAL_NET` is everything else.
- `any` means any port.
- **Nikto** is a well-known program that looks for flaws in websites. It says its own name in the `User-Agent`, the header that you changed in **Between Browser and Server**.

## Try the rule

The folder `~/ids` of `target` has a capture of the traffic of this morning. In it, the shop is `10.20.0.10`, and the computers of the office also start with `10.20.0.`

```
root@target:~# cd ~/ids
root@target:~/ids# ls
```

`ids-try RULES CAPTURE` is a small program of this lab: it runs Suricata over a capture and prints the alerts. Each one looks like this, with *address:port* on both sides of the arrow:

```
12/23/2026-08:06:40.012000  [1:1000001:1] A web scanner is visiting us  {TCP} 192.0.2.9:41200 -> 10.20.0.10:80
                                          └────── the message ───────┘        └ from             └ to
```

[[scout]]

## Your own rule

A rule can look at other parts of the request:

| Part | What it is |
|---|---|
| `http.uri` | the page, such as `/lamps` |
| `http.user_agent` | the program that the visitor says they use |
| `http.method` | `GET`, `POST`… |

After `content:"…";` you can add one of these:

| Word | It means |
|---|---|
| `nocase;` | capital letters do not matter |
| `startswith;` | the text has to be at the beginning |

Do not start from zero. Copy the example, and change the copy with `nano`. Your own rules use numbers (`sid`) from 1000000 on, a different one for each rule.

[[admin]]

This is what **Snort** writes when a rule jumps, in one line:

```
10/05-03:12:41.10 [**] [1:1000004:2] SSH from outside [**] [Priority: 2] {TCP} 203.0.113.9:51514 -> 10.0.0.5:22
```

The three numbers are who made it, **which rule** it is (the `sid`), and its version. From 1,000,000 on, the rule is written by you, and not downloaded. Then, the message, how urgent it is, and who talked with whom.

## What the guard cannot see

The rule reads the letter. So, what happens when the letter is closed?

[[blind]]

There is a brother of the IDS that does not only warn: it also cuts.

[[ips]]

## Where does the guard stand?

Until now, the guard was in the network. There is another place, inside each computer:

```
                            a copy
                              ┌──────► NIDS          reads the copy, and warns
                              │
 internet ──► firewall ──► NIPS ──────► server       in the middle of the road: it can cut
                          (inline)      └─ HIDS or HIPS: lives inside
```

The first letter says where it is: **N** of *network*, **H** of *host*, one computer. The third one says what it does: **D** detects, **P** prevents.

| | Where | What it sees | What it does |
|---|---|---|---|
| **NIDS** | next to the road. It receives a copy, called a **mirror** | the packets of everybody, but not what is encrypted | warns. If it breaks, the shop goes on selling |
| **NIPS** | **inline**: everything goes through it | the same | cuts. If it makes a mistake, a customer pays for it |
| **HIDS** | inside one computer | its files, its logs, its logins: also what came encrypted, because here it is open | warns |
| **HIPS** | inside one computer | the same, and what each program tries to do | stops it in that instant, with a rule |

Suricata can be the first or the second: it depends on where you put it. The list of hashes of **Locking Down Linux** is a small HIDS: something inside the computer that says *this file has changed*.

A HIPS and an **EDR** (*Endpoint Detection and Response*) are easy to mix up, because both live inside and both can stop a program. The HIPS decides now, with its rules, and forgets. The EDR also **writes down** what all the programs do and sends it to one place. So on Friday you can ask about Tuesday, and cut a computer off from far away. Today most EDRs do the work of the HIPS too.

[[guards]]

## What you can do now

You can write a firewall that starts closed and opens only what is needed, and a rule for an IDS. And you know what each one does not see, and where to put it.

Write your five lines in the notebook. Next comes **Hook, Line and Sinker**: the attack that no firewall stops, because somebody opens the door from the inside.
