## The network never lies

A log says what a program **decided** to write. The network shows what really happened. That is why, when something is not clear, defenders end up looking at the packets.

In this room you are on the side of the machine that receives the traffic:

```
 ┌────────┐   ───── ? ─────►   ┌──────────────┐
 │ office │                    │ target (you) │
 └────────┘                    └──────────────┘
```

Press **Start machine**.

> You can do this because the machine is yours. Listening to other people's communications without permission is a crime in Spain (article 197 bis, second paragraph, of the Criminal Code). It does not matter that the Wi-Fi was open.

## Listening

`tcpdump` shows every packet that goes through a network card:

```
tcpdump   -n   -i eth0   -c 10   port 80
           │      │        │        └─ filter: only this. Without it, everything
           │      │        └────────── stop after 10 packets
           │      └─────────────────── on this network card
           └────────────────────────── numbers, not names
```

Without `-c`, it goes on until you press Control+C.

This is one line of its answer, in pieces:

```
21:04:11.52  IP  10.13.37.7.40112 > 10.13.37.8.80:  Flags [S], … length 0
└───when──┘      └────from─────┘    └────to────┘    └what kind┘  └ size of
                 address . port     address . port                 the content
```

Be careful with the port: `tcpdump` puts it after the address with **another dot**. In `10.13.37.8.80`, the address is `10.13.37.8` and the port is 80.

You will also see lines that begin with `ARP` or `ICMP`. They are short messages that machines use to find each other and to report problems. And some lines have strange words after the addresses, because `tcpdump` tries to explain the content and guesses wrong. You can ignore all that in this room.

[[who]]

## The letters of TCP

You know the handshake from **Talking to Machines**. In a capture, each step has its letter:

| You see | It means |
|---|---|
| `[S]` | SYN: *can we talk?* |
| `[S.]` | SYN-ACK: *yes* |
| `[.]` | ACK: *received* |
| `[P.]` | *here is data* |
| `[F.]` | *I have finished* |
| `[R.]` | RST: *there is nobody here*, or *stop now* |

The dot is always ACK. A whole conversation reads like this:

```
 office                     target
   │ ── [S]  ──────────────►  │
   │ ◄───────────── [S.] ──   │     hello
   │ ── [.]  ──────────────►  │
   │ ── [P.] request ──────►  │     data
   │ ◄──── response [P.] ──   │
   │ ── [F.] ──────────────►  │     goodbye
```

[[syn]]

## Looking inside

Browsers and websites talk in a language called **HTTP**, and it is plain text. When you fill in a form, your answers travel as `name=value`, with `&` between them:

```
colour=blue&size=4
```

`tcpdump` with `-A` prints the content of each packet as text. There will be odd characters: they are the parts that are not text. The rest can be read like a postcard.

If you send all that to `grep` with a pipe, keep the `-c`. Without it, the result can take minutes to appear.

[[password]]

## What the padlock hides

Anybody on the way could have read that password: someone in the same café, a hacked router, the internet company. That is the reason for the padlock in your browser.

The padlock means **HTTPS**: it is HTTP, but **encrypted**. To encrypt a text is to change it so that only the other end can read it.

The network still has to deliver each packet, like a postman with a letter. The postman does not open the letter, but must read the envelope.

[[https]]

## Filters

A filter says which packets you want. You can join them:

| Filter | Shows |
|---|---|
| `port 80` | everything to or from port 80 |
| `host 10.13.37.20` | everything to or from that machine |
| `tcp` / `udp` | only that kind |
| `tcp and not port 80` | TCP, but not the website |

It goes at the end of the command. When it has several words, put it between single quotes:

```run
tcpdump -n -i eth0 -c 10 'host 10.13.37.20 and port 80'
```

[[closed]]

Why would a computer knock on a closed door again and again? Sometimes it is only a program with an old setting. Sometimes it is somebody looking for a way in. The packet does not tell you which one. It tells you **where to ask**.

[[udp]]

## Keeping the evidence

`-w` writes the packets to a file, and `-r` reads them again. `/tmp` is a folder where every program may write:

```run
tcpdump -n -i eth0 -c 10 -w /tmp/night.pcap
tcpdump -n -r /tmp/night.pcap
```

You can also open such a file with **Wireshark**, which shows the same with windows and colours. You will meet it in the defence stage.

## What you can do now

You can listen to a network card, choose what you want to see and follow a conversation from the hello to the goodbye.

Write your five lines in the notebook. Next comes **How the Web Talks**: you will write those HTTP messages yourself.
