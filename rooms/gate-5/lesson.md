## The exam of the one who reads

There is no lesson. There is a program of another company, its papers, and a month of records.

**Vega Repairs** is a workshop that mends lamps. Lantern Supplies wants to send all its customers there, and connect the two programs. Before signing, the director has a question for you: *is it safe to connect to them?*

This is an **audit**, and it is a job by itself. They give you the code, and you give back three things: what is wrong, how it is repaired, and an answer.

**The rules:**

- Your notebook, the list of commands and the earlier rooms are allowed.
- The first hint only says which rooms to look at.
- After 20 minutes without moving forward, open another hint.
- It takes about four hours. Do it in two days, and sleep in the middle: on the second day you see things. If you stop the machine, copy your `App.java` first in your notebook, because the next one begins from zero.

Press **Start machine** and then **Open the website**.

| User | Password | Who |
|---|---|---|
| `leo` | `leo-9Tq` | a customer. His repair is the 2042 |
| `mia` | `mia123` | another customer |

## Before the code

Look at the website for ten minutes, as a customer. Then close it, and think: what is there in this workshop that somebody would want, and through which door would they come?

In **Thinking Before Coding** you did it with a program that did not exist yet. Here it does, and it is good to do it first anyway. If you begin by reading, you will only look for what you find.

[[threats]]

## The program

```run
nano /srv/site/App.java
```

It is about two hundred and thirty lines, and whoever wrote them knows. You will see good things: the passwords are compared well, the pages are escaped, the owner of each repair is looked at. **There are seven mistakes**, and most of them are next to a protection that seems enough.

Use the four questions of **Reading Code for Trouble**. After each change, `restart-site`. The checks only tell you how many ways are left.

[[outside]]

[[people]]

[[rush]]

## What they did not write

The biggest part of that program was written by other people. In `/root/papers` there is the list of its libraries, and what is known about some of them:

```run
cd /root/papers
cat pom.xml
cat advisories.txt
```

Of all of them, only one has to be updated before anything is signed. Remember **Code You Did Not Write**: a version is not a decimal number.

[[library]]

## The month of the tests

The workshop has been open for a month with those seven mistakes. There are two records:

```run
head -3 /var/log/site/coupons.log
head -3 /var/log/site/photos.log
```

The first one has the hour, the address, the customer, the coupon and the status. The second one is the same as the one of **The Obedient Server**: who asked, for which address, to which machine it went, and what it was told.

[[twice]]

[[inside]]

## Without the code

In the same place as in the last exam, the level has gone up:

- [Mystery lab challenge](https://portswigger.net/web-security/mystery-lab-challenge)

Now choose the level *Practitioner*. The ones of this stage are in there: XXE, SSRF, JWT, API, assistants that obey too much. If it is about something that you do not know, ask for another one.

[[mystery]]

## The audit

[[audit]]

## What you can do now

At the beginning of this stage you repaired what somebody told you was broken. Now they give you a program that you have never seen, with its papers and its records, and you say if it can be trusted, and why.

This is what a company pays for when it asks for an audit. It is also what makes a programmer different: you read your own code with the same eyes.

Write your five lines in the notebook. If a room has cost you two hints or more here, repeat it this week. What comes after this stage is the work with whole machines, and not only with their websites. And when you want to do this with programs that are real, one of yours and one that thousands of people use, it is **Capstone Code: Real World**.
