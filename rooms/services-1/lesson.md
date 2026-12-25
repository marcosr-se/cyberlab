## Three doors from another time

Until now, the stranger has come in through the website. But a machine has more doors than its website, and many are older:

```
                 ┌───────────────  target  ───────────────┐
 any computer    │  80    the website      you know it     │
 of the office ─►│  22    SSH              you know it     │
                 │  21    FTP              since 2014      │
                 │  445   shared folders   since 2014      │
                 │  6379  Redis            since last year │
                 └────────────────────────────────────────┘
```

Nobody has attacked those programs. They have no flaw. They were made for **a small network where everybody trusts everybody**, and they still believe that they live there.

Press **Start machine**. You have two tabs, and this time they are two different computers:

| Tab | Where |
|---|---|
| `root@target` | the machine of the office. Here you look inside and repair |
| `nina@laptop` | the laptop of Nina, on the same network. Here you see what **anybody** sees |

First, what the machine is for. Without this paper, nobody can say which door is too open:

```
root@target:~# cat NOTES.txt
```

Now look from the outside. You know this map from **Mapping a Target**. Look at **all** the ports, because without `-p-` `nmap` only tries the thousand most common ones:

```
nina@laptop:~$ nmap -p- target
```

For each open port, the same three questions. They are the whole room:

> **Who can knock? What does it ask them for? What does it give them?**

## A folder for everybody

Port 445 is for **shared folders**. The language is called **SMB**, it was born with Windows, and on Linux the program is called **Samba**. Each shared folder has a name, and is called a **share**.

To speak that language from a terminal there is `smbclient`. Ask which shares there are. `-L` asks for the list, and `-N` means *I have no password*:

```
nina@laptop:~$ smbclient -N -L //target
```

It has answered. Nobody has asked who you are. (`IPC$` is not a folder: it is how the two programs talk.)

Now open one of them. `-c` is followed by what you want to do inside, and there `ls` is the same as yours:

```
nina@laptop:~$ smbclient -N //target/catalogue -c 'ls'
```

And to read a file, `get` brings it. The `-` at the end means *show it here, do not save it*:

```
nina@laptop:~$ smbclient -N //target/catalogue -c 'get prices.txt -'
```

That is what the screen of the shop window does all day, and it is right: it is in the sheet, and the prices are no secret. There is another share. Who should open it, and who can?

[[share]]

## Who is a guest

Samba keeps its settings in one file. Each `[name]` is a share:

```
root@target:~# cat /etc/samba/smb.conf
```

Two lines decide almost everything:

| Line | What it means |
|---|---|
| `guest ok = yes` | whoever comes without a name can come in too |
| `read only = no` | whoever is in can also write |

And there is a third one, which is **missing** here: who may come in, by name. A name with `@` in front is a group:

```
valid users = @office
```

Without it, *not a guest* only means *anybody with an account in this machine*. That is what you know from **Not Your Invoice**: to know who you are is one thing, and to know what you may open is another.

[[line]]

Repair the share `office` with `nano /etc/samba/smb.conf`. The catalogue stays as it is. Then ask if there is any mistake in the file, and start the service again:

```
root@target:~# testparm -s
```

```
root@target:~# station restart shares
```

To see if the office can go on working, go back to the laptop. Nina has her name and her password in a file, and `-A` gives it to `smbclient`:

```
nina@laptop:~$ smbclient -A nina.txt //target/office -c 'ls'
```

[[close-share]]

## A password on the wire

FTP is for sending files, and it is older than the web. It has a name and a password, so it looks better than a folder without a door. Look at what travels.

You are in the machine where the photos of Tom arrive, so you see everything that comes for it. You know `tcpdump` from **Watching the Wire**. Wait some ten seconds, until his laptop sends the next one:

```
root@target:~# tcpdump -n -i eth0 -A -c 30 port 21
```

Read it as a conversation. The lines that begin with a number are the answers of the server:

| What you see | Who says it |
|---|---|
| `220`, `331`, `230`, `226` | the server: *hello*, *and the password?*, *come in*, *it has arrived* |
| `USER`, `PASS`, `STOR` | the laptop: my name, my password, and a file for you |

[[plain]]

It happens every few seconds, and it has happened since 2014. Whoever has been one single day in the middle of that road has the password. And with it they do not need FTP any more: Tom has an account in this machine.

## The same photos, another road

Tom needs to send photos. He does not need FTP.

**SFTP** does the same work inside SSH: everything goes encrypted, and it uses the keys that you know from **Locking Down Linux**. It needs no new port and no new program, because it comes with SSH. (The names are almost the same, and they have nothing to do with each other.)

Do it in this order, and Tom will not notice anything:

1. **First, the new road.** The sheet says that his laptop already tries SFTP, and that his key is not in its place. The place is `/home/tom/.ssh/authorized_keys`, one line for each key. Remember that `>>` adds at the end.
2. **Look if it works.** In a few seconds, the photos have to arrive without anybody using port 21. If you leave `tcpdump` on that port, it says nothing any more.
3. **Then, close the old road** with `station disable ftp`.
4. **And the password**, which has travelled in sight for years. You know this from **Climbing to Root II**: what somebody may have read is not a secret any more, although nobody uses it now.

[[ftp]]

## A memory without a door

There is one more port, the 6379. It is **Redis**: a table in memory, with names and values, and very fast. Websites use it to remember who has logged in.

```
 visitor ──► website ──► Redis      session:9f2c…  =  ada
              card 9f2c…            visits         =  214
```

It was made to live beside the website, in the same machine, with nobody else near. That is why, as it comes, **it asks for no password**. And the lines at the top of its settings say what somebody did one afternoon:

```
root@target:~# cat /etc/redis/lantern.conf
```

`0.0.0.0` is *every address*, and you know what that means. So from the laptop of Nina, without any password, ask it which names it has. `-h` says in which machine, and `*` is *all of them*:

```
nina@laptop:~$ redis-cli -h target keys '*'
```

To see what is behind a name, `get`:

```
nina@laptop:~$ redis-cli -h target get visits
```

Now think with what you know from **Who Are You?**: the website believes whoever brings the right card. The card travels in a cookie, and here the cookie is called `session`. The number of the card is what comes after `session:`.

[[session]]

You have not guessed any password, and there is no flaw in the website. **It has a very good door, and its keys were in the street.**

## Only for this machine

Who has to talk with Redis? The sheet says it: the website, which lives in this same machine. So the repair is an address:

```
bind 127.0.0.1
```

Now nobody else can even knock. In the same file, `protected-mode yes` is the second belt: with it, Redis does not talk with other machines while it has no password. Change both and start it again with `station restart redis`.

What about the cards that anybody could read until now? In this file there is also a line, `save ""`, which says that nothing is written on the disk. When Redis stops, it forgets everything, and everybody has to log in again. On another day it would be a nuisance. Today it is exactly what you want.

[[memory]]

Put the three repairs together. They are not the same one:

| The door | What was wrong | The repair |
|---|---|---|
| shares | it lets in people without a name | **who**: names, and only for that folder |
| FTP | it asks, but in a loud voice | **how**: another road, encrypted |
| Redis | nobody had to be able to knock | **from where**: only this machine |

[[locked]]

## What a sick computer does to a shared folder

A shared folder has one more danger, and it does not come from a stranger who knocks. It comes from **a laptop of the office with a bad program inside**.

There is a kind of program, called **ransomware**, which encrypts all the files that it can reach and then asks for money. It runs in the laptop. But that laptop has the folder of the office open, with the permission of its owner, so it encrypts that one too. In the server there is no strange program, no strange user and no strange port.

Only the record of the folder knows. This is one of last week:

```run
head -4 /var/log/lantern/shares.log
```

The hour, the name, the address, what they did, if it worked, and with which file. `openat` is to open, `pwrite` is to write, and `renameat` is to change a name. When a program encrypts a file, it almost always gives it another ending.

You could count who has changed most names. Try it. `|` separates the pieces here, so it goes in quotes:

```run
grep renameat /var/log/lantern/shares.log | cut -d'|' -f2 | sort | uniq -c
```

Careful: Tom gives a name to every photo, one after another, the whole day. **A person changes many names in a day. A program changes hundreds in a minute.** So the useful question is not *how many*. It is *how many in the same minute*. The hour and the minute are the first two pieces if you cut by `:`.

[[alarm]]

The first thing to do that day is to take that laptop off the network, without switching it off. You will see why in **What the Disk Knows**. The second one is to look for last night's copies. If they were in the same shared folder, they are encrypted too.

## The other side

In **TryHackMe**, with the free account that you made for **Getting a Foothold**:

- [Network Services](https://tryhackme.com/room/networkservices): shared folders, FTP, and Telnet, which is the grandfather of SSH and also speaks without encryption.

Look at the label before you start: it has to say **Free**. If it does not, look for `smb` in their search and choose another one that does.

You will go through the same three doors as here, from the other side. When you are in, write down the line of the settings that has let you in. That is the part that an owner pays for.

> Only on their machines and on this lab. To open the shared folder of somebody else because it had no password is also a crime: an open door is not a permission.

[[outside]]

## What you can do now

You can look at any port and ask who can knock, what it asks for and what it gives. You can close a share without leaving the shop window in the dark, move somebody from FTP to SFTP without stopping their work, and take a service off the network when only its own machine needs it. And you know what a ransomware looks like from the side of the server.

Tell Leo about the line of Redis with kindness. He wrote why he did it, and that has saved you an hour.

Write your five lines in the notebook. There are more services that talk too much, and these ones do it in a low voice: the names of the machines, the mail, the state of the printers. They come in **The Quiet Protocols**.
