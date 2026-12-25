## Wait before you touch anything

Until now, the attack had finished when you arrived. Today it is still there: while you read this, a program that nobody knows is running on the server.

The first thing you will want to do is to delete it. **Wait.** Responding well has an order, and people learnt it by making mistakes:

```
 1 PREPARE   2 IDENTIFY    3 CONTAIN     4 CLEAN       5 RECOVER    6 LEARN
             what is it?   it must not   take it all   back to      so that it does
             how did it    get worse     out           work         not happen again
             get in?
```

| If you skip… | What happens |
|---|---|
| identify | you close one door, and there were three |
| contain | they see you cleaning, and they hurry |
| clean | they come back tomorrow |
| learn | they come back next year |

Press **Start machine**. Today you are `root`: be careful. Read what Ada has left for you:

```run
cat ~/README.txt
```

## Identify: how did they get in?

`/var/log/auth.log` looks like the one in **What Happened Last Night**, with another way of writing the date.

There is one new thing. With SSH, a person can log in without a password, with a pair of keys like the ones in **Hashes, Keys and Certificates**. The server keeps the public key, and the person keeps the private one:

| The log says | How they logged in |
|---|---|
| `Accepted password for …` | with a password |
| `Accepted publickey for …` | with a key. The end of the line has the name of the key |

[[entry]]

[[when]]

## Identify: what did they leave?

The same file says what they did next, because `sudo` writes it all down. What comes after `COMMAND=` is what they typed:

```run
grep sudo: /var/log/auth.log
```

Write that list in your notebook. You will cross things out later.

One thing is not on it, because it did not need `sudo`: the program that is running now.

```run
ps aux | grep /var/tmp
```

You will see that folder in more than one line. The last one is your own `grep`, and `flock` and `bash` are normal programs of Linux. The strange thing is the **file** that they are running.

## Keep the evidence

You are going to change the machine. Before that, save what you will need later to understand it. Remember **What the Disk Knows**: a copy, and its hash.

You have everything for this since **First Shell**: `mkdir` makes the folder, `cp` copies, and `>` saves in a file what a command prints. And `sha256sum` accepts several files at once.

[[evidence]]

## Contain: close the door

To contain is to stop it from getting worse, **quickly**, even if it is not elegant: to lock an account, to block an address, to disconnect a machine from the network. It is what you do in the first ten minutes.

`passwd` changes the password of an account. With `-l` (*lock*), it locks it:

```
passwd -l NAME
```

It answers that something has *changed*: that is the lock. Nobody can log in with that password any more. The account is still there, and its programs go on working.

[[contain]]

## Clean: what would bring them back?

If you leave one thing behind, everything else was for nothing. So look at each thing on your list before you delete it.

**The scheduled task.** Each file in `/etc/cron.d` has tasks for `cron`, the clock of Linux:

```run
cat /etc/cron.d/clean-cache
```

```
* * * * *     printer-svc     flock -n …/lock …/helper
└──────┘      └─────────┘     └──────────────────────┘
every minute  as this user    the command
```

`flock -n` starts the program only if it is not running already. So think: what happens if you stop the program, and this task is still there?

**The keys.** This file has one line for each key that can log in as `root`. The end of the line says whose it is:

```run
cat /root/.ssh/authorized_keys
```

## Clean: take it all out

| Command | What it does |
|---|---|
| `userdel -r NAME` | deletes an account and its folder |
| `pkill -f TEXT` | stops the programs that have that text in their command |
| `rm -r FOLDER` | deletes a folder and everything inside it |

`userdel` may say *mail spool … not found*. It only means that the account had no mail.

For one file, you have the `rm` of **First Shell**. To take one line out of a file, open it with `nano`, go to that line and press **Control+K**.

[[clean]]

Wait for a minute and look again with `ps`. If the program is back, you have missed something.

## Recover: the right copy

A **backup** is only useful if it is from before the problem. If the attacker had been there for a month, the backups of that month have the attacker inside.

`diff` compares two files, and prints only the lines that are different. Try it with the first two nights:

```run
ls /srv/backup
diff /srv/backup/2026-12-18/App.java /srv/backup/2026-12-19/App.java
```

`<` is a line of the first file, and `>` is a line of the second. That night only the price changed: a normal day.

Attackers like to add a line to a page. In HTML, `<script src="…">` brings a program from that address and runs it in the browser of every visitor.

[[backup]]

`restart-site` compiles the website and starts it again. To see the result, press **Open the website**, or ask for the page with `curl http://localhost/pay`. (`localhost` is this same machine.)

[[recover]]

## Learn: tell it

The page for paying had a program that did not belong to you. That is not only a technical problem: there are people whose data may have been stolen.

In Europe, the **GDPR** obliges the company to tell the data protection authority within **72 hours** of knowing about it, unless it is unlikely to be a risk for people. If the risk is high, it also has to tell the people affected.

This is not decided by the technician. But the clock starts when you say *I have found something*, so say it soon.

[[hours]]

[[report]]

## What you can do now

You have handled an incident from the beginning to the end: you kept the evidence, closed the ways in, cleaned up in the right order, recovered from the right copy, and explained it.

This report is one of the best pages that you can have in a portfolio. Save it, and write your five lines in the notebook. After this comes **Who Is Out There**: who they are, and who will be next.
