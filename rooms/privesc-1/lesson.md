## From www to root

The stranger of **Getting a Foothold** was `www`. They could see the website and its folder, and little more. Almost nobody stops there:

```
 a foothold           ???              everything
 www, or mia  ─────────────────────►  root
```

Going up from a small user to root has a name: **privilege escalation**. The programs almost never have a flaw. What happens is much simpler: **root does favours, and somebody asks for the wrong one**.

Root does three kinds of favours:

| | Who asks | In this room |
|---|---|---|
| `sudo` | a person on a list | *start this program as if you were me* |
| the letter `s` | anybody | *whoever starts this program, it is me* |
| `cron` | nobody: root alone, at its hour | *every night I do whatever this file says* |

For each one there is a single question, and it is the question of the whole room:

> **What else can somebody do with this favour?**

Press **Start machine**. It is the server of the head office of Lantern, with five people. You have two tabs:

| Tab | Who you are |
|---|---|
| `root@target` | the administrator. Here you look and repair |
| `mia@target` | an intern, with no favours on paper |

Read what each favour is for:

```
root@target:~# cat NOTES.txt
```

## A rule that looks small

You know the rules of `sudo` since **Locking Down Linux**. Look at all of them at once:

```
root@target:~# grep NOPASSWD /etc/sudoers.d/*
```

The one of Ada is like the one that you wrote there. The others also have only one command each, and they look fine. But a rule gives **the program**, with all that the program can do.

Try it as Mia, without root. `less` is for reading a file. Open this one, and when you are inside, type `!id` and press Enter:

```
mia@target:~$ less /etc/passwd
```

It has answered with the name of Mia. A program for reading has started another program. (Press Enter to go back, and `q` to leave.) Now imagine it with `sudo` in front: the answer would be `root`, and in the place of `id` there would be a shell.

These are the three things to look for in a rule:

| The program can also… | Which ones | What you have given |
|---|---|---|
| open **another file** | editors such as `nano`, readers such as `less` | all the files of the machine |
| start **another program** | editors, readers, `find`, `tar` and many more | a shell of root |
| accept **the words that you want** | any rule with a `*` | whatever its options can do |

(`tar` packs a folder into one file, like a zip. Tom uses it for the copies.)

Nobody knows them all by heart. There is a public list, [GTFOBins](https://gtfobins.github.io/), with what each program of Linux can do besides its work. The strangers read it. You read it too, **before** you write a rule.

[[rule]]

## Do they need root at all?

Before you make a rule smaller, ask the other question: does this work need root?

| The work | What people write in a hurry | What is enough |
|---|---|---|
| change one file | `sudo` with an editor | the file belongs to a group, and the person is in it |
| read a record | `sudo less` | the same, only for reading |
| do one task | `sudo` with a `*` | one program that does that task and asks for nothing, with its whole path and without a `*` |

The best rule of `sudo` is the one that you delete.

You need to give a file to a group. `chgrp` changes the group of a file, and you know `chmod` for the rest:

```
chgrp  GROUP  FILE
```

Two more things that somebody has already prepared for you:

- `getent group signs` says who writes the text of the screen.
- `/usr/local/sbin/save-orders` makes the copy of the orders. Read it: it does one thing, and it does not listen to any word that you give it.

The rules are in `/etc/sudoers.d`, one file for each person. To change one, `visudo -f FILE`. To delete it, `rm`.

[[sudo]]

## A program that is always root

Mia is not on any list. And yet, look:

```
mia@target:~$ passwd --status
```

`passwd` changes your password, and passwords are in `/etc/shadow`, which only root can open. How can Mia change hers? Look at the program:

```
mia@target:~$ ls -l /usr/bin/passwd
```

```
-rwsr-xr-x  1  root  root  …  /usr/bin/passwd
   │
   └─ an s in the place of the x of the owner
```

This `s` is called **SUID** (*set user ID*): whoever starts the program, it runs as **its owner**. Here, as root. A normal Linux needs a few programs like this one. They are written with great care, and they only do one thing: `passwd` lets you change *your* password, and no other.

The danger is in the programs that somebody adds later. This looks for all of them:

```
find  /  -perm -4000  -type f
          └─ with the letter s for the owner
```

There are always some, so the list alone says little. What says a lot is **the difference with a clean day**. When this server was new, somebody made that list and kept it in `clean.txt`. Make the one of today, and compare them:

```
root@target:~# find / -perm -4000 -type f 2>/dev/null | sort > now.txt
root@target:~# diff clean.txt now.txt
```

[[odd]]

The other one is `show-log`, and `NOTES.txt` says what it is for: Mia reads the errors with it every morning. Somebody wanted to be kind. The log can be read only by root, so they made a program that is always root.

Try it as she does:

```
mia@target:~$ show-log /var/log/lantern/error.log
```

And now ask the question of the room. The program was made for that log. Does it know that?

[[prove]]

## Take the letter away

`chmod u+s` puts the `s`, and `chmod u-s` takes it away. But then Mia cannot do her work, and tomorrow somebody will give her something worse.

You have the answer in the table of before: reading a record needs a group. In Debian that group exists already, and its name is `adm`. Look at the log with `ls -l`: who may read it?

To put somebody in a group:

```
usermod  -aG  GROUP  NAME
          └─ a: add. Without this letter, the person loses all the other groups
```

(A group begins to work the next time that the person logs in. In this lab, close the tab of Mia and open it again.)

And the other program, the one that nobody knows? Nobody needs it.

[[suid]]

## What root does while you sleep

The third favour does not need anybody to ask. Look at the task, and at the program that it starts:

```
root@target:~# cat /etc/cron.d/nightly
root@target:~# cat /opt/lantern/nightly.sh
```

In **Locking Down Linux** you repaired one of these: a file that anybody could change. Here the file is right, you can look at it. But a program is like a recipe that says *now follow the other recipe*. So you have to follow the thread to the end:

```
 the task of cron ──► the program ──► each program that it starts ──► …
      who can write?      who can write?         who can write?
```

And the question goes also for **the folders**. You saw in **Who Can Do What** that the `w` of a folder means *create and delete things inside*. If root runs *everything that there is in a folder*, whoever can write in it has put a line in the agenda of root.

Go down the thread with `ls -l`. For a folder itself, and not for what is inside, `ls -ld`:

```
root@target:~# ls -ld /opt/lantern /srv/shared
root@target:~# ls -l /opt/lantern /srv/shared
```

[[task]]

To repair it, the folder has to be of root, and also **each file inside**. `chown` changes the owner, and with `-R` it does it with everything there is in the folder:

```
chown  -R  root:root  FOLDER
            │    └─ the group
            └────── the owner
```

And if tomorrow somebody in the office wants a new small job? They ask you, you read it, and you put it there. Two people have seen it, and not one.

You do not need to wait until half past three: `bash /opt/lantern/nightly.sh` does the night now.

[[jobs]]

## Somebody has already climbed

The program that nobody knew did not come alone. Somebody put it there yesterday, and only root can do that. So yesterday, **somebody was root**. Who?

There are two records. The first one has each favour that somebody asked for with `sudo`:

```
root@target:~# tail -3 /var/log/auth.log
```

The second one, the programs that started, with the user, and who called each one:

```
root@target:~# grep " root " /var/log/lantern/programs.log | tail -3
```

An editor writes. `tar` calls `gzip` to compress. Neither of them has any reason to start **a shell**. Look for a shell of root, and look at its parent: that is the moment. The record does not say which person it was. But the first record, a little before, does.

[[climbed]]

The name in a record is the name of **an account**, not of a person. It can be that person, or somebody who has their key. The next step is to ask them, with a coffee, and not to accuse them.

[[alarm]]

## The other side

Today there are two places to practise, both free:

- **TryHackMe**: [Linux Privilege Escalation](https://tryhackme.com/room/linprivesc). Do the parts of `sudo`, `SUID` and `cron`. The rest is for the next room. Look first at the label of the room, because the free ones change.
- **pwn.college**: [Program Misuse](https://pwn.college/fundamentals/program-misuse/). It has one normal program each time, with the letter `s`. The first ones are `cat`, `more`, `less`, `tail` and `head`: each one is a `show-log`. Five are enough today.

Before each exercise, ask the question of this room, and answer it yourself before you look at any list: *what else can this program do?*

[[outside]]

## What you can do now

You can read a favour of root and say what it really gives. You can make it small, or take it away, without stopping anybody's work. And you know that a shell whose parent is an editor is not an accident.

```
 sudo   ──► another file? another program? any words?        and do they need root at all?
 s      ──► the list of today against the list of a clean day
 cron   ──► the thread to the end: files, and folders too
```

Write your five lines in the notebook. These are the three doors that everybody knows. The next room is about the ones that do not come out in any list: **Climbing to Root II**.
