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
           │      │        │        └─ filter: only this
           │      │        └────────── stop after 10 packets
           │      └─────────────────── on this network card
           └────────────────────────── numbers, not names
```

Without `-c`, it goes on until you press Control+C.

This is one line, in pieces:

```
21:04:11.52  IP  10.13.37.7.40112 > 10.13.37.8.80:  Flags [S], … length 0
└───when──┘      └────from─────┘    └────to────┘    └what kind┘  └ content
                 address . port     address . port                 size
```

Be careful with the port: `tcpdump` puts it after the address with **another dot**. In `10.13.37.8.80`, the address is `10.13.37.8` and the port is 80.

[[who]]

## The letters of TCP

You already know the handshake. In a capture, each step has its letter:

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

`-A` prints the content of each packet as text. There will be odd characters: they are the parts that are not text. With plain HTTP, the rest can be read like a postcard.

[[password]]

Anybody on the way could have read it: someone in the same café, a hacked router, the provider. That is the reason for the padlock in your browser.

## Filters

A filter says which packets you want. You can join them:

| Filter | Shows |
|---|---|
| `port 80` | everything to or from port 80 |
| `host 10.13.37.20` | everything to or from that machine |
| `tcp` / `udp` | only that kind |
| `tcp and not port 80` | TCP, but not the website |

When a filter has several words, put it between single quotes.

[[closed]]

Why would a computer knock on a closed door again and again? Sometimes it is only a program with an old setting. Sometimes it is somebody looking for a way in. The packet does not tell you which one. It tells you **where to ask**.

[[udp]]

[[https]]

## Keeping the evidence

`tcpdump -w night.pcap` writes the packets to a file, and `tcpdump -r night.pcap` reads them again. You can also open that file with **Wireshark**, which shows the same with windows and colours. You will use it in the defence stage.

## What you can do now

You can listen to a network card, choose what you want to see and follow a conversation from the hello to the goodbye.

Write your five lines in the notebook.
