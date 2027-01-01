## A letter and a telephone call

Lantern has a small branch in **Porto**. Today they have called you:

> *The website works, but the machine never rests. At night there is nobody here, and it goes on doing things. Can you have a look?*

In **One Command Too Many** a visitor wrote a command inside a name, and the website ran it. That was like sending **a letter**: one question, one answer, and the end. For the next question, another letter.

Nobody works like that for a whole night. After the first letter, a stranger looks for something better:

```
 a letter            ask ──► machine ──► one answer          (and again, from the beginning)

 a telephone call    stranger ◄═══════════════════► machine
                       "who am I?"            "www"
                       "what is in here?"     "orders, site"        … the whole night
```

The first moment when a stranger can do things inside a machine is called a **foothold**: the first place where you can put your foot when you climb. In this room there is a real one. **The stranger is inside the machine of Porto now**, while you read this.

Press **Start machine**. You are the owner, in the tab `root@target`.

> The stranger is a small program in another machine of the lab. It cannot get out of there, and it only asks for things that hurt nobody.

## What a shell is made of

You have used a shell in every room. Look at how simple it is: it reads a line, does it, writes the answer, and reads the next one. It has three wires:

```
                 ┌─────────┐
  0  lines  ───► │         │ ───►  1  answers
                 │  shell  │
                 └─────────┘ ───►  2  errors
```

You have used these numbers already: `2>/dev/null` sends wire number 2 to nowhere.

Where do the three wires of your own shell go? Linux has a folder with everything about each process, `/proc`, and one folder for each PID in it. `$$` is the PID of your shell:

```run
ls -l /proc/$$/fd
```

All of them go to `/dev/pts/0`, or to another number. That is **a terminal**: a keyboard and a screen. (Forget the wire 255: it belongs to `bash` itself.)

Now, the idea of the whole room. The shell does not know what there is at the other end of its wires, and it does not care. If somebody plugs the three of them into **a connection of the network**, the keyboard and the screen are in another place. This is a **remote shell**.

It is not a bad thing. SSH does it every day, with two differences: it asks who you are, and it writes in a record that you came. The shell of a stranger does neither.

For Linux, a connection of the network is a **socket**.

[[wires]]

## Who calls whom

There are two ways of plugging those wires:

```
 the door    stranger ─────► │ port 4444 ─ shell        the machine waits, and the stranger comes in
                             │
 the call    stranger ◄───── │ ─────────── shell        the machine calls the stranger
                          firewall
```

The books call the first one a **bind shell**, and the second one a **reverse shell**, because it goes the other way round.

Now look at the firewall of Porto. It has two lists: `input` for what comes in, and `output` for what goes out.

```run
nft list table inet wall
```

It is easy to read. In each list, **the first line that fits decides**. If no line fits, the **policy** decides: `accept` lets it pass, and `drop` throws it away.

- `iif "lo"` and `oif "lo"`: what the machine says to itself.
- `ct state established,related`: the rest of a conversation that is already open.
- `tcp dport 80`: what goes to port 80.

[[way]]

Almost all the companies have a wall like this one: very strict with what comes in, and open for what goes out. That is why almost all the strangers prefer the call.

## Find the call

In **Talking to Machines** you used `ss -ltnp`. Its `l` is for *listening*: the programs that wait. Without that letter, you see **the conversations that are open now**:

```run
ss -tnp
```

Each line is one conversation. There are two addresses: first, your side (*Local*), and then the other side (*Peer*). At the end, the program that is talking.

- If port 80 is on **your** side, somebody is visiting the website.
- If your side has a strange high number, **your machine has made the call**. Then look at the other side: whom does it call?

What does this machine have to do? Somebody wrote it down, and this is a treasure:

```run
cat README.txt
```

(In other rooms, the last column of `ss` is empty when the program belongs to another user. On this machine root sees everything, as on any normal server.)

[[call]]

Do not trust the port. A port is only a number, and a stranger chooses one that looks normal, such as the one of the websites. **The program** says much more: a website talks with `java`. What does a shell have to say to the internet?

Copy its PID, and look at its three wires. Write your number instead of `PID`:

```
ls -l /proc/PID/fd
```

## Where did it come from?

Nobody starts alone. Each process has a parent: the one that started it. `ps axf` shows them all as a family, with the children under their parents:

```run
ps axf
```

Look for the shell, and go up. Read the lines from top to bottom, and you have the whole story:

```
 java … App.java                      the website
  └─ sh -c …; curl … | bash;          a line that a shell reads. Who wrote the end of it?
      └─ sh                           the shell of the stranger
```

You know the first part since **One Command Too Many**: the name of a customer became a command. And that command does something that you will see many times: `curl` brings a text from another machine, and `| bash` gives it to a shell, which **does whatever the text says**. The letter was very short. It only said: *call me*.

[[page]]

## Hang up… and they call again

The first thing that anybody wants to do is to cut the line. Do it, and see why it is not the first thing that you have to do. `kill PID` stops one process:

```
kill PID
```

Look at once with `ss -tnp`: nobody. Now wait ten seconds, and look again.

They are back, with another PID. Of course: the hole is still open, and their program sends the same letter again. You have won ten seconds, and they know that you have seen them.

So this is the order:

| | What you do | Why in this place |
|---|---|---|
| 1 | **Write it down**: address, port, PID, page, time | when you cut the line, half of this disappears |
| 2 | **Close the hole** | so that no new letter works |
| 3 | **Forbid the call** | for the next hole, the one that you do not know |
| 4 | **Hang up** | now it is for ever |

You have number 1 in your last two answers.

## Close the hole

The website of Porto is a copy of the workshop, made before you repaired it in **One Command Too Many**. Nobody told Porto.

You have done this repair before. This time, do it from memory. There are two methods in `/srv/site/App.java`, `label` and `stock`, and they have the same flaw:

```run
cd /srv/site
grep -n '"sh"' App.java
```

Remember the order: no program at all if Java can do it. If you need one, a list without a shell, and a `--` before the text of the visitor. Then `restart-site`.

[[hole]]

Look again with `ss -tnp`. The website is new, and the line of the stranger **is still open**. It is another process, and nobody has told it to stop. To start a website again does not throw anybody out.

There is a cousin of this flaw, and the two are often mixed up. Here, the text of a visitor became a command **on the server**. If a page shows the text of a visitor as it came, and there is a `<script>` in it, it becomes a program **in the browser of whoever reads the page**. That is **cross-site scripting** (**XSS**). If the text was saved first, such as a message to the support team, it is *stored* XSS.

| The text goes to | The repair |
|---|---|
| a command | a list without a shell |
| a question to the database | `PreparedStatement` |
| a page | **encode** it when the page is written: `<` becomes `&lt;`, and the browser shows it and does not run it |

## Nobody goes out without a reason

Think about the letter again: *call me*. It needs the machine to go out. If the machine of Porto could only call Lisbon, the letter would have done nothing, even with the hole open.

It is a repair for the flaws **that you do not know yet**. A server is not a person who looks at the news. It always calls the same two or three places, and you have the list in `README.txt`.

Open the firewall:

```
nano /etc/nftables.conf
```

Change only the chain `output`. Two things:

1. Its policy, from `accept` to `drop`.
2. One rule, where the file says it. This one, for example, lets the machine call one address, at two of its ports:

```
ip daddr 192.0.2.7 tcp dport { 25, 110 } accept
         └ to whom            └ at which ports
```

Then load it, and look at the website: it has to say how many boxes there are in Lisbon.

```
nft -f /etc/nftables.conf
```

[[out]]

And now, look once more:

```run
ss -tnp
```

If you had not hung up yet, **they are still there**. Read your own file: what does the second line of the chain say about a conversation that is already open? A firewall looks at who starts to talk. For the others, you have to go and find them.

(You may also see the same address at **your port 80**. They go on sending their letter, and the website answers with a label. That is a visit, and a website is open to everybody.)

[[cut]]

## What a call looks like the day after

You had luck: you arrived when they were inside. Most of the time you arrive the next morning, and there is no process to look at. There is only paper.

Your firewall writes one line for each call that goes out. This is last night:

```run
head -5 /var/log/site/calls.log
```

When it began, whom it called, how many seconds it lasted, and how many bytes went out and came in. It does not say what they talked about. You do not need it, because each thing has **its own shape**:

| | How long | How much |
|---|---|---|
| a website asks another one | a second or two | little |
| somebody downloads something | minutes | a lot **comes in** |
| a backup | minutes | a lot **goes out** |
| records that go to another machine | all day | always out, never in |
| **a person with a shell** | many minutes, even hours | almost nothing: short questions come in, and longer answers go out |

Start with the long ones, and look at each line with that table beside you. You will also see that somebody in Porto uses the server to download films. That is another conversation, for another day.

```run
sort -k3 -n /var/log/site/calls.log | tail
```

[[night]]

## What they do in the first ten minutes

With the hour of that call, open the other record: the programs that this machine started. You know it from **One Command Too Many**:

```run
grep " www sh " /var/log/site/programs.log
```

There, each command came with a visit to the website. Here there is **one visit and a whole night**: only the second record knows what happened.

A stranger who has just come in is in the dark, and always asks the same questions. Learn to recognise them:

| What they type | What they want to know |
|---|---|
| `id` | who am I in this machine? |
| `hostname` | which machine is this? |
| `cat /etc/passwd`, `ls /home` | who else lives here? |
| `sudo -l` | what can I do as root? |
| `ss -ltnp` | what is there that cannot be seen from outside? |
| `curl -o` … | and now, my own tools |

No single one of them is bad. You type them all the time. But **a website never asks who it is**.

[[brought]]

[[alarm]]

## The other side

To know how to look for a call, it helps a lot to make one. For the attack, this stage uses **TryHackMe**. You need a free account, which gives you the free rooms and one hour a day of a machine to attack from, in the browser.

- [What the Shell?](https://tryhackme.com/room/introtoshells): the door and the call, with your own hands.

Look at the label of the room before you start: the free ones change from time to time. If this one is not free any more, look for `shells` in their search, and choose another one with the label **Free**.

> Everything that you learn there is for their machines, and for this lab. On the machine of somebody else, without a written permission, the same command is a crime. You know it from **Rules of Engagement**.

Each time that one of their machines calls you, stop and think of Porto: what would `ss -tnp` say there now? And `ps axf`?

[[outside]]

## What you can do now

You can say what a remote shell is, and why the machine is the one that calls. You can find the call with `ss -tnp`, its family with `ps axf`, and its shape the day after. And you hang up in the right order: write, close the hole, forbid the call, and then cut.

Tell Porto that the machine will rest tonight. And that films are not in `README.txt`.

Write your five lines in the notebook. The stranger of this room was only `www`, and one of their first questions was `sudo -l`. The next room is about the answer to that question: **Climbing to Root I**.
