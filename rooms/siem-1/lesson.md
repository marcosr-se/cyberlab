## Too many files

In **What Happened Last Night** you had three files from one machine. A company has hundreds of machines. Nobody can go to each one with `grep`.

The solution is to send all the records to one place. That place is called a **SIEM** (*Security Information and Event Management*), and it is the screen that a defence team looks at all day.

```
 web-1   ──┐
 web-2   ──┤
 files-1 ──┼──►  one place  ──►  you ask questions
 mail-1  ──┤                ──►  it warns you by itself
 kitchen ──┘
```

There are many: Splunk, Elastic, Microsoft Sentinel, Wazuh. Here you will use **Loki**, which keeps the records, and **Grafana**, which shows them. They are free, many companies use them, and they fit in your computer. The names change from one to another, and the questions are the same.

Press **Start machine** (this one takes a little longer), and then **Open the website**. That website is Grafana.

## Finding your way around

1. Open the menu, at the top left, and choose **Explore**.
2. At the top right, choose the time: **Last 24 hours**.
3. On the right, above the box of the question, choose **Code**, so that you can write.

> If you see nothing, look at the time first. It is what goes wrong nine times out of ten, here and in any SIEM.

Each record has **labels** that say where it comes from. There are two: `job` (what kind of record it is) and `host` (which machine).

To see the values of a label, press **Label browser**, above the box, and then the name of the label.

[[gadget]]

## How does a record get here?

You cannot install a program on a coffee machine. So there are two ways to bring the records:

| | **Agent** | **Agentless** |
|---|---|---|
| How | a small program lives **inside** each machine, and sends | nothing is installed. The machine sends what it already knows how to send, or somebody comes in from outside and asks |
| It sees | almost everything, also when the laptop is in a hotel | only what the machine wants to tell, or what was there when you asked |
| It costs | hundreds of programs to install and update | sometimes, an account that opens many machines: look after it well |
| Choose it for | servers and laptops | printers, network boxes, machines of somebody else |

The language that almost everything speaks is **syslog**. Each line says which part is talking, the **facility** (`mail`, `auth`, `cron`…), and how bad it is, the **severity**. Careful: the **lowest** number is the worst.

```
  0 emergency   1 alert    2 critical        3 error
  4 warning     5 notice   6 informational   7 debug
```

By habit it goes to port 514 with UDP: without encryption, and without knowing if it arrived. On the way, somebody can read it, change it or invent it. That is why it is sent with **TLS**, on port 6514.

The boxes of the network also speak **SNMP**, a language to say *how I am*. Normally a program asks them every few minutes. When something cannot wait, the box speaks first: that message is an SNMP **trap**, and it goes to port 162.

[[send]]

## Ask a question

The language is called **LogQL**, and it looks like the pipes of the shell:

```
{job="auth"}   |= "login-fail"
└────┬─────┘   └──────┬──────┘
 which records   lines that contain this, like grep
 (always first)
```

Write it in the box of Grafana, and not in the terminal. Then press **Run query** or Shift+Enter. The lines of `auth` look like this:

```
event=login-fail user=ada ip=10.20.0.14
```

Click on a line to open it: below, you will see its labels.

[[locked]]

## Ask about one field

The lines of the website look like this:

```
method=GET page=/products status=200 ip=192.0.2.14
```

This way of writing, `name=value`, is called **logfmt**. If you tell Loki, it separates the fields, and you can ask about each one:

```
{job="web"} | logfmt | status="404"
```

[[broken]]

A real SIEM does this work when the record arrives. The piece that cuts each line into fields is the **parser**, and it knows only one shape. Two things go wrong:

| What you see | What has happened | The repair |
|---|---|---|
| the lines still arrive and you can find the text, but the field is empty | the program was updated and writes in another way. **The parser does not understand the new shape** | change the parser. Then try the rules that use that field |
| a question about one address finds only half of the sources | one source calls it `ip`, and another one calls it `client` | give both the same name when they arrive |

The second repair is called **normalization**. There are public lists of common names, such as **ECS**, of Elastic, where that field is always `source.ip`. Then one rule works for every source, and nobody has to remember the names.

A rule on an empty field gives no error. It is silent, and that looks like a quiet day.

## Counting

A number says more than a thousand lines. This is read from the inside to the outside:

```
sum by (ip) ( count_over_time( {job="auth"} |= "login-fail" | logfmt  [5m] ) )
│             │                └────────────── what ─────────────────┘ └┬─┘
│             └ how many, in each period of…                        5 minutes
└ separately for each address
```

It is `sort | uniq -c`, but at every moment. Grafana draws it: one line for each address. To know whose line it is, move the mouse over it, or look at the list below the drawing.

[[attacker]]

## From a mountain to its lines

You will want to see that drawing again tomorrow. A page with several drawings that are always up to date is a **dashboard**:

1. In Explore, with your drawing on the screen, press **Add** (and, if a menu opens, **Add to dashboard**). Choose a new one, and open it.
2. Look at the time, at the top right: **Last 24 hours**. Then save it, with a name.

A dashboard says **when** something was strange. It does not say what. So go down to the lines:

1. Drag the mouse over the mountain, from one side to the other. Now you only see those minutes.
2. In the corner of the drawing there is a menu with three dots. Choose **Explore**.
3. Take the count away, and leave only `{job="auth"} |= "login-fail"`.

[[peak]]

[[host]]

Three things show the same numbers, and they are not for the same moment:

| | Who begins | It answers |
|---|---|---|
| **dashboard** | you look at it | *how are we now?* |
| **alert** | it calls you | *somebody has to come* |
| **report** | it arrives every Monday | *how was the week?*, for Vera, the director |

## Let it warn you

Nobody looks at a graph at four in the morning. An alarm is **a question that is asked by itself every minute**. If there is an answer, it warns you. If there is no answer, it stays quiet.

So a good alarm is a question that has **no answer on a normal day**. You can compare numbers at the end of a question:

```
sum by (…) ( … )  > 100
```

Try your question in Grafana first. When it works, copy it and paste it in the terminal, in `nano ~/alarm.txt`.

[[alarm]]

If you want to see it working in Grafana: *Alerting → Alert rules → New alert rule*, and paste your question. In a company, the alarm would send a message to the person on call.

## Two halves of a story

Somebody logs in from outside. It happens every day. Somebody makes a rule in their mailbox that hides emails. That happens too. The same person does the first thing and, four minutes later, the second one: now it is a story.

To join events of different places that have something in common, such as a person, an address or a few minutes, is called **correlation**. One machine alone cannot do it, because each half lives in a different file:

```
  auth   login-ok   user=X   from outside ──┐
                                            ├─ same user, in 10 minutes ──► ONE alert
  mail   new-rule   user=X ─────────────────┘
```

These lines are from another day at Lantern. You know from **A Day in the SOC** that the addresses with `10.` are inside:

```
1  09:02  auth  login-ok  user=mia   ip=10.20.0.14
2  09:05  mail  new-rule  user=mia
3  09:20  auth  login-ok  user=tom   ip=203.0.113.80
4  09:22  mail  new-rule  user=omar
5  09:26  mail  new-rule  user=tom
6  09:40  auth  login-ok  user=nina  ip=203.0.113.9
7  10:55  mail  new-rule  user=nina
```

[[join]]

## Where the records live

The records of a machine tell everything that an attacker did there. So one of the first things that many attackers do is to delete them.

[[keep]]

And they cannot all stay in the SIEM for ever, because each day there costs money. So the old ones go to an **archive**:

| | In the SIEM | In the archive |
|---|---|---|
| For what | searching **now**, and alarms | a case of last year, or a law that says *keep them* |
| Price | expensive | cheap |
| To read them | seconds | minutes or hours: first you have to bring them back |

It is not the same as a **backup**. A backup is a second copy of something that you still use, for the day when you lose it. An archive is the **only** place of something that you do not use any more. So it needs to be closed (nobody changes it), it needs a date for deleting it, and once a year you try to read something from it.

## What you can do now

You can put the records of many machines together, ask them questions, draw them, go from a drawing to its lines, join two halves of a story, and write an alarm that people will not want to turn off.

Write your five lines in the notebook. Next comes **Rules That Catch**: you will write your rules in a language that works in any SIEM.
