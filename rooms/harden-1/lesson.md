## What nobody remembers

A server is almost never attacked through what you know. It is attacked through what everybody has forgotten:

```
 2019   a small service for a fair                ───► still on
 2022   somebody leaves the company               ───► can still log in
 2024   "give Ada all the permissions, quickly"   ───► she still has them
 today  you
```

None of these is a flaw in a program. No update repairs them. To close all that is not needed is called **hardening**.

This room has two machines, and a tab for each one:

| Tab | Who you are |
|---|---|
| `root@target` | the administrator of the server |
| `hacker@attackbox` | somebody outside. It is also the computer where Ada, the technician, works |

Press **Start machine**, and read what this server has to do:

```
root@target:~# cat README.txt
```

## A list, so that you forget nothing

Pilots have flown for twenty years, and they still read a list before each flight. Here it is the same:

```
root@target:~# cat CHECKLIST.txt
```

Yours has eight points. The best-known real ones are the **CIS Benchmarks**: one for each system, with hundreds of points. There are also programs that go through a list by themselves, such as **Lynis**.

You will work in this order:

```
 1. look at everything       (and touch nothing)
 2. change ONE thing
 3. test: does the work of every day still go on?  ──► back to 2
```

If you change ten things and the website stops, which one was it?

## Look: what is listening?

First from outside, as anybody would do:

```
hacker@attackbox:~$ nmap target
```

And now from inside, with the command that you know from **Talking to Machines**:

```
root@target:~# ss -ltnp
```

This time, look at the address before the port. It says **who can come**:

| Address | Who can reach it |
|---|---|
| `0.0.0.0:80` | anybody: it waits at all the addresses of the machine |
| `[::]:80` | the same, with the new kind of addresses (IPv6) |
| `127.0.0.1:80` | only the programs of this same machine |

`127.0.0.11` is the DNS of the lab, as always.

On a normal server, the last column tells root which program each one is. In this lab it is empty when the program belongs to another user. The names of the services are here:

```
root@target:~# station list
```

`README.txt` has the ports that this server needs. Compare.

[[extra]]

## Look: who can come in?

Each account is a line of `/etc/passwd`. The last piece is the program that starts when that person logs in. A person has `/bin/bash`. The accounts of programs have `/usr/sbin/nologin`, which only says *no*:

```
root@target:~# head -2 /etc/passwd
```

In `README.txt` you have the people who work here today.

[[leaver]]

There is something worse. Somebody chose the name of the company, `lantern`, as the password of root. Try it from outside. It asks if you trust the machine: type `yes`. Then type the password, and `exit` to come back.

```
hacker@attackbox:~$ ssh root@target
```

One guess, and the whole server is yours.

## Look: what runs by itself?

`cron` is the clock of Linux: it starts programs at their time, with nobody there. Each file of `/etc/cron.d` has one or more tasks, and each task has three parts:

```
*/10 * * * *      mia          /usr/local/bin/clean.sh
└────┬─────┘      └┬┘          └─ what it runs
every 10 minutes   as this user
```

The five places of the time are minute, hour, day, month and day of the week. `*` means *every one*, and `*/10` means *every 10*.

```
root@target:~# ls /etc/cron.d
```

When the user is `root`, there is a question: **who can change the file that it runs?** Whoever can write in it decides what root does. Look at it with `ls -l`, as in **Who Can Do What**.

[[task]]

Now you know what there is. Start to close.

## A key instead of a password

A password can be guessed from the other side of the world. A key cannot. In **Hashes, Keys and Certificates** you met the pairs of keys, and SSH can use one to know who you are:

```
 the computer of Ada                          the server
 ~/.ssh/id_ed25519       PRIVATE              /home/ada/.ssh/authorized_keys
 ~/.ssh/id_ed25519.pub   PUBLIC  ── copy ──►  one public key on each line
```

Each login has something new to sign, and only the private key can sign it. The server checks the signature with the public one. The private key never travels.

Ada works on the attack box. In the tab `hacker@attackbox`, make her pair of keys:

```
ssh-keygen  -t ed25519
             └─ the kind of key: the one that is recommended today
```

It asks two things:

1. Where to save it. Press Enter: the place that it proposes is the right one.
2. A **passphrase**, twice. It is a password that encrypts the file of the private key. On your own computer, always write one. Here press Enter twice, because the button of this room has to use the key and cannot type.

Then send the public one to the server. `ssh-copy-id` asks for the password of Ada, for the last time, and writes the line in her `authorized_keys`:

```
ssh-copy-id  USER@MACHINE
```

Test it: `ssh ada@target` now takes you in without a password. `exit` brings you back.

[[stolen]]

## The golden rule of SSH

You are going to change the door through which people come in. If you make a mistake on a server that is far away, **you** stay outside.

```
 session 1   ── stays open ──────────────────────────────────────────────►
                  change the file ─► sshd -t ─► restart
 session 2                                               can I get in? ─► yes: close 1
```

1. **Never close your session before you have opened another one.** The sessions that are open go on working when SSH starts again.
2. Before you restart, `sshd -t` (*test*) reads the settings. If it prints nothing, they are right. With a mistake in the file, SSH does not start, and nobody gets in.

In this lab you cannot stay outside: the tab `root@target` does not go through SSH. A real server has no tab like that one.

## Close the other ways in

The settings of SSH are in `/etc/ssh/sshd_config`. Each line is a name and a value. Look for these two:

| Setting | It asks |
|---|---|
| `PermitRootLogin` | may root log in? |
| `PasswordAuthentication` | may people log in with a password? |

Why not root, if a key is safe? Because `root` is nobody. When Ada logs in as `ada`, the records say who did each thing.

A service reads its settings when it starts. `station` has one more word here, `station restart NAME`. On a normal server it is `systemctl restart NAME`, and in this lab that job belongs to `station`.

Change the two values with `nano`, test them, and start `ssh` again. And then the second session: can Ada still get in?

## Two services too many

Points 1 and 2 of the list are left. They are not the same:

| | Nobody uses it | Only this machine uses it |
|---|---|---|
| Example here | the service that you found | `stock`: the website asks it |
| What to do | turn it off, with `station disable NAME` | leave it on, but only for the machine itself |

What address does a service wait at when it is only for its own machine? You have seen it in this room. The file is `/etc/lantern/stock.conf`, and `stock` has to start again to read it.

After each change, press **Open the website**, or ask for it from outside. It must still say how many lamps are left:

```
hacker@attackbox:~$ curl http://target/
```

[[doors]]

## People

**Who has left.** `usermod` changes an account. Two options close it:

```
usermod  -L  -e 1  NAME
          │   └─ the account expired a long time ago: on day 1, 2 January 1970
          └───── locks the password
```

Many people type only `-L`. Look in the home of that person with `ls -a /home/NAME/.ssh`: there is a key. With `-L` alone, the key still opens the door. When the account has expired, nothing does.

Do not delete the account today. The files in it belong to the company.

**Who has too much.** In **Who Can Do What** you saw the list of `sudo` with `sudo -l`. The rules are in files, in the folder `/etc/sudoers.d`:

```
ada   ALL=(ALL)   NOPASSWD:   ALL
 │         │          │        └─ these commands: all of them
 │         │          └────────── without asking for a password
 │         └───────────────────── as any user, root too
 └─────────────────────────────── who
```

The first `ALL`, before the `=`, means *on any machine*.

This is a rule with only one command, for another person on another server:

```
mia   ALL=(root)   NOPASSWD:   /usr/bin/systemctl restart mail
```

The program goes with its whole path, and the words after it have to be exactly those. Here, the path of `station` is `/usr/local/sbin/station`.

A mistake in these files can leave everybody without `sudo`. So people do not open them with `nano` alone:

| You type | It does |
|---|---|
| `visudo -f FILE` | opens the file in the same `nano`, and checks it before it saves. If it asks *What now?*, type `e` to go back and repair the line |
| `visudo -c` | checks all the files |

This idea is called **least privilege**: each person can do their work, and nothing else. It is not that you do not trust Ada. It is for the day when somebody steals her key.

[[people]]

## Files

Points 6 and 7. You know everything for them since **Who Can Do What**: `ls -l` to look, and `chmod` to repair.

```
root@target:~# ls -l /opt/lantern /etc/lantern
```

`stock.key` is the secret that the website shows to the `stock`. Both programs run as the user `www`. Look at who owns the file, and think who has to read it.

[[files]]

## A picture of how it must be

The server is right today. How will you know that it is still right in a month? You make a picture now, and you compare it later.

You know the tool: `sha256sum`, from **Hashes, Keys and Certificates**. One letter that changes in a file, and its hash is another one. The file `watch.txt` has the names of the files that matter:

```
root@target:~# cat watch.txt
root@target:~# sha256sum $(cat watch.txt) > good.txt
root@target:~# cat good.txt
```

Now it is ten at night, and you go home. `until-morning LIST` is a program of this lab: it lets one night pass. Look at the dates of the files before and after:

```
root@target:~# ls -l $(cat watch.txt)
root@target:~# until-morning good.txt
root@target:~# ls -l $(cat watch.txt)
```

If it says that a file has changed since you made the list, make the list again. That is what happens when you repair something later.

[[night]]

[[allows]]

On real servers, **AIDE** does this every night, with thousands of files. And the list is kept **on another machine**. Whoever is root here can change a file, and can also change your list.

With twenty servers there is another problem. You repair five settings by hand, and next month the same five are wrong again, on a new server. Each person installs them in their own way. More scans only tell you sooner.

The repair is **one secure configuration for all**, written and approved: a **baseline**. A program applies it to each new server, and puts back what has changed. An exception has a name and a date. The CIS Benchmarks are a good first version.

## What you can do now

You can take a server that has grown for years, look at it from outside and from inside, and close what is not needed without stopping the work. You can use keys instead of passwords, and you have a way of knowing if something changes.

These three things come back in any job with servers: one change and one test, least privilege, and never closing the session that you have.

Write your five lines in the notebook. Next comes **A Day in the SOC**: what happens when somebody tries those doors, and who is looking.

And if the server is not yours but rented, the doors have other names: that room is **Someone Else's Computer**. Later, when you have finished **Gate 2: Harbor**, the room **Getting a Foothold** begins where this one ends: somebody is already inside.
