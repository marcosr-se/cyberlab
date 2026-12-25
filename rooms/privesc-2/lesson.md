## Everything is closed, and somebody climbs

You have done in the **warehouse** what you learned in **Climbing to Root I**. No rule of `sudo` gives too much, there is no strange letter `s`, and the tasks of the night belong to root to the end of the thread.

And yet, the company has paid somebody to test it. They sat down as Mia, the intern, and wrote:

> *I was root in ten minutes. By four different ways.*

There is no list for these four. They are not favours that somebody has given. They are **things that somebody has left**:

```
                    ┌── a password in an old file
 mia  ──────────────┼── a program that trusts everybody who is inside      ───► root
                    ├── a piece of root, stuck to a file
                    └── a folder where root looks first
```

Press **Start machine**. The tabs are the same as before: `root@target` to repair, and `mia@target` to look at the machine as they did.

```
root@target:~# cat NOTES.txt
```

## Passwords that nobody remembers

A programmer writes a password in a script *only for today*. The script works, everybody is happy, and it stays there for years. Nobody remembers it, but any account can read it.

To look for them you do not need any special program. `grep` goes through whole folders with `-r`, and `-i` ignores capital letters. Do it **as Mia**, because what matters is what she can see:

```
mia@target:~$ grep -ri password /opt /srv /etc/lantern 2>/dev/null
```

Not everything that comes out is a password. There are rules about passwords, examples to copy, and the name of a file. Read each line, and ask: *would this open something?*

[[secret]]

What do you do now? Most people delete the file, and that is half of the repair. Somebody may have read it on any day of these years. So the order is:

| | |
|---|---|
| 1 | **Change the password.** The old one stops working, for everybody who has it |
| 2 | Take the file away, or leave it so that only root can read it |
| 3 | Look for where else you used the same password |

`passwd NAME` changes the password of somebody else, if you are root. While you type, nothing appears on the screen: it is normal.

[[rotate]]

## Only for inside

In **Locking Down Linux** you learned that a service at `127.0.0.1` can be reached only by the machine itself. That was a good repair, and it still is. But remember who we are talking about today: **somebody who is already in the machine**.

```
mia@target:~$ ss -ltn
```

Port 80 is the website. And there is another one, only for inside. Ask it what it is:

```
mia@target:~$ curl http://127.0.0.1:9090/
```

It shows the notes of the day, and it does not ask who you are. *Why should it? Only our people are here.* The programmer thought that `127.0.0.1` is a door with a lock. It is only a door that opens on the inside.

That alone would not be serious, because anybody can read the notes. So the important question is another one. When you ask for a file, **who opens it?** As root, look at the owner of that process:

```
root@target:~# ps aux | grep Panel
```

[[inside]]

## A program with a small user

The panel only shows notes that anybody may read. It has no reason to be root. Then why is it? Because the person who started it was root, and a program that you start is you.

`runuser` starts a program as somebody else, and only root can use it:

```
runuser  -u NAME  --  PROGRAM …
              └─ as this user
```

Try it with one that only says who it is:

```run
runuser -u panel -- id
```

There is a user `panel` already, that nobody has ever used. Its account cannot log in and it owns nothing: exactly what a program needs.

How `station` starts each service is in `/etc/station/services`, one file for each one. `exec` only means *and now be this program*:

```run
cat /etc/station/services/panel
```

Write `runuser -u panel --` in its place, between `exec` and `java`, and then `station restart panel`. On a normal server it is a line of its file, `User=panel`, and it does the same.

You have not repaired the page: it still opens whatever people ask for. But now, whatever it opens, **Mia could have opened it herself**. A favour from somebody who has nothing is not a favour.

[[panel]]

## Root, cut into pieces

The website of the warehouse needs one thing of root: the ports below 1024 are only for root. In the old days, the whole website was root for that. Today, Linux can cut the power of root into some forty pieces, called **capabilities**, and give only one to a program:

| The piece | What it allows |
|---|---|
| `cap_net_bind_service` | to open a port below 1024 |
| `cap_net_raw` | to make packets by hand, as `nmap` does |
| `cap_dac_override` | to read and write any file: the permissions do not count |
| `cap_setuid` | to become any other user |

It is a very good idea, when somebody chooses the right piece. Look at the last two again. Who can read and write **any** file can also write the list of `sudo`.

[[pieces]]

These pieces are written on the file of the program, and `ls -l` does not show them. That is why everybody forgets them. `getcap` finds them:

```run
getcap -r / 2>/dev/null
```

There are two. For each one, the same questions as always: what is it for, what else can it do, and does that work need it? `NOTES.txt` says who uses each program.

`setcap -r FILE` takes the pieces away from a file.

[[caps]]

## The folder that goes first

When you type `ls`, the shell looks for a file with that name. Where? In a list of folders, from left to right, and it takes **the first one** that it finds. The list is in a variable, `PATH`:

```run
echo $PATH
```

On a clean machine they are all folders of root. Here there is one more, at the beginning. `NOTES.txt` says what it is for. Now look at who can write in it:

```run
ls -ld /srv/tools
```

Think about it for a moment. Anybody in the office can put a program there and give it **any name**. For example, the name of something that you type twenty times a day. They do not need to break anything. They only have to wait until root sits down.

`type -a NAME` says all the places where the shell finds that name, and the first one is the one that you get:

```
type -a cat
```

[[trap]]

It has been there since before you arrived. Look at what it has been doing while you worked in this room. (If you have not used that command yet, there is nothing. Use it once, and look again.)

```
cat /var/tmp/.thanks
```

In this lab it only writes a line. You have been root, you have typed a normal command, and a program of somebody else has run with all your power. There was nothing strange on the screen.

The repair has two parts: only root writes in the folders where root looks for programs, and the folder of the office goes at the end, or nowhere. The line that adds it is in `/etc/profile.d/tools.sh`. In it, `$PATH` is the list that there was before. (The list is read when you log in: open the tab again to see the change.)

[[path]]

## What it looks like from outside

You have asked four questions, one by one, and have thought about each answer. A stranger does not think so much. There are programs such as **LinPEAS** that ask some hundreds of questions in two minutes, and paint in red what looks good. You will see it in the exercises.

That makes a lot of noise, if somebody listens. This is what each person started yesterday:

```run
tail -4 /var/log/lantern/programs.log
```

The first idea is to count who has started more programs:

```run
cut -d' ' -f2 /var/log/lantern/programs.log | sort | uniq -c
```

And it is a bad idea. Tom has copied his photos, one by one: a hundred times the same thing. Somebody who looks around does the opposite: **a few times, many different things**.

So take the user and the name of the program (words 2 and 5 of each line), remove the repeated lines with `sort -u`, and count what is left for each person.

[[looker]]

[[list]]

## The other side

- **TryHackMe**: go back to [Linux Privilege Escalation](https://tryhackme.com/room/linprivesc), and do the parts about *Capabilities* and *PATH*. Now you can also do its last part, *Capstone Challenge*, which does not tell you which way it is.
- If you want more, [Linux PrivEsc Arena](https://tryhackme.com/room/linuxprivescarena) has many ways, one by one. As always, look first at the label of the room: the free ones change.

In the one without a guide, do not begin with a program that asks everything. Begin with your own list, the one that you have just written. The program is for later, to see what you have forgotten.

[[outside]]

## What you can do now

You can look at a machine as the smallest of its users, and see what somebody has left behind: a password, a program that trusts everybody inside, a piece of root on a file, and a folder that goes first. For each one you know a repair that nobody notices in their work.

And you know why these two rooms go before any attack from outside. Sooner or later, somebody gets in as `www`. What happens next depends on this.

Write your five lines in the notebook. Until now, everything was inside one machine. The next room looks again at the network, where many companies have a folder and a database open for everybody: **Old Services, Open Doors**.
