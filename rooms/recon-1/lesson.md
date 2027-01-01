## A name that nobody remembers

In **What You Leave Behind** you found a machine that is in the certificates, and not in the inventory. Nina remembers it now:

> *Ah, that is the old shop! I thought that it was off. I think that it only has the website. You can look at it today, from your box. Only that machine, and do not break anything: there are still customers in it.*

Look at what Nina has written. **Who** gives the permission, **which** machine, **when**, **from where**, and **up to which point**. Without those five things, you do not begin.

Press **Start machine**. You are in the attack box, and the old shop is called `target`.

## First wide, and then slow

In **Talking to Machines** you knocked on the doors with `nmap`, and you learnt that by default it only tries the 1000 most common ones. They are the ones that are open most often, and not the numbers from 1 to 1000. Now you want a **map**: all the doors, and what is behind each one.

To try all the ports is quick. To ask each one *who are you?* is slow. So you do it in two steps:

```
 1. wide     nmap -p- target               65535 doors, only "is there somebody?"
                    │
                    ▼  22, 80, …
 2. slow     nmap -sV -p 22,80,… target    only the open ones, "who are you?"
```

The first step. With `-oN` you keep the answer in a file, with its date:

```
hacker@attackbox:~$ nmap -p- -oN before.txt target
```

Always keep it. A map that you have not kept is only something that you once saw.

[[ports]]

The second step, with the ports of your map, separated by commas and without spaces:

```
hacker@attackbox:~$ nmap -sV -p 22,80 target
```

It needs some seconds for each door, and up to two minutes for all of them. For a program that `nmap` does not know, it writes a long block with strange text. In that case, go yourself. Many programs say who they are at the door. Leave with Control+C:

```
nc target THE-PORT
```

[[version]]

## A map is a list of questions

The list of ports is not the result. For each line you need three answers, and `nmap` only knows the first one:

| | Who knows it |
|---|---|
| **What is it?** | `nmap -sV`, `nc` |
| **Who needs it?** | the owner |
| **From where do they need it?** | the owner, and almost nobody asks |

A second tab has opened, **root@target**. Nina has left a sheet there:

```
root@target:~# cat sheet.txt
```

Put the sheet beside your map, line by line. There is something in the map that is not in the sheet. And there is something that is in the two, and that is still wrong.

[[why]]

## Close what is not in the sheet

You know how to go from a port to its service: `ss -ltnp`, then `ps -p PID -o args`, and then `station`. Look at the column of the addresses too:

```
root@target:~# ss -ltn
```

| It listens at | Who can reach it |
|---|---|
| `0.0.0.0:5432`, or `*:5432` | everybody who can reach the machine |
| `127.0.0.1:5432` | only the programs of this same machine |

The data of the old shop have to go on, but only for the shop. The service is a file of two lines, and in it is the address where it listens:

```
root@target:~# cat /etc/station/services/data
```

A program reads that only when it starts. Change it with `nano`, and then use `station stop data`. In some seconds it comes back by itself, with the new address.

[[close]]

## Map it again

Whoever repairs something, looks at it again **from the same place** from where they saw the problem:

```
hacker@attackbox:~$ nmap -p- -oN after.txt target
```

And now that you have two maps, let the machine compare them. `diff` writes only the lines that are different: with `<`, the ones that were only in the first file, and with `>`, the ones that are only in the second one:

```
hacker@attackbox:~$ diff before.txt after.txt
```

The lines with the hour are always different. The other ones are your work of today.

Companies do this every night, with all their machines. When a new `>` appears, somebody has opened a door. In the morning they ask who.

## What it looks like from inside

Now look from the other side. In **root@target**, wait for packets, as in **Watching the Wire**. It leaves by itself after ten:

```
tcpdump -n -i eth0 -c 10 host 10.13.37.5
```

While it waits, go to **hacker@attackbox** and knock on a door that is closed:

```
nmap -p 50000 target
```

Go back to the first tab. The packets are there: somebody knocked, and the machine said *nobody here*, with an `R`.

[[trace]]

## Last night, at the wall

There is a firewall in front of the machine, and it writes down each knock:

```
root@target:~# head -3 /var/log/wall.log
```

```
2027-04-20T18:01:00Z  10.13.37.4  22  open
└────────1─────────┘  └───2────┘  └3┘ └─4─┘
        when             from    port  was there somebody?
```

Every machine that is on the internet has a file like this one, and it never stops growing. In it there are four kinds of people:

| | What they do |
|---|---|
| the customers | port 80, many times |
| your watchman, `10.13.37.4` | the same three ports, every five minutes, to see if they are alive |
| the noise of the internet | one single port, one single time, in all the machines of the world |
| somebody who makes a map | **one machine, many different ports** |

The last one is the only one who is interested in **you**. This time they were patient: one port, and then some minutes of silence.

[[mapper]]

[[back]]

[[alarm]]

## The other side

**Hack The Box** has a zone for beginners, *Starting Point*, with small machines that are made to be attacked, and the first ones are free. You need an account, and there you have the permission: only those machines, only from their network.

Do the first one that you have not done. But this time, before you answer any of its questions, make your map.

[[outside]]

## What you can do now

You can make the map of a machine that you have permission to look at, read it with its owner, close what is not needed, and prove it with a second map.

It is also how every serious test begins, and every exam of the ones that you want to do. The people who fail them almost never fail because of a difficult trick. They fail because they left one door without looking at it.

Write your five lines in the notebook. In the next room, **The Silent Database**, there is no machine to look at. Only the records of a night, and a page that says yes or no.
