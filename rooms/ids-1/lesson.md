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

You need both. This room has three machines, and you have a terminal on each one:

| Tab | Who you are |
|---|---|
| `root@target` | the owner of the server. Here you build |
| `office@office` | a colleague in the office, `10.13.37.20` |
| `hacker@attackbox` | anybody outside |

Press **Start machine**.

## Before the wall

Look at what anybody can see from outside. In the tab of the attackbox:

```
nmap target
```

Four open doors. One is the shop. The other three are for logging in, for the stock panel, and a **database**, which should never be seen from outside.

In **Talking to Machines** you closed a door by turning off the program. Here you cannot: the shop needs its database. The door has to stay open for the machine itself, and closed for the rest.

## How a firewall reads

It reads the rules from top to bottom. **The first one that fits decides.** If none of them fits, the *policy* decides:

```
 packet ──► rule 1? ──no──► rule 2? ──no──► rule 3? ──no──► policy
              │yes            │yes            │yes
            accept          accept          accept
```

[[default]]

On modern Linux the firewall is called **nftables**. Open its file in the tab `root@target`:

```
nano /etc/nftables.conf
```

| Piece | It means |
|---|---|
| `policy accept;` | what happens to the ones that no rule talks about |
| `iif "lo" accept` | `lo` is the machine talking to itself |
| `ct state established,related accept` | answers to conversations that are already open |
| `tcp dport 443 accept` | whoever goes to port 443, comes in |
| `tcp dport { 25, 110 } accept` | several ports at once |
| `ip saddr 192.0.2.7 tcp dport 443 accept` | only if it comes **from** that address |

After each change, load it and look at it:

```
nft -f /etc/nftables.conf
nft list ruleset
```

> On a server that is far away, a mistake here can leave **you** outside. People keep a second terminal open, and program an order that turns the firewall off after five minutes, in case something goes wrong. In this lab, you only need to restart the room.

[[wall]]

Look again from the attackbox with `nmap target`. Compare the word that it uses now with the one before: *filtered*. Your firewall does not even say no. It stays silent.

## The guard

Port 80 is open for everybody, and that includes the attackers. Somebody has to look at what goes in through there.

**Suricata** is one of the most used IDS. This is a rule:

```
alert http $EXTERNAL_NET any -> $HOME_NET any (msg:"…"; http.user_agent; content:"nikto"; nocase; sid:1000001; rev:1;)
└─┬─┘ └┬─┘ └────────┬────────┘  └─────┬─────┘  └──┬───┘ └──────┬───────┘ └──────┬──────┘ └─┬──┘  └────┬────┘
 warn  web    from outside         to us      the message   in this part   this text   capitals  its number
                                                                                       or not
```

`$HOME_NET` are the addresses that start with `10.`, among others: your house. `$EXTERNAL_NET` is everything else. Your own rules use numbers from 1000000 on.

In the folder `~/ids` of `target` you have a capture of this morning. `ids-try` runs Suricata over it and prints the alerts.

[[scout]]

The parts that you can look at:

| Part | What it is |
|---|---|
| `http.uri` | the address of the page, such as `/lamps` |
| `http.user_agent` | the program that the visitor says they use |
| `http.method` | `GET`, `POST`… |

After `content:"…";` you can add `nocase;` (capital letters do not matter) or `startswith;` (it has to be at the beginning).

[[admin]]

## What the guard cannot see

[[blind]]

[[ips]]

## What you can do now

You can write a firewall that starts closed and opens only what is needed, and a rule for an IDS. And you know what each one does not see.

Your home router has a firewall as well. Today would be a good day to look at which ports it has open. Write your five lines in the notebook.
