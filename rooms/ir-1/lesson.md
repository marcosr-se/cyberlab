## This is not an exercise with old files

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

Press **Start machine**, and read what Ada has left for you:

```
cat ~/README.txt
```

## Identify

[[entry]]

[[when]]

Now you know how they got in. The same file says what they did next, because `sudo` writes it all down:

```
grep sudo: /var/log/auth.log
```

## Keep the evidence

You are going to change the machine. Before that, save what you will need later to understand it. Remember **What the Disk Knows**: a copy, and its hash.

To see what is running, with its full path:

```
ps aux | grep /var/tmp
```

[[evidence]]

## Contain

To contain is to stop it from getting worse, **quickly**, even if it is not elegant: to lock an account, to block an address, to disconnect a machine from the network. It is what you do in the first ten minutes.

[[contain]]

## Clean

If you leave one thing behind, everything else was for nothing. That is why you make a list before you start, and you cross things out.

| Order | What it does |
|---|---|
| `userdel -r name` | deletes an account and its folder |
| `pkill -f text` | stops the programs that have that text in their order |
| `rm -r folder` | deletes a folder with everything in it |

`/root/.ssh/authorized_keys` has one line for each key that can get in as `root` with no password. The end of each line says whose it is.

[[clean]]

Wait for a minute and look again with `ps`. If the program is back, you have missed something.

## Recover

A **backup** is only useful if it is from before the problem. If the attacker had been there for a month, the backups of that month have the attacker inside.

`diff` compares two files, and prints only the lines that are different:

```
diff one.java other.java
```

[[backup]]

[[recover]]

## And now, tell it

The page for paying had a program that did not belong to you. That is not only a technical problem: there are people whose data may have been stolen.

In Europe, the **GDPR** obliges the company to tell the data protection authority within **72 hours** of knowing about it, unless it is unlikely to be a risk for people. If the risk is high, it also has to tell the people affected. This is not decided by the technician. But the clock starts when you say *I have found something*, so say it soon.

[[hours]]

[[report]]

## What you can do now

You have handled an incident from the beginning to the end: you kept the evidence, closed the ways in, cleaned up in the right order, recovered from the right copy, and explained it.

This report is one of the best pages that you can have in a portfolio. Save it, and write your five lines. After this comes **Gate 4**.
