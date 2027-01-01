## Everything is in here

You can listen to live traffic. But real investigations usually work with a **capture**: a file with every packet of a while, which you can look at as many times as you want.

This one has fifty minutes from an office, on the morning of 23 December. The network looks like this:

```
 computers of the office            servers of the office
   10.20.0.x     ────────┬────────    10.20.0.x
                         │            10.20.0.2  (DNS)
                      router   (the box that joins the office to the internet)
                         │
                      internet
```

Press **Start machine**, and go to the folder of the capture:

```run
cd ~/capture
ls -l
```

## A tool with fields

`tcpdump` prints packets. **Wireshark** also understands what is inside them, and `tshark` is Wireshark without windows:

```
tshark  -r capture.pcap   -Y http.request   -T fields  -e ip.src  -e http.host
         │                 │                 │          └ …these ones
         │                 │                 └─────────── print only some fields
         │                 └───────────────────────────── filter: only web requests
         └─────────────────────────────────────────────── read this file
```

Try it:

```run
tshark -r capture.pcap -Y http.request -T fields -e ip.src -e http.host | head
```

These are the fields that you will use:

| Field | What it has |
|---|---|
| `ip.src`, `ip.dst` | who sends, who receives |
| `tcp.srcport`, `tcp.dstport` | the port that sends, the port that receives |
| `http.host`, `http.request.uri` | the site, and the page that somebody asks for |
| `dns.qry.name` | the name that somebody asks the DNS for |
| `frame.time_relative` | seconds from the beginning of the capture |

## Filters

The filter after `-Y` always goes between single quotes when it has more than one word:

| Filter | It keeps |
|---|---|
| `http` or `dns` | the packets of that kind |
| `http.host` | the packets that have that field |
| `ip.src==10.20.0.7` | the ones where it has that value |
| `dns.qry.name contains "shop"` | the ones where it has that text inside. Text goes in double quotes |

You join them with `&&` (and), `||` (or) and `!` (not), as in Java.

Now a general view. `-z conv,ip` makes a table of who talks to whom, and `-q` (*quiet*) leaves out the list of packets:

```run
tshark -r capture.pcap -q -z conv,ip | head -20
```

It is a lot. You need a thread to pull: one strange thing that takes you to the next one.

## The first thread

Requests to websites are a good place to start, because people can read them. Programs for Windows have names that end in `.exe`.

[[file]]

[[victim]]

On a server there is often no Wireshark. There is `tcpdump`, and it reads the same files:

| Option | What it does |
|---|---|
| `-i eth0` | listens to that network card |
| `-r FILE` | reads a capture that already exists |
| `-w FILE` | keeps the packets in a file, for Wireshark |
| `-n` | does not change the numbers into names: quicker, and it asks nobody |
| `-c 20` | stops after 20 packets |

At the end goes the filter, with words of its own: `host 10.0.0.5 and port 80`. A line reads like this:

```
03:12:41.10 IP 10.0.0.9.51514 > 10.0.0.5.22: Flags [S], length 0       S: hello, may I come in?
03:12:41.10 IP 10.0.0.5.22 > 10.0.0.9.51514: Flags [S.], length 0      S.: yes (the full stop is ACK)
03:12:41.11 IP 10.0.0.5.23 > 10.0.0.9.51515: Flags [R.], length 0      R: no, closed
```

The last piece of each address is the port: `10.0.0.5.22` is the port 22 of `10.0.0.5`.

And if there is no line of answer, not even after asking twice? Probably a firewall threw the question away. `nmap` calls that door `filtered`.

Look at the shape of the questions too:

| What you see | What it is |
|---|---|
| one address asks **many doors of one** machine | somebody wants to know what that machine has |
| one address asks **the same door of many** machines | somebody looks for one service. It is a *horizontal* scan |

The number of the door says which service. **445** is **SMB**, the shared folders of Windows. **3389** is the remote desktop. An office computer uses 445 with the file server all day, but hardly ever with the other office computers. If it suddenly opens 445 on many of them, and also logs in to some, somebody is going from machine to machine: **lateral movement**.

## Take the file out

The website did not use HTTPS, so the file itself is in the capture, cut into pieces. `tshark` can put the pieces together, and save every file of the web traffic in a folder. Here the folder is called `out`:

```run
tshark -r capture.pcap -q --export-objects http,out
ls out
```

Most of them are pages. **Do not open** what you take out of an investigation: calculate its hash, as you did in **Hashes, Keys and Certificates**.

[[hash]]

## Moving inside

An attacker rarely wants the first computer that they get. They use it to look around. This is called **lateral movement**, and a firewall that only looks at the door to the internet does not see it.

Remember the three possible beginnings from **Talking to Machines**:

```
 SYN ──►  ◄── SYN, ACK     open
 SYN ──►  ◄── RST          closed
 SYN ──►      (nothing)    filtered
```

SYN, ACK and RST are the *flags* of TCP. (They have nothing to do with the `FLAG{…}` of this lab.) In a filter, each one is a field, and it is `1` or `0`:

| Filter | It keeps |
|---|---|
| `tcp.flags.syn==1 && tcp.flags.ack==0` | the first step, the SYN |
| `tcp.flags.syn==1 && tcp.flags.ack==1` | the answer of an open port |

[[scanned]]

[[open]]

## A login in the capture

Some websites ask for a user and a password in a small window of the browser. This is called **basic authentication**. The browser sends both in a header, in Base64, and `tshark` decodes them for you:

| Field | What it has |
|---|---|
| `http.authbasic` | what somebody sent, as `user:password` |
| `http.response.code` | the answer of the server: `200` is right, `401` is a wrong password |

`tshark` knows that port 80 is web. For another port, you tell it with `-d` (*decode as*). With port 9999 it would be like this (`tcp.port` is the port of either side):

```
tshark -r capture.pcap -d tcp.port==9999,http -Y 'tcp.port==9999 && http'
```

[[password]]

## The way out

What would you do to take a list out of a company that looks at all its web traffic? Attackers use the roads that nobody looks at. One of them is the DNS.

```
 www.shop.example
     └────┬─────┘
   the domain: somebody owns it, writes anything on its left,
   and receives the questions about those names
```

A question to the DNS and its answer have the same name inside. `dns.flags.response==0` keeps only the questions, and `==1` only the answers.

[[domain]]

## Read what left

**Hexadecimal** is one more way of writing bytes, with two characters for each one: `48` is `H`, `69` is `i`. `xxd -r -p` goes back to the normal text:

```run
echo "4869" | xxd -r -p
```

It prints `Hi`. If you give it many lines, it reads them as one single text.

To keep only what is before the first dot of each name, use `cut -d. -f1`, from **Make the Shell Work for You**.

[[secret]]

## Tell the story

You have a thread from the beginning to the end. `frame.time_relative` tells you when each step happened: divide it by 60, and you have the minutes.

[[story]]

## Two that agree on an old language

One more trick, from another day. In **Hashes, Keys and Certificates** the two sides of a TLS conversation agree on a key. Before that, they agree on something simpler: **which version do we speak?**

```
 the client says    I can speak TLS 1.3 and 1.2          (its name is Client Hello)
 the server says    then, 1.3                            (Server Hello)
```

Those first packets are not encrypted yet. So you can read them in a capture, and somebody in the middle can throw them away. After two tries without an answer, some old programs think *perhaps the server is very old*, and they offer an old version. The old versions have known holes, and that is what the attacker wanted. It is a **downgrade** attack.

TLS 1.0 and 1.1 have been forbidden by their own standard since March 2021. But many machines still speak them, *just in case*. The *just in case* is the hole.

This is the record of the VPN of the office (the closed tunnel for whoever works from home, and for the scale of the warehouse; this one speaks TLS). `-` means that no answer arrived:

```
 time      computer   offers      answer
 09:02:11  pc-14      1.3 1.2     1.3
 09:05:40  pc-22      1.3 1.2     -
 09:05:41  pc-22      1.3 1.2     -
 09:05:43  pc-22      1.0         1.0
 09:11:02  scale-1    1.0         1.0
 09:20:37  pc-31      1.2         1.2
 09:31:15  pc-08      1.3 1.2     -
 09:31:18  pc-08      1.3 1.2     1.3
```

An old version alone proves nothing: there are old machines. The sign is this: **both could speak a new one, and they ended up with an old one**.

[[older]]

## What you can do now

You can open a capture that you have never seen, find a thread, and follow it until you know who, how and what they took.

Save the story in the notebook: it is a complete investigation. And write your five lines. Next comes **Tripwires**: how to close those doors, and who watches the ones that stay open.
