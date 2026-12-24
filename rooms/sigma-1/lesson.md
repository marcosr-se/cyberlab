## One rule, many systems

In **One Place for Every Log** you wrote a question for Loki. Another company uses Splunk, and another one uses Elastic. Each one has its own language, and the attack is the same.

**Sigma** is a common way of writing detection rules. You write the rule once, and a program translates it for each system:

```
                 ┌──►  Loki
 one Sigma rule ─┼──►  Splunk
                 └──►  Elastic
```

There is a public collection with thousands of rules, and people get jobs thanks to the ones they have shared there.

Press **Start machine**, and look at what you have:

```run
cd ~/rules
ls
```

## The records

There are two days of records. In one there was an attack, and in the other one everything was normal. Each line is one record in **JSON**, a way of writing the name and the value of each field:

```run
head -1 attack-process.jsonl
head -1 attack-web.jsonl
```

The files with `process` have the programs that started on the servers. This is one record, cut in two so that it fits:

```json
{"id": 0, "time": "2026-12-22T00:02:11Z", "host": "srv-03", "user": "leo",
 "parent": "/bin/bash", "program": "/usr/bin/ls", "command": "ls -la"}
```

| Field | What it has |
|---|---|
| `program` | the program that started |
| `parent` | the program that started it |
| `command` | the whole command, with its options |

`/bin/sh` appears a lot: it is another shell, simpler than `bash`.

The files with `web` have the visits to the website. You know their fields: `address`, `method`, `page` and `status`.

## Reading a rule

```run
cat example.yml
```

```yaml
title: The website starts a shell
description: A website shows pages. It has no reason to open a terminal.
logsource:
  category: process              ◄── which records: process or web
detection:
  selection:                     ◄── a name that you choose
    parent|endswith: '/java'     ◄── this…
    program|endswith:            ◄── …AND this
      - '/sh'                    ◄──     this one…
      - '/bash'                  ◄──     …OR this one
  condition: selection           ◄── when to warn
level: high
```

In Java it would be:

```java
parent.endsWith("/java") && (program.endsWith("/sh") || program.endsWith("/bash"))
```

| In the rule | It means |
|---|---|
| lines one under the other | **and**: all of them |
| a list with `-` | **or**: any of them |
| `field: value` | is equal to |
| `field\|contains`, `\|startswith`, `\|endswith` | contains, starts with, ends with |

It is written in **YAML**. What is inside something has **two more spaces** at the beginning of the line. Always spaces, and never the Tab key.

## Try it on the two days

| You type | You get |
|---|---|
| `sigma-try RULE.yml` | how many records match, on each day |
| `sigma-try -v RULE.yml` | the same, and which ones |

`sigma-try` is a small program of this lab. In a company you would use the official one, `sigma-cli`, to translate the rule for your system.

[[example]]

What do you want to see?

```
                  attack day      normal day
 a good rule          3               0
 a noisy rule         3              57       ◄── people will ignore it
 a useless rule       0               0       ◄── quiet, but blind
```

## Finish a rule

After getting in, attackers often bring their own programs, and later take your data out. They use normal commands for that. You know `curl` from **How the Web Talks**:

| Command | What it does |
|---|---|
| `curl -o FILE ADDRESS` | brings something, and saves it in that file (*output*) |
| `wget ADDRESS` | another program that downloads and saves |
| `curl -T FILE ADDRESS` | the other way round: it **sends** the file out (*transfer*) |

They like to save things in `/tmp/`, the folder for temporary files, because every user can write there. See it in the records:

```run
grep '/tmp/' attack-process.jsonl
```

`download.yml` is half written. In YAML, what comes after a `#` is a comment, as in Python. Open it with `nano`, and write your values in place of the comments.

[[download]]

## Taking out what is normal

Almost every rule needs an exception. You write a second block that describes the normal case, at the same level as the first one, and you take it away in the condition. This rule looks for shells, except the ones that `cron` starts:

```yaml
detection:
  selection:
    program|endswith: '/sh'
  filter:
    parent: '/usr/sbin/cron'
  condition: selection and not filter
```

An exception is a hole that you make yourself. The attacker can use it too, so make it as small as you can.

[[account]]

## A rule of your own

Nobody starts from an empty file. Copy a rule that works, and change the copy. `cp` can also give the copy another name, in the same folder: `cp OLD.yml NEW.yml`.

Two details:

- A number, such as a status, goes without quotes.
- Never write the same `field|…:` twice in one block, because YAML keeps only the last one. Write two blocks with different names, and join them: `condition: one and two`.

[[leak]]

## Which rules last?

An attacker who is discovered changes something and comes back. Some things are easy to change, and others are not.

[[pyramid]]

## What you can do now

You can write a rule, prove that it finds the attack, prove that it is quiet on a normal day, and adjust it. Those two tests are what makes the difference.

Save your `leak.yml` in the notebook: it is a good piece for your portfolio. Before you publish it, change the names, because this lab uses short ones:

| Here | In real Sigma |
|---|---|
| category `process` | `process_creation` |
| `program`, `parent`, `command` | `Image`, `ParentImage`, `CommandLine` |
| category `web` | `webserver` |
| `page`, `status` | `cs-uri-stem`, `sc-status` |

Write your five lines too. Next comes **The Attack in Packets**: the same kind of attack, seen from the network.
