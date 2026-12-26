## A machine with many people

Several people and programs share a Linux machine. Each one has a **user**. The system decides what each user may do, and most attacks are a way of doing something that your user should not be able to do.

This room is about those rules. You will need them to defend a machine, and also to notice when they are wrong.

There is one special user: **root**. Root can do everything, with no questions asked. When an attacker *becomes root*, the machine is theirs.

Press **Start machine**.

## Reading the long list

`ls -l` shows who owns each file and what each person may do with it:

```
-rw-r-----  1  marta  night  39  Dec 24 21:10  notes.txt
│└┬┘└┬┘└┬┘     │      │      │                 │
│ │  │  │      │      │      size              name
│ │  │  │      │      └─ the group of the file
│ │  │  │      └──────── the owner
│ │  │  └─ the others: everybody else
│ │  └──── the group
│ └─────── the owner
└───────── "-" is a file, "d" is a folder
```

Skip the number before the owner, and the first line, `total`. Look at who has a home on this machine:

```run
ls -l /home
```

[[owner]]

## Three letters, three kinds of people

| Letter | On a file | On a folder |
|---|---|---|
| `r` read | see what it says | list what is inside |
| `w` write | change it | create and delete things inside |
| `x` execute | run it as a program | go in with `cd` |

A dash means *no*. Linux asks three questions, in this order, and stops at the first *yes*:

```
 Are you the owner? ──yes──► use the first three letters
        │ no
 Are you in its group? ──yes──► use the middle three
        │ no
        └──────────────────────► use the last three
```

For `notes.txt`, in the step above: `marta` can read and write, people in the group `night` can only read, and the others can do nothing.

## The same thing, in numbers

You will see permissions written as three digits. Each letter has a value, and you add them up:

```
 r = 4      w = 2      x = 1

   rwx          r-x          r--
 4+2+1 = 7    4+0+1 = 5    4+0+0 = 4      →  754
  owner         group        others
```

Common ones: `644` is a normal file that everybody can read. `600` is a private file. `755` is a program that everybody can run.

[[octal]]

## Groups

A **group** is a list of users. It lets you share a file with some people and not with the rest.

`id` says who somebody is and which groups they belong to. With no name, it talks about **you**:

```
student@target:~$ id marta
uid=1002(marta) gid=1002(marta) groups=1002(marta)
```

`uid` is her number as a user, `gid` is her main group, and `groups` has all of them. Marta is only in her own group.

[[group]]

## Changing permissions

`chmod` (*change mode*) changes the permissions of your own files. There are two ways to write it:

| You type | It does |
|---|---|
| `chmod u+x file` | adds (`+`) the `x` for the owner (`u`, user) |
| `chmod go-w file` | takes away (`-`) the `w` from the group (`g`) and the others (`o`) |
| `chmod 640 file` | sets all nine letters at once |

## Running a program of your own

A **script** is a text file with commands for the shell. To run a script that is in your folder, write `./` before its name. It means *the one that is right here*:

```
./name-of-the-script
```

Why does `cat` not need it? A command is a program, and a program is a file: `cat` is `/usr/bin/cat`. The shell looks for programs in a few folders such as `/usr/bin`, and your home is not one of them.

[[execute]]

## Borrowing root's power

Sometimes a normal user needs to do one thing as root, for example turning a program off and on again. `sudo` allows that: the administrator writes a list of who may run what, and `sudo` obeys the list.

```
sudo   cat   /root/file
 │      └──────────────── the command you want to run
 └─────────────────────── "do it as root"
```

Three things have almost the same name:

| Name | What it is |
|---|---|
| `/` | the root folder, where everything hangs from |
| `root` | the user who can do everything |
| `/root` | the home folder of that user |

## What am I allowed to do?

`sudo -l` (*list*) shows what **you** may do. It is one of the first things an attacker types after getting in, and one of the first lists that a defender checks. Its last line looks like this one, from another machine:

```
(root) NOPASSWD: /usr/bin/less /var/log/app.log
  │       │        └─ the only command you may run, exactly as it is written
  │       └────────── without a password
  └────────────────── as this user
```

If you try anything else, `sudo` asks for a password. Here you do not have one: press Control+C to get out.

[[sudo]]

## Programs that are running

A program that is running is called a **process**. Each one belongs to a user and has a number, the **PID**.

`ps aux` lists all of them. For now, look at three columns:

```
USER   PID  %CPU %MEM    VSZ   RSS TTY  STAT START  TIME COMMAND
root     1   0.0  0.0   2480  1204 ?    Ss   21:04  0:00 /sbin/docker-init -- …
 │       │                                                └─ what is running
 │       └─ PID
 └─ whose it is
```

`ps` cuts each line at the edge of your screen. After a pipe, the lines are complete:

```run
ps aux
ps aux | grep sleep
```

`sleep` is a program that only waits. You will also see your own `grep` in the list, because it is a process too.

## Everybody can read the command line

In Java, you have seen `public static void main(String[] args)`. What is written after the name of the program goes into `args`:

```
/usr/bin/less   /var/log/app.log
     │                 └─ args
     └─────────────────── the program
```

The whole line, program and `args`, is the **command line** of the process. It is the last column of `ps aux`, and on Linux **everybody** on the machine can read it.

[[process]]

[[process-why]]

## The machine that goes slowly

Monday morning. The shop of Lantern takes ten seconds to open a page, and the server sounds like a plane. Nobody has changed anything.

A machine has four things to spend, and any process can spend too much of them:

| What runs out | What people notice | Who may be doing it |
|---|---|---|
| processor (CPU) | all is slow, the fans shout | a loop with no end, or a **miner** |
| memory | programs close by themselves | a program that never gives memory back |
| disk | nobody can save anything | a log that grows and grows |
| network | pages do not arrive | too many visitors, or a big copy that is going out |

The name for all of them is **excessive resource consumption**. It is a sign, and not yet an answer: it may be an attack, a fault, or just a busy day.

When it is an attack, there are two kinds, and they want opposite things:

- **A miner** makes digital coins by doing sums all day. The thief gets the coins, and you pay the electricity. This is **cryptojacking**. It wants your machine *alive*, so it hides.
- **A denial of service** (DoS) uses everything up so that nobody else can work. It wants your machine *dead*, and it makes noise.

The column `%CPU` tells you who is spending. It is an average since the process started, and 100 is **one** whole processor. With four processors, one process can reach almost 400.

This is the server of the shop. It has four processors. The lines are cut to six columns:

```
USER     PID   %CPU  %MEM  START  COMMAND
root       1    0.0   0.1  Dec01  /sbin/init
shop     412    7.2  31.0  Dec01  /usr/bin/java -jar /srv/shop/shop.jar
films    655   96.0   4.0  09:02  /usr/bin/ffmpeg -i /srv/films/lamp.mov /srv/films/lamp.mp4
shop     871  388.0   2.3  03:14  /tmp/.cache/update --quiet
marta    903    0.0   0.1  08:55  less notes.txt
```

Ada's sheet says: *the shop runs as `shop`, from `/srv/shop`. The user `films` prepares the videos, every day at nine.*

Do not stop at the number. Ask each heavy process four things: **whose** is it, **since when**, **from which folder**, and **does somebody expect it?** (`/tmp` is a folder where every user may write, so no serious program lives there.)

[[heavy]]

## Now you are the defender

You have used a group, a list of allowed commands and a public command line. None of that was a trick: you only read what the machine already allowed. That is why checking permissions is a daily job in defence.

There is one more problem on this machine, and this one is yours.

[[protect]]

The lab has just read your file as you, and then it has tried as each of the other users. All the fixes in this lab are checked like that: **first normal use, then the attack**.

## What you can do now

You can read a line of `ls -l`, say who can do what, change it, and list what is running and who runs it. And when a machine is slow, you know how to find who is spending it.

Write your five lines in the notebook. Next comes **Make the Shell Work for You**: programs of your own, so that the machine does the boring part.
