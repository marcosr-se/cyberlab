## The doors that are not on the map

In **Old Services, Open Doors** each service gave something big: a folder, a password, a session. The ones of today give small things. A name, a number, a *yes, that person works here*. Nobody looks at them, and with ten small answers a stranger draws the whole company.

Press **Start machine**. Again two tabs: `root@target`, where you repair, and `nina@laptop`, where you see what anybody sees. First, the sheet:

```
root@target:~# cat NOTES.txt
```

Now make the map that you know, from the laptop:

```
nina@laptop:~$ nmap -p- target
```

The sheet speaks of a service at port **161**, and it is not on the map. It is not a mistake. That map only has **TCP**, and this service uses **UDP**, which you know from **Talking to Machines**: letters without a conversation, where silence can mean *nobody is here* or *I have not understood you*.

On the machine itself it is easy to see. `ss` with a `u` in the place of the `t`:

```
root@target:~# ss -lunp
```

> When you ask *what is open here?*, ask twice: once for TCP, and once for UDP.

## The whole list of names, please

Port 53 is for **names**: somebody asks for `www.lantern.lab`, and the server says its address. For this there is `dig`. The `@` says whom to ask, and `+short` gives only the answer:

```
nina@laptop:~$ dig +short @target www.lantern.lab
```

One name, one answer. That is what everybody needs, and you have to know the name before you ask.

But a company almost always has **two** servers of names, in case one of them stops. The second one has to copy the list, and for that there is another question, `axfr`: *give me all of it*. It is called a **zone transfer**. Look if the server asks who you are before it answers:

```
nina@laptop:~$ dig @target lantern.lab axfr
```

Each line is a name. The words in the middle say what kind of line it is:

| Kind | What it says |
|---|---|
| `A` | this name has this address |
| `NS` | this machine is a server of names |
| `MX` | this machine receives the mail |
| `TXT` | a free text, for whatever you want |

[[names]]

With the whole list there is no need to guess anything, and no need to knock on any door. And the forgotten machine is always the best one: nobody updates it, and nobody looks at its records.

The repair is one line of `/etc/bind/named.conf`. Look at it:

```
root@target:~# cat /etc/bind/named.conf
```

`allow-transfer` says who may take the whole list. It now says `any`, everybody. In this file, every address and every pair of braces ends with `;`. For example, this one would be for the address `192.0.2.7`:

```
allow-transfer { 192.0.2.7; };
```

After the change, `named-checkconf` says if there is a mistake (when it says nothing, all is well), and then `station restart names`.

[[close-names]]

## A machine that tells how it is

Port 161 is **SNMP**. A company with a hundred machines, printers and boxes with cables needs to know how each one is, and SNMP is the language for that question. The program that watches is a **network management system** (NMS). It is one screen with all the machines, in green or in red. On each machine, a small program answers it: the **agent**.

There are two ways of talking, and a good NMS uses both:

| | Who speaks first | Port | Good for | Bad for |
|---|---|---|---|---|
| **polling** | the NMS: *how are you?*, every five minutes | UDP 161, on the machine | graphs, and noticing that a machine has **died** | what happens between two questions |
| **trap** | the machine: *my fan has stopped!* | UDP 162, on the NMS | knowing it in that second | a dead machine sends nothing, and a UDP letter can get lost |

The NMS knows every machine and can ask all of them, so it is a treasure for a thief. Only IT may open it.

The answers are not words, they are a tree of numbers. Each branch has an address, such as `1.3.6.1.2.1.1`. You do not learn them: you look them up.

| Branch | What is there |
|---|---|
| `1.3.6.1.2.1.1` | who the machine is, where it is, and whom to call |
| `1.3.6.1.2.1.25.4.2.1.5` | the words with which each program was started |

To ask, you need one word, the *community*. When you buy the machine, that word is almost always `public`. `-v2c` is the version of the language, and `-c` is the word:

```
nina@laptop:~$ snmpwalk -v2c -c public target 1.3.6.1.2.1.1 | head -6
```

You know where the machine is and the name of Ada, and nobody has asked who you are. Now the other branch. Read it slowly, because it is the same that `ps aux` says **inside** the machine:

```
nina@laptop:~$ snmpwalk -v2c -c public target 1.3.6.1.2.1.25.4.2.1.5
```

[[state]]

## Two repairs for one leak

There are two mistakes there, one on top of the other. If you repair only one, the other one waits.

**One: anybody can ask.** Versions 1 and 2 of SNMP have only that word, and it travels without encryption, like the password of Tom. Version 3 has names and passwords, and everything goes encrypted. Ada has already prepared the user `watch`, and the program that watches already knows it. In `/etc/snmp/snmpd.conf`, change the line of `public` for this one, and restart the service `state`:

```
rouser watch authpriv
       └ who └ with a password, and encrypted
```

**Two: a password in a command line.** You know since **Who Can Do What** that everybody in the machine can see the command line of every program. A password never goes there. Look how the copies are started:

```
root@target:~# cat /etc/station/services/copies
```

That program can also read the password from a file, and the file already exists: only root can open it. So it has to start like this:

```
stock-copy --password-file /etc/lantern/stock.key
```

And, as always: what somebody may have read is not a secret any more. Invent a new password, write it in that file with `nano`, and restart `copies`.

[[close-state]]

## A post office that knows everybody

Port 25 is for the **mail** that arrives, and its language is **SMTP**. It is so simple that you can speak it yourself, with `nc`. You come in, it says hello, and you type one line at a time. `QUIT` to leave:

```
nina@laptop:~$ nc target 25
```

One of the words that it knows is `VRFY`, *verify*: does this person have a mailbox here? It was made to be kind. A stranger uses it in another way. They have found three names in old papers, and before trying any password they want to know which one is still good:

```
root@target:~# cat /srv/brochures/three-names.txt
```

Ask from the laptop, one by one: `VRFY` and the name. These are the two answers:

| It starts with | It means |
|---|---|
| `252` | I know that name |
| `550` | nobody is called like that here |

[[mail]]

There is a second thing in that machine, and it is worse. A post office can do two kinds of work:

```
 from anywhere  ──►  for lantern.lab         receive: from everybody, always
 from ours      ──►  for the whole world     send: only our own machines
 from anywhere  ──►  for the whole world     an OPEN RELAY
```

With the third one, anybody sends whatever they want from your machine. The other companies see your address, and in two days the real mail of the office goes straight to the rubbish.

Both things are in `/etc/postfix/main.cf`, in the last lines:

| Line | What it decides |
|---|---|
| `mynetworks` | whose mail is sent to the whole world. `0.0.0.0/0` is *everybody*. Several addresses go with a space between them |
| `disable_vrfy_command` | `yes` to stop answering who exists |

The sheet says who sends mail: this machine, which for itself is `127.0.0.0/8`, and one more. Change the two lines and restart `mail`.

[[close-mail]]

## Folders for machines

There is one more old service, and here it is switched off until summer. It is **NFS**: shared folders between Linux machines. Its settings are in one file, and today you only have to read it:

```
root@target:~# cat /etc/exports
```

Each line is a folder, then **who** may have it (`*` is everybody), and between brackets **what** they may do:

| Word | What it means |
|---|---|
| `ro`, `rw` | only read; read and write |
| `root_squash` | the root of the other machine is nobody here. It is what you want |
| `no_root_squash` | the root of the other machine is **also root here** |
| `all_squash` | whoever they are, here they are nobody |

NFS believes what the other machine says. And on their own laptop, everybody is root.

[[exports]]

## A screen that travels

The last quiet door is the one that people open for themselves. *I need to work from home*, and somebody lets a whole computer be used from far away. This is **remote access**:

| | What you get | Port | Does it encrypt? |
|---|---|---|---|
| **SSH** | a terminal | TCP 22 | yes, always |
| **RDP** (*Remote Desktop Protocol*) | the screen of a Windows | TCP 3389 | yes |
| **VNC** (*Virtual Network Computing*) | the screen of almost any system, with its mouse and keyboard | TCP 5900 | **not by itself** |

VNC is simple, and that is why it lives in tills, in machines of factories and in the computer of a cousin. In its basic form it has two problems. The password counts only up to its **eighth** letter, and there is no user name. And after it, the screen and the keys travel without encryption. Some products add it, so you have to look at yours.

For any remote access, a stranger hopes for three things. Each one has its answer:

| The mistake | The repair |
|---|---|
| the port is **exposed**: the whole internet can knock | close it. Who needs it comes first through a **VPN** (an encrypted road into the network of the office) or through SSH |
| the password is **weak**, or the same as in another place | a long one, a limit of attempts, and one account for each person |
| the password is **enough** | a second factor (MFA), as in **The Front Door** |

And before the three: does anybody still use it? If not, switch it off. A closed door needs no password.

Ada has looked from outside at four machines of the shops:

| | Machine | What she found |
|---|---|---|
| **A** | the till of the old shop | VNC, open to the internet. The shop closed in May |
| **B** | the server of the photos | SSH, only with keys, and only from the VPN |
| **C** | the computer of the accounts | RDP, open to the internet. Tom uses it every Friday from home, with a password |
| **D** | the screen of the shop window | VNC, only inside the shop. Nina uses it each morning, and the password travels in the clear |

[[remote]]

## Who asked for the whole list?

Each of these answers leaves a line. The record of the names has a whole week:

```run
tail -3 /var/log/named/queries.log
```

There are more than a thousand lines, and almost all of them ask for one name. You have learned to look for what is rare. You know which word asks for the whole list, and you know, from the sheet, who asks for it every night.

[[alarm]]

## The other side

In **TryHackMe**, with your free account:

- [Network Services 2](https://tryhackme.com/room/networkservices2): NFS, SMTP and a database, one after another.

Look for the label **Free** before you start. If it is not free any more, look for `smtp` or `nfs` in their search.

In the part of NFS you will see with your own hands what `no_root_squash` does. When you get to the end, come back to the four lines of `/etc/exports`, and read the third one again.

> Only on their machines and on this lab. To ask for the whole list of names of a company, or to try names against its mail, without a written permission, is already a part of an attack.

[[outside]]

## What you can do now

You ask twice what is open, for TCP and for UDP. You can say what a zone transfer is and leave it only for the second server. You change `public` for a user with a password, you take passwords out of the command line, you know what an open relay is and how to close it, you do not leave a screen open to the street, and you can read a file of NFS and find the line that gives everything away.

Write your five lines in the notebook. In these two rooms no program had a flaw: the settings had it. You have looked at them one by one, by hand. There is a program that asks a whole machine hundreds of questions at once, and the difficult part is to read its answer: **Run the Scanner Yourself**.
