## The night the guard said nothing

In **Tripwires** you put a guard at the door. Last night it did not say a word. Is that good news?

A guard says nothing in two cases: *nothing happened*, or *it happened in a way that my rules do not look at*. From outside, both look the same.

Ada has recorded one hour of the network, at the router of Lantern. Everything that you will find in it went past the guard in silence:

```
 office  10.20.0.x ──┐
 shop    10.20.0.10 ─┼── [ router ] ───── internet
 DNS     10.20.0.2 ──┘       │
                             └── the recorder: office.pcap
```

Press **Start machine**:

```run
cd ~/bytes
ls -l
```

| File | What it is |
|---|---|
| `office.pcap` | the whole hour |
| `one.pcap` | one single packet, to learn to read it |
| `filter.txt` | what the recorder keeps every night. You will repair it |

The case is invented. The packets are real ones, with real headers.

## From above, before you go in

There are thousands of packets. Do not open the first one. When you arrive in a city, you look at the map first.

`-z io,phs` counts by **protocol**. It is a tree: what is further to the right travels inside what is above it:

```run
tshark -r office.pcap -q -z io,phs
```

Three questions to ask that tree, always:

1. Is there anything that I did not expect?
2. Is there a lot of something that should be little?
3. Which part can I not read?

Then, who talks to whom. In **The Attack in Packets** you used `conv,ip`. `conv,tcp` and `conv,udp` separate each **conversation**, with its ports. The biggest ones go first:

```run
tshark -r office.pcap -q -z conv,tcp | head -8
```

Read the arrows with care. The machine on the left is the first one of the line:

```
 10.20.0.31:49191  <->  192.0.2.140:443     936  1,353 kB     473  26 kB
 └── left ──────┘       └── right ────┘     └─── <- ─────┘    └── -> ──┘
                                            comes to the left  goes to the right
```

This one is somebody who watches a film: a lot comes in. When a lot goes **out**, it is worth a minute.

## The first envelope, byte by byte

Each packet carries two envelopes, one inside the other, and then the letter:

```
┌ IP: which machine ─────────────────────────┐
│ ┌ TCP: which port, which moment ─────────┐ │
│ │   the data                             │ │
│ └────────────────────────────────────────┘ │
└────────────────────────────────────────────┘
```

An envelope is called a **header**. With `-x`, `tcpdump` shows its bytes in hexadecimal: two characters for each byte. This is a packet of another day:

```
 4500 0034 1c46 4000 8006 ca2d 0a14 001f 0a14 000a
 │    │    │    │    │ │  │    └───┬───┘ └───┬───┘
 │    │    │    │    │ │  │      from        to
 │    │    │    │    │ │  └ a sum, to notice damage
 │    │    │    │    │ └ protocol: 06
 │    │    │    │    └ TTL: 80
 │    │    │    └ pieces: flags and place
 │    │    └ number of the packet
 │    └ total size
 └ version 4
```

That is the whole secret of the hexadecimal: every field has its place, and it is always the same one.

| Field | What it is for |
|---|---|
| **identification** | a number for each packet. The pieces of one packet share it |
| **flags and offset** | is it a piece? which part? `4000` means *do not cut me* |
| **TTL** | *time to live*: how many routers it may still cross |
| **protocol** | what is inside: `01` is ICMP, `06` is TCP, `11` is UDP |

From hexadecimal to a normal number, the shell does the sum. Put `0x` in front:

```run
echo $((0x80)) $((0x11))
```

## What the TTL gives away

Every router takes 1 from the TTL. At 0, the packet dies. Without that, a lost packet would go round for ever.

And each system starts with its own number:

| It starts at | It is probably |
|---|---|
| 64 | Linux, macOS, Android, iPhone |
| 128 | Windows |
| 255 | a router or other network equipment |

So, if a packet arrives with 52, it started at 64, and it has crossed 12 routers. Nobody asked it anything. It is a **hint** and not a proof: anybody can change that number on their own computer.

Now read the TTL of this one:

```run
tcpdump -n -r one.pcap -x
```

[[hops]]

## The second envelope

After the 20 bytes of IP comes TCP. It is the same packet of the other day:

```
 c350 01bb 1122 3344 0000 0000 8002 faf0 565d 0000 0204 05b4 …
 │    │    └───┬───┘ └───┬───┘ │ │  │    │         └─ options
 │    │    sequence     ack    │ │  │    └ a sum
 │    │                        │ │  └ window
 │    └ to port 443            │ └ flags: 02
 └ from port 50000             └ size of this header
```

| Field | What it is for |
|---|---|
| **sequence** | the place of these bytes in the conversation. With it, the other side puts them in order |
| **ack** | *I have received everything up to here* |
| **flags** | what kind of packet it is |
| **window** | how many bytes you may send me before I answer |
| **options** | small agreements of the first packet, such as the biggest piece that I accept |

The window and the options of the SYN change from one system to another. With the TTL, they are one more hint of what is at the other side.

The flags are one byte, and each flag has its number. When there are several, they are added:

| `01` | `02` | `04` | `08` | `10` | `20` |
|---|---|---|---|---|---|
| FIN | SYN | RST | PSH | ACK | URG |

So SYN with ACK is `12`, and FIN with ACK is `11`. FIN is the goodbye. PSH means *give this to the program now*, and URG means *urgent*. Almost nobody uses URG today.

## The shape of a scan

A normal conversation begins with SYN. A program that looks for open doors can do it in other ways, and the flags say which one:

| What arrives | Name of the scan | What an open door answers |
|---|---|---|
| SYN, and then RST when you answer | SYN scan | SYN, ACK |
| a complete hello, and goodbye | connect scan | SYN, ACK |
| no flag at all | NULL | **nothing** |
| only FIN | FIN | **nothing** |
| FIN, PSH and URG | Xmas: lit up like a tree | **nothing** |

The last three are packets that make no sense. Linux answers RST when the door is closed, and nothing when it is open. (Windows always answers RST, so there they tell nothing.)

Why would anybody do it? Because some old filters only looked for SYN. Today a firewall such as the one of **Tripwires** throws them away at every port that you have not opened. The machine of this capture had no firewall.

Count the flags of the whole hour:

```run
tshark -r office.pcap -Y tcp -T fields -e tcp.flags | sort | uniq -c | sort -n
```

`tshark` writes four characters, such as `0x0012`, and you only need the last two. In a filter, it is `tcp.flags==0x012`. One number of that list cannot be a normal conversation.

[[scan]]

A silence is an answer too. The statistics accept a filter, after one more comma. This one shows only the conversations of one address:

```
tshark -r office.pcap -q -z conv,tcp,ip.addr==192.0.2.9
```

[[open]]

## A letter cut in pieces

Most networks carry packets of 1500 bytes at most. A bigger one is cut into **fragments**, and the machine that receives them puts them together:

```
 one packet     [ IP | ports | aaaaaaaaaaaaaaaaaaaaaaaa ]

 piece 1        [ IP 7731, more | ports | aaaaaaaa ]
 piece 2        [ IP 7731, more | aaaaaaaa ]            ◄── no ports!
 piece 3        [ IP 7731, last | aaaaaaaa ]            ◄── no ports!
```

They have the same identification. Each one says where it goes, and if there are more behind it.

Two problems for a guard come from there:

- **Only the first piece has the ports.** A filter such as `port 53` lets the others go by without a word.
- **A word can be cut in two.** If a guard looks for `/admin` packet by packet, it sees `/ad` in one and `min` in the next. It never sees `/admin`.

A good IDS, such as Suricata, puts the pieces together before it looks. A simple filter does not. This one keeps the pieces that have more behind them:

```run
tshark -r office.pcap -Y 'ip.flags.mf==1' -T fields -e ip.src -e ip.len | sort | uniq -c
```

There are two addresses. One is our DNS, with honest answers that are too long. The other one cuts packets that were already small. Nobody needs that.

`tcpdump` with `grep` finds nothing. It looks at the packets one by one, and here the count is zero:

```run
tcpdump -n -r office.pcap -A | grep -c admin
```

`tshark` puts the pieces together before it reads the web request.

[[page]]

## The ping that weighs too much

**ICMP** is the protocol of the messages about the network itself. It has no ports. It has a **type**:

| Type | It says |
|---|---|
| 8 | *are you there?* It is a `ping` |
| 0 | *yes, here I am* |
| 3 | *I cannot get there* (destination unreachable) |
| 11 | *the TTL has arrived at 0* |

A ping also carries some bytes of filling, and the other side sends them back. Linux sends 56 and Windows sends 32, always the same boring ones. But the protocol lets you put there anything you like.

Many companies close everything and leave the ping open. So it is one more road to take something out, like the DNS of **The Attack in Packets**. Who sends pings, and of which size?

```run
tshark -r office.pcap -Y 'icmp.type==8' -T fields -e ip.src -e ip.len | sort | uniq -c
```

The 84 are normal: 56, and 28 of headers. The big ones are Ada, who was measuring the line, and her filling is the usual one. Size is where you start to look, and not the proof. The proof is what is inside: the field is `data.data`, in hexadecimal, and `xxd -r -p` reads it.

[[icmp]]

## Two languages for filters

You have been using two languages. They look alike, and they do different work:

| | Capture filter (**BPF**) | Display filter |
|---|---|---|
| Who uses it | `tcpdump`, and the recorder | `tshark -Y`, and the bar of Wireshark |
| When | **before** saving | **after**, over what was saved |
| What it understands | the first bytes: addresses, ports, flags | everything: pages, names, certificates |
| If you make a mistake | the packet **is lost for ever** | you write it again |

The ten that you will use most, in both:

| What you want | Capture | Display |
|---|---|---|
| one machine | `host 10.20.0.7` | `ip.addr==10.20.0.7` |
| only what it sends | `src host 10.20.0.7` | `ip.src==10.20.0.7` |
| a whole network | `net 10.20.0.0/24` | `ip.addr==10.20.0.0/24` |
| a port, TCP and UDP | `port 53` | `tcp.port==53 \|\| udp.port==53` |
| several ports in a row | `portrange 1-1024` | `tcp.port<=1024 \|\| udp.port<=1024` |
| ping, and its family | `icmp` | `icmp` |
| the first step of a hello | `tcp[tcpflags] == tcp-syn` | `tcp.flags==0x002` |
| closed doors | `tcp[tcpflags] & tcp-rst != 0` | `tcp.flags.reset==1` |
| the second piece and the next ones | `ip[6:2] & 0x1fff != 0` | `ip.frag_offset>0` |
| the name of a site | it cannot | `tls.handshake.extensions_server_name` |

`ip[6:2]` looks strange, and you have already read it with your eyes. It means *from byte 6 of the IP header, take 2*: the place of the pieces. `0x1fff` takes away the flags, and leaves only the place. If it is not 0, this is not the first piece.

## Encrypted is not invisible

With HTTPS you cannot read the page. Before they begin to encrypt, however, the two sides have to agree on how. That talk is **TLS**, and part of it is in the open:

```
 browser                                    site
   │ ── ClientHello ─────────────────────►   │   the name of the site (SNI),
   │                                         │   and what this browser can do
   │ ◄───────────────────── ServerHello ──   │   what they will use
   │ ◄─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ certificate ─    │   TLS 1.2: open.  TLS 1.3: closed
   │ ◄═══════ from here on, noise ═══════►   │
```

**SNI** (*Server Name Indication*) is there for a good reason: one machine can keep a hundred sites, and it has to know whose certificate to show.

```run
tshark -r office.pcap -Y 'tls.handshake.type==1' -T fields -e ip.src -e tls.handshake.extensions_server_name | sort | uniq -c | sort -n | tail
```

| What | Is it seen? |
|---|---|
| the two addresses, and the ports | always |
| when, how long, how many bytes each way | always |
| the name of the site (SNI) | almost always |
| the version of TLS | yes |
| the certificate | in TLS 1.2 yes, in TLS 1.3 no |
| the page, the password, the text | no |

Some hellos come without a name. A browser always writes it, so these come from other programs. Two filters help you there:

| Filter or field | What it is |
|---|---|
| `tls.handshake.type==1` | the ClientHello |
| `tls.handshake.type==11` | the certificate |
| `x509ce.dNSName` | field: the site that the certificate is for |

A `!` in front of a field means *the ones that do not have it*.

[[cert]]

## The accent of a program

A ClientHello says which ciphers the program knows, and in which order. Each program has its own way of saying it, like an accent. **JA3** makes a hash of all that:

```run
tshark -r office.pcap -Y 'tcp && tls.handshake.type==1' -T fields -e tls.handshake.ja3 | sort | uniq -c
```

A few accents for a whole office. An accent that only one computer has deserves a look.

Its limits are big ones:

- Thousands of good programs share the same accent, because they share the same library.
- Somebody who wants to can imitate the accent of a browser.
- Since 2023, Chrome changes the order of a part of its hello each time. So its JA3 changes too.

**JA4** is the newer version: it puts the list in order first, so that trick does not matter. Both say *it looks like*, and never *it is*.

And the name itself is closing. **Encrypted Client Hello** (ECH, a standard since March 2026) encrypts the real hello inside another one, which only says the name of a big provider. The addresses, the sizes and the times stay. And if the DNS question before it was not encrypted, the name was already there.

There is an older way of closing the envelope. A **VPN** puts everything that a computer sends inside one encrypted conversation with one machine, and that machine passes it on. Whoever is near you sees only that conversation. Whoever runs the VPN sees the rest.

## The web that does not use TCP

The web of today speaks in three ways:

| | It travels over | How you recognise it |
|---|---|---|
| HTTP/1.1 | TCP, 80 or 443 | text, when it is not encrypted |
| HTTP/2 | TLS over TCP 443 | the hello offers `h2` |
| HTTP/3 | **QUIC**, over **UDP** 443 | `udp port 443`, and it offers `h3` |

**QUIC** does in UDP the work of TCP and of TLS at the same time. It is quicker, and today your browser uses it every day without telling you.

Think what that does to your rules. *Block TCP 443*: it goes out by UDP. *Alert on `http`*: Suricata treats QUIC as a different protocol. *Record TCP*: there is nothing in the recording. Many companies close UDP 443 at the door for that reason, and browsers go back to TCP by themselves.

One gift is left. The first packet of QUIC is encrypted with a key that anybody can work out, because it is made with a number that travels in the same packet. So `tshark` opens it, and the SNI is there too:

```run
tshark -r office.pcap -Y 'quic && tls.handshake.type==1' -T fields -e ip.src -e ip.dst -e tls.handshake.extensions_alpn_str | head -4
```

Now, back to the map of the beginning. You have looked at the big conversations of TCP. Which one was missing?

[[quic]]

## A recorder that forgets

This is what Ada's recorder keeps every night:

```run
cat filter.txt
```

In 2015 it was enough. You now know four things that it never saw. This is what it **should** keep:

| Keep | Why |
|---|---|
| ports 80 and 443, by TCP **and** by UDP | the web of today |
| port 53, by UDP **and** by TCP | long answers of the DNS go by TCP |
| ICMP | you have just seen why |
| every piece that is not the first one | they have no ports |

And nothing else. The backups (port 873) and the printers (port 9100) would fill the disk in a night, and then it would keep nothing.

`tcpdump -F FILE` reads the filter from a file. Join the parts with `or`, all in one line, and without quotes. To try it, count what comes out:

```run
tcpdump -n -r office.pcap -F filter.txt | wc -l
```

[[filter]]

## The same thing, in a window

**Wireshark** is `tshark` with windows. Install it on your own computer from [wireshark.org](https://www.wireshark.org/download.html). To take the capture out of the lab, open a terminal **of your own computer**, with the machine of this room switched on:

```
docker cp cyberlab-target:/home/student/bytes/office.pcap .
```

The dot at the end means *into this folder*. Open the file, and you will see three parts:

```
┌ the bar: the same display filters ───────┐
├ the list of packets ─────────────────────┤
├ the envelopes of one packet, as a tree ──┤
├ its bytes in hexadecimal ────────────────┤
└──────────────────────────────────────────┘
```

Press a field of the tree, and its bytes light up below. It is the drawing of this room, alive.

| Where | What you get |
|---|---|
| *Statistics → Protocol Hierarchy* | `io,phs` |
| *Statistics → Conversations* | `conv,tcp`, and you can sort by any column |
| right button → *Follow → TCP Stream* | the whole conversation, as text |
| right button on a field → *Apply as Filter* | the filter writes itself. It is how you learn their names |

You can open these captures without fear: there is no program in them. In real life, open a capture only in a machine kept for that.

[[leo]]

## What you can do now

You can read a header with your eyes, and say from far away what is at the other side. You know why a guard may be silent: the pieces, the ping, UDP 443. And you know what remains in sight when everything is encrypted.

Write your five lines in the notebook. This hour weighed six megabytes. A year would not fit in the building. In the next room somebody listens to everything and writes only one line for each conversation: **The Guard That Takes Notes**.
