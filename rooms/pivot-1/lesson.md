## The machine that nobody can reach

After the blog of Vera, somebody at Lantern asked the right question: *what if the shop falls too?* So Ada has done something about it. The salaries and the stock are no longer next to the website. They are on another machine, on another network, and that network has no road to the street:

```
   the street  10.13.37.x              the office  10.13.38.x
        │                                   │
  laptop (Ada) ──── .30     .10 [ target ] .10 ──── .20 [ office ]
                                 the website          stock, panel, salaries
```

It is called **segmentation**, and it is a very good idea. Press **Start machine**, and try it from the laptop of Ada:

```run
curl -m 3 http://10.13.38.20/
```

There is no way to get there. Ada says: *so nobody from outside can touch it.*

Look at the drawing again. There is one machine with a foot on each side.

## What can be seen from the bridge

Now you sit in front of the website. In the lab you have a tab for each machine:

```
root@target:~# cat README.txt
```

From here, the office does have an address. `nc -z` knocks at a port, sends nothing, and comes back. With a loop, you knock at a few:

```
root@target:~# for p in 22 80 3000 5432 7000 8080 8888 9000; do nc -z -w 1 office $p && echo $p; done
```

(`-w 1` is how many seconds it waits, and `&& echo` only writes the ones that have answered.)

[[extra]]

So the wall is not between the street and the office. **The wall is as strong as the website.** Whoever takes the website stands where you are standing now. In a report, to go on from one machine to the next one is called *lateral movement*, and to use a machine as a bridge is called **pivoting**.

To close a bridge you have to know how one is made. The best teacher is Ada, because she crosses every day, and with permission.

## Ada crosses every morning

She does not go to the website and from there to the office with her key in her pocket: if she left her private key on the website, whoever took it would have her key too. She does it in one jump:

```
ssh  -J ada@target   ada@office
      └ through here  └ to here
```

`-J` (*jump*) opens a conversation with the first machine, and inside it, another one with the second. The website carries it and cannot read it, because the inner one is encrypted from the laptop to the office.

SSH can also run one command, and come back:

```run
ssh -J ada@target ada@office hostname
ssh -J ada@target ada@office 'echo $SSH_CONNECTION'
```

The second one shows how the office sees the conversation: from which address and port, and to which.

[[sees]]

## Files travel too

`scp` copies files by the same road. The machine goes in front, with two dots `:` after it, and the last dot means *here*:

```run
scp -J ada@target ada@office:report.csv .
```

And how do you know that what has arrived is what left? You know the answer from **Hashes, Keys and Certificates**. Ada has three copies of that report in `copies`, and two of them are damaged:

```run
ssh -J ada@target ada@office sha256sum report.csv
sha256sum copies/*
```

[[good]]

There are many ways to move a file, and on a machine that you are examining, each one leaves its mark somewhere else:

| How | Where you see it afterwards |
|---|---|
| `scp`, `sftp` | the log of SSH, and a long conversation at port 22 |
| `curl -o`, `wget` | the log of the programs, and the one of the website that gave it |
| a form of the website | `uploads`, and the log of the website |
| copied and pasted as base64 | only in the history of the terminal: it is text |
| a USB stick | not on the network. In the log of the machine |

That is why one door never tells you the whole story.

## A door at home that comes out over there

The panel is a website, and Ada wants to see it in her browser. But the browser is on the laptop, and the laptop has no road. SSH can lend it one:

```
ssh -fN  -L 8080:office:80            ada@target
     │      └ my port 8080 comes out    └ through this machine
     │        at port 80 of office
     └ stay in the background, and do not open a terminal
```

It is called a **tunnel**. Since then, whoever talks to port 8080 of the laptop is talking to the office:

```run
ssh -fN -L 8080:office:80 ada@target
curl http://localhost:8080/
```

[[code]]

It is magic, and it is in every Linux of the world. There are three kinds:

| | What it does |
|---|---|
| `-L` | a door **here**, that comes out there |
| `-R` | a door **there**, that comes out here. The machine inside calls out, and by that call others come in |
| `-D` | a door here that comes out wherever you ask each time |

Whoever attacks uses the same three, or a small program of their own that does the same. So, for you, a tunnel is not good or bad. The question is **who** may make one, and **to where**.

Close it before you go on. `pkill -f` looks for a program by any piece of its command:

```run
pkill -f 8080:office
```

## Make the bridge narrow

The website lets **everybody** who comes in by SSH make tunnels to **any** place. Ada needs one. And the company that makes the photos, which only leaves files here, can also reach the salaries. They do not know it. Whoever steals their key will find out.

It is in `/etc/ssh/sshd_config`, and these are the pieces:

```
AllowTcpForwarding no             nobody makes tunnels…

Match User mia                    …and from here on, only for mia:
    AllowTcpForwarding local      the ones of -L and -J, and not the ones of -R
    PermitOpen files:22           and only to this machine and this port
```

`Match` goes at the **end** of the file: everything below it is only for that person.

Which port does Ada need? Only 22 of the office. The panel does not have to be seen from the bridge: she can make the tunnel with the office itself, through the bridge, and come out at its own `localhost`.

```
root@target:~# nano /etc/ssh/sshd_config
root@target:~# sshd -t
root@target:~# station restart ssh
```

[[bridge]]

## The second wall

Now, the hard question. Imagine that they already are on the website, as `www` or as root. The settings of SSH that you have just written are **on their machine**. They do not have to respect them: from there they knock at the office directly, as you did with `nc`.

So the office has to defend itself, as if the website were an enemy. Go to the tab `root@office`. Its firewall is written in the way that you know from **Getting a Foothold**, and it lets everything in. This is a rule for what comes **from** one address:

```
ip saddr 192.0.2.7 tcp dport { 25, 110 } accept
         └ from whom         └ at which ports
```

What does the website need from the office? Look at `README.txt` on the website. And Ada comes through there too, with her port 22. Everything else, out:

```
root@office:~# nano /etc/nftables.conf
root@office:~# nft -f /etc/nftables.conf
```

[[wall]]

The panel is now invisible from the bridge, and Ada still sees it with her key. This time the tunnel ends at the office itself:

```run
ssh -fN -J ada@target -L 8080:localhost:80 ada@office
curl http://localhost:8080/
pkill -f 8080:localhost
```

Look at what is left for whoever takes the website: port 5432, which gives the number of lamps, and port 22, which asks for a key that is not there.

## What went across that night?

A narrow bridge has another good thing: you can watch it. Lantern keeps one line for each conversation between the two networks:

```
root@target:~# head -5 /var/log/bridge/crossings.log
```

You read a record like this one in **Getting a Foothold**. Ask the same as there: *who needs this?* The website asks for the stock all day, in a second. Ada works, by day, with port 22. The backup goes out at one in the morning, and it is in `README.txt`.

```
root@target:~# sort -k6 -n /var/log/bridge/crossings.log | tail -30
```

[[long]]

## The door that is always open

There is one thing that nobody closes, because without it nothing works: the names. A machine without internet can still ask *which address does this name have?*, and the question goes from server to server until it gets to the owner of that name.

So the question itself can carry something. If I own `mine.example` and you ask for `c2FsYXJpZXM.mine.example`, I have received `c2FsYXJpZXM`. It is slow, and it goes through almost any wall. It is called **DNS tunnelling**, and it has a shape that you cannot hide: very long names, all different, many of them, and all with the same end.

This is what the office asked that same day. The second command keeps only the last two pieces of each name, and counts:

```
root@target:~# tail -5 /var/log/bridge/names.log
root@target:~# grep -o '[^.]*\.[^.]*$' /var/log/bridge/names.log | sort | uniq -c
```

(`[^.]*` is *anything that is not a dot*, `\.` is a real dot, and `$` is the end of the line.)

[[names]]

The repair is the same idea as always. The office only asks **one** server of names, ours, and that one only answers what the office needs.

## Who should be the bridge?

You have made it narrow, and there is still something ugly. The machine that everybody visits is the one through which the administrators go to the most valuable one.

[[plan]]

## What you can do now

You can cross from one network to another with permission, and you know what it leaves behind. You can say who may use a machine as a bridge and to where, and make the machine behind defend itself. And you have found two ways out that were in no `README.txt`.

How this is done against somebody, with their tools, is in the page *Practice*: *From one network to the next one*. Almost all of it costs money. Leave it for the month in which you prepare the certification.

Write your five lines in the notebook. This was the last lesson of the stage. Now, alone, with everything that you know about systems: **Gate 3: Foundry**.
