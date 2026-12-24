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

Press **Start machine** (this one takes a little longer), and then **Open the website**.

## Finding your way around

1. Open the menu, at the top left, and choose **Explore**.
2. At the top right, choose the time: **Last 24 hours**.
3. In the box of the question, choose **Code**, so that you can write.

> If you see nothing, look at the time first. It is what goes wrong nine times out of ten, here and in any SIEM.

Each record has **labels** that say where it comes from. There are two: `job` (what kind of record it is) and `host` (which machine).

[[gadget]]

## Asking

The language is called **LogQL**, and it looks like the pipes of the shell:

```
{job="auth"}   |= "login-fail"
└────┬─────┘   └──────┬──────┘
 which records   lines that contain this, like grep
 (always first)
```

Press **Run query** or Shift+Enter.

[[locked]]

The lines look like this:

```
method=GET page=/products status=200 ip=192.0.2.114
```

This way of writing, `name=value`, is called **logfmt**. If you tell Loki, it separates the fields, and you can ask about each one:

```
{job="web"} | logfmt | status="404"
```

[[broken]]

## Counting

A number says more than a thousand lines. This is read from the inside to the outside:

```
sum by (ip) ( count_over_time( {job="auth"} |= "login-fail" | logfmt  [5m] ) )
│             │                └────────────── what ─────────────────┘ └┬─┘
│             └ how many, in each period of…                        5 minutes
└ separately for each address
```

It is `sort | uniq -c`, but at every moment. Grafana draws it: one line for each address.

[[attacker]]

[[host]]

## Let it warn you

Nobody looks at a graph at four in the morning. An alarm is **a question that is asked by itself every minute**. If there is an answer, it warns you. If there is no answer, it stays quiet.

So a good alarm is a question that has **no answer on a normal day**. You can compare numbers at the end of a question:

```
sum by (…) ( … )  > 100
```

[[alarm]]

If you want to see it working in Grafana: *Alerting → Alert rules → New alert rule*, and paste your question. In a company, the alarm would send a message to the person on call.

## Where the records live

[[keep]]

## What you can do now

You can put the records of many machines together, ask them questions, draw them, and write an alarm that people will not want to turn off.

In the next room you will write your rules in a language that works in any SIEM. Write your five lines in the notebook.
