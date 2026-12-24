## Everything is in here

In **Watching the Wire** you listened to live traffic. Real investigations usually work with a **capture**: a file with every packet of a while, which you can look at as many times as you want.

This one has fifty minutes from an office, on the morning of 23 December. The network looks like this:

```
 computers of the office            servers of the office
   10.20.0.x     ────────┬────────    10.20.0.x
                         │            10.20.0.2  (DNS)
                      router
                         │
                      internet
```

Press **Start machine**.

```
cd ~/capture
ls -l
```

## A tool with fields

`tcpdump` prints packets. **Wireshark** also understands what is inside them, and `tshark` is Wireshark without windows. (You can install Wireshark on your Mac and open captures there. Everything that you learn here works the same.)

```
tshark  -r capture.pcap   -Y http.request   -T fields  -e ip.src -e http.host
         │                 │                 │          └ …these ones
         │                 │                 └─────────── print only some fields
         │                 └───────────────────────────── filter: only web requests
         └─────────────────────────────────────────────── read this file
```

| Field | What it has |
|---|---|
| `ip.src`, `ip.dst` | who sends, who receives |
| `tcp.srcport`, `tcp.dstport` | the ports |
| `http.host`, `http.request.uri` | the site and the page |
| `dns.qry.name` | the name that somebody asks for |
| `frame.time_relative` | seconds from the beginning |

In the filters you can use `==`, `&&` (and), `||` (or), `!` (not) and `contains`. It is the same as in Java, and the whole filter goes between single quotes.

Start with a general view. Who talks to whom, and how much?

```
tshark -r capture.pcap -q -z conv,ip | head -20
```

It is a lot. You need a thread to pull.

## The first thread

Requests to websites are a good place to start, because people can read them.

[[file]]

[[victim]]

Without HTTPS, the file itself is in the capture, cut into pieces. `tshark` can put them together:

```
tshark -r capture.pcap -q --export-objects http,out
```

(It saves the files in the folder `out`. Do not open what you take out of an investigation.)

[[hash]]

## Moving inside

An attacker rarely wants the first computer that they get. They use it to look around. This is called **lateral movement**, and firewalls that only look at the door to the internet do not see it.

Remember the three possible beginnings:

```
 SYN ──►  ◄── SYN, ACK     open
 SYN ──►  ◄── RST          closed
 SYN ──►      (nothing)    filtered
```

In a filter, each flag is a field: `tcp.flags.syn==1 && tcp.flags.ack==0`.

[[scanned]]

[[open]]

`tshark` knows that port 80 is web. For another port, sometimes you have to tell it, with `-d` (*decode as*):

```
tshark -r capture.pcap  -d tcp.port==9999,http  -Y http …
```

[[password]]

## The way out

What would you do to take a list out of a company that looks at all its web traffic? Attackers use the roads that nobody looks at.

[[domain]]

**Hexadecimal** is one more way of writing bytes: `48` is `H`, `69` is `i`. `xxd -r -p` goes back from hexadecimal to the normal text:

```
echo "4869" | xxd -r -p        →  Hi
```

[[secret]]

[[story]]

## What you can do now

You can open a capture that you have never seen, find a thread, and follow it until you know who, how and what they took.

Save the story in the notebook: it is a complete investigation. And write your five lines.
