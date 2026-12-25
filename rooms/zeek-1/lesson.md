## A year does not fit in the building

The hour that you read in **Every Byte Counts** weighed six megabytes. A company keeps its records for months, because attackers are often found months later. With packets that is impossible.

And the guard of **Tripwires** has the opposite problem. It only writes when a rule rings. Of all the rest, there is not a word. When somebody asks *did anybody else talk to that address in October?*, it does not know.

There is something in the middle:

```
 the packets     everything                 days      a film of the street
 ZEEK            one line for each          months    a diary: who came,
                 conversation                         when, how long, with what
 the alarms      only what a rule knows     years     a shout
```

**Zeek** is a guard that does not shout. It sits in a corner, listens to everything, and takes notes. It does not decide if something is bad. That is your work, and now you have where to look.

Press **Start machine**.

## Put it to write

Zeek can listen to a network card, or read a capture. Here is one small hour, and Zeek itself, the real one:

```run
cd ~/zeek/live
zeek -r hour.pcap
ls
```

It says nothing, and leaves several files. Each one is a **log** about one thing. Look at the most important one:

```run
head conn.log
```

The lines that begin with `#` explain the file. `#fields` has the names of the columns, and there are many. To choose some of them there is `zeek-cut`:

```run
cat conn.log | zeek-cut id.orig_h id.resp_h id.resp_p service | sort | uniq -c | sort -nr | head
```

They come out in the order in which you ask for them. With `-u`, the time can be read by people, in UTC:

```run
cat conn.log | zeek-cut -u ts id.orig_h service | head -3
```

## Where does the guard sit?

Zeek only sees what passes in front of it. There are two ways to give it a copy of the traffic. A **SPAN** port is a switch that repeats what it carries: free, but when there is too much work it leaves packets out. A **TAP** is a box in the cable that copies everything: it costs money, and it does not forget.

More important is **where**:

```
 pc ─┐
 pc ─┼─ [ switch ] ──A── [ router, NAT ] ──B── internet
 srv ┘      │
            └── from pc to srv: it goes neither by A nor by B
```

**NAT** is what the router of almost every office and house does. Inside, each machine has its own address. On the way out, the router writes **its own** on every packet, because the company only has one on the internet.

[[place]]

And what goes from one computer to another inside does not cross the router. A sensor in A or in B sees nothing of it. At Lantern the switch sends Zeek a copy of everything, so here we see it.

## The diary of one day

You have the notes of one whole day at Lantern, the 23rd of December: thirty-two computers and a few servers. The day is invented, and the files have the shape and the columns of the real ones.

```run
cd ~/zeek/day
ls
wc -l conn.log
```

`conn.log` has one line for each conversation. `orig` is the one who begins, and `resp` is the one who answers:

| Field | What it says |
|---|---|
| `ts`, `uid` | when it began, and a name for this conversation |
| `id.orig_h`, `id.orig_p` | who began it, and from which port |
| `id.resp_h`, `id.resp_p` | who answered, and at which port |
| `proto`, `service` | TCP or UDP, and what they really spoke. Zeek looks at the content, not at the port |
| `duration` | how many seconds |
| `orig_bytes`, `resp_bytes` | how much each one sent |
| `conn_state` | how it ended |
| `history` | the flags, one letter for each |

A `-` means *I do not know*, or *there was none*.

In `history`, the capital letters belong to the one who begins: `ShADadFf` is SYN, then `h` for the SYN-ACK, ACK, data, and FIN from both. You already read those flags in hexadecimal. `conn_state` is the summary:

| `conn_state` | It means |
|---|---|
| `SF` | a normal beginning and a normal end |
| `S0` | somebody knocked, and nobody answered |
| `REJ` | somebody knocked, and the door was closed |
| `S1` | it began, and it has not finished |
| `RSTO`, `RSTR` | it was cut, by the one who began or by the other |
| `OTH` | the beginning was not seen |

```run
cat conn.log | zeek-cut id.resp_p conn_state | sort | uniq -c | sort -nr | head
```

## Who has begun to answer?

A computer of an office asks. It does not answer. If one day it begins to **answer**, somebody has put a program to listen on it. Perhaps it is Leo, trying something. Perhaps it is not Leo.

Ada has the list of the machines that must answer:

```run
cat servers.txt
```

Look for who answers inside, `id.resp_h` with an address of ours, and compare. And think of `conn_state`: a knock without an answer does not make a server.

[[server]]

## The other notebooks

When Zeek understands what they are speaking, it writes one more line in another file:

| File | One line for each |
|---|---|
| `dns.log` | question to the DNS, with its answer: `query`, `qtype_name`, `answers` |
| `http.log` | page: `host`, `uri`, `user_agent`, `status_code` |
| `ssl.log` | encrypted conversation: `server_name` (the SNI), `version`, `validation_status` |
| `files.log` | file that went by, with its type and its hashes |
| `x509.log` | certificate: `certificate.subject`, `certificate.issuer` |
| `weird.log` | thing that is not as it should be, such as pieces that are too small |
| `notice.log` | what somebody has asked Zeek to tell |

And the thread that joins them is the **`uid`**. The same conversation has the same one in all the files. So you jump from one to another:

```run
u=$(cat http.log | zeek-cut uid | head -1)
grep "$u" *.log
```

One visit to a page, seen by three notebooks.

## The one that does not hang up

First place to look, always: the longest conversations. People open a page and leave. A program that keeps a door open for somebody does not hang up.

Put the number first, and `sort -nr` does the rest:

```run
cat conn.log | zeek-cut duration id.orig_h id.resp_h service | sort -nr | grep smb | head -3
```

These are shared folders (`smb`), open all morning. They stay inside, and it is normal. Now look at the ones that go **out**.

[[long]]

Now pull the thread. With the `uid` you get to `ssl.log`. If the certificate went by in the open, the field `cert_chain_fps` has its **fingerprint**, which is its SHA-256. With it you find the certificate in `x509.log`:

```
 conn.log   ──uid──►   ssl.log   ──cert_chain_fps──►   x509.log
```

A good certificate is signed by an authority. In one that is **self-signed**, the `subject` (whose it is) and the `issuer` (who signs it) are the same: *I am who I say, because I say it*. A printer does that, and it is normal. For a machine on the internet that talks with us all day, it is not.

[[cert]]

## Little by little

Second place to look: who sends more than they receive. But the biggest line is not always the biggest leak. Somebody who is careful sends a little, two hundred times.

So you have to **add up**. `awk` can do it. This one adds what each computer has received:

```run
cat conn.log | zeek-cut id.orig_h resp_bytes | awk '{s[$1] += $2} END {for (k in s) print s[k], k}' | sort -nr | head -5
```

| Piece | What it does |
|---|---|
| `s[$1] += $2` | for each line: a dictionary, as in Python. To the first word it adds the second one |
| `END { … }` | only once, when there are no more lines |
| `for (k in s) print s[k], k` | writes each key with its total |

The key can be two words together, with a space between them: `s[$1 " " $2] += $3`. Then you get one total for each **pair** of who and where to.

[[out]]

## Names that nobody can read

Third: the DNS. In **The Attack in Packets** a list went out inside the questions. Now you have a whole day, with thousands of questions, and you do not know the computer.

Long names are a good beginning. In `grep -E`, `{30}` means *thirty in a row of what comes before*:

```run
cat dns.log | zeek-cut query | grep -E '[a-z0-9]{30}' | head -3
```

But there are honest long names. Many antivirus programs ask by DNS if a file is known, and put its hash in the name. How do you tell them apart?

| | An antivirus | A tunnel |
|---|---|---|
| who asks | all the computers, now and then | one, all the time |
| what for | type `A` | often `TXT`, which has room for an answer |

Two domains have long names today. Count who asks for each one.

[[dns]]

## The heartbeat

Fourth, and the most useful one. A program that waits for instructions has to call home from time to time: *is there anything for me?* It is called a **beacon**, and it beats like a heart. The hunt of **Looking for Trouble** turns around it too.

`beacon.py` looks for them. For each computer and place, it works out the seconds between one call and the next, which are the gaps:

```run
cat ~/zeek/beacon.py
cat conn.log | zeek-cut ts id.orig_h id.resp_h id.resp_p | python3 ~/zeek/beacon.py | tail
cat conn.log | zeek-cut ts id.orig_h id.resp_h id.resp_p | python3 ~/zeek/beacon.py | wc -l
```

What is new in it:

| Piece | What it does |
|---|---|
| `sys.stdin` | what arrives through the pipe, line by line |
| `float(ts)` | like `int( )`, for numbers with decimals |
| `not in` | true when it is not in the list |
| `continue` | leaves this one, and goes to the next, as in Java |
| `sum`, `max`, `min`, `sorted` | of a list: its total, its biggest, its smallest, and the list in order |

Almost a hundred lines, and not one is an attacker. It shouts about the clock (port 123: every computer asks what time it is), the updates and the mail. And there **is** a beacon in this day, and it does not see it.

## Why it is wrong

It has two faults, and they are the two of almost every rule of this kind.

**One: it asks for a perfect clock.** The gaps may only differ by 30 seconds. But attackers know this search, and add a little chance: a bit earlier, a bit later. It is called **jitter**.

For one that calls every 15 minutes, 90 seconds more or less are nothing. So do not compare with a fixed number. Compare with the `average`: are all the gaps near it, say 30 % above or below?

**Two: it does not ask who else goes there.** The program already writes it down in `who`, and then nobody uses it. If the whole office calls the same place, it is something of the office. If only one or two do, it is worth a look.

Do not silence port 123, and do not write down the addresses that you do not want to see. A beacon can use port 123 too, and tomorrow the clock will have another address.

In Python, the `&&` of Java is written `and`. Change the last `if` with `nano ~/zeek/beacon.py`.

[[beacon]]

[[beat]]

## Ask Zeek to tell you

The diary can also call you. Zeek has its own language. Its programs do not go through a file from top to bottom: they wait for something to happen, an **event**, as a button waits in a window. You only have to be able to read it:

```run
cd ~/zeek/live
cat long.zeek
zeek -r hour.pcap long.zeek
```

*When a conversation ends, `c`, if it lasted more than one minute, print who, with whom and how long.* The `$` is the dot of Java: `c$id$orig_h` is `c.id.orig_h`.

Many come already written. This one checks the certificates, and when one is not good, it writes in `notice.log`:

```run
zeek -r hour.pcap protocols/ssl/validate-certs
cat notice.log | zeek-cut note msg sub
```

In the notices of the big day there is the certificate that you have found, and the printer, again and again. A notice is where a person begins to look, and not a sentence.

## The little brother: flows

Perhaps where you work there is no Zeek, but there are routers. Almost all of them can send a summary of each conversation. It is called **NetFlow**, and the standard that came from it is **IPFIX**.

| | A flow | Zeek |
|---|---|---|
| who, with whom, ports, bytes, times | yes | yes |
| names, pages, certificates, files | no | yes |
| who makes it | the router that you already have | a machine of its own |
| size | very small | small |

Many routers also look only at one packet of each thousand. It is good for *how much*, and bad for *did it happen?* The longest, the most bytes and the heartbeat work the same with flows. The names do not.

[[sensor]]

## What you can do now

You can read the diary of a network, jump from one notebook to another with the `uid`, and look in four places before anybody rings a bell: what does not hang up, what goes out little by little, the names that nobody can read, and what beats.

Write your five lines in the notebook. Keep the four searches with them: they are a good first morning at any new job.

If you would like to see what the alarms do in the meantime, **A Queue of Forty Alerts** is about that. And when you have the rest of the stage, everything comes together in **Gate 4: The Long Weekend**.
