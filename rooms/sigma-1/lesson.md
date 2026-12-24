## One rule, many systems

In **One Place for Every Log** you wrote a question for Loki. Another company uses Splunk, and another one uses Elastic. Each one has its own language, and the attack is the same.

**Sigma** is a common way of writing detection rules. You write the rule once, and a program translates it for each system. There is a public collection with thousands of rules, and people get jobs thanks to the ones they have shared there.

Press **Start machine**.

```
cd ~/rules
ls
```

There are two days of records. In one there was an attack, and in the other one everything was normal. Each line is one record in **JSON**, with the name and the value of each field:

```
head -1 attack-process.jsonl
```

```json
{"id": 0, "time": "2026-12-22T00:02:11Z", "host": "srv-03", "user": "leo",
 "parent": "/bin/bash", "program": "/usr/bin/ls", "command": "ls -la"}
```

`program` is what started, and `parent` is the program that started it.

## Reading a rule

```
cat example.yml
```

```yaml
title: The website starts a shell
logsource:
  category: process              ◄── which records to look at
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

To try a rule against the two days:

```
sigma-try example.yml         how many records match
sigma-try -v example.yml      the same, and which ones
```

`sigma-try` is a small program of this lab. In a company you would use the official one, `sigma-cli`, to translate the rule for your system.

[[example]]

## What you want to see

```
                  attack day      normal day
 a good rule          3               0
 a noisy rule         3              57       ◄── people will ignore it
 a useless rule       0               0       ◄── quiet, but blind
```

[[download]]

## Taking out what is normal

Almost every rule needs an exception. In Sigma you write another block that describes the normal case, and you take it away in the condition:

```yaml
  condition: selection and not filter
```

An exception is a hole that you make yourself. The attacker can use it too, so make it as small as you can.

[[account]]

[[leak]]

## Which rules last?

[[pyramid]]

## What you can do now

You can write a rule, prove that it finds the attack, prove that it is quiet on a normal day, and adjust it.

Those two tests are what makes the difference. Save your `leak.yml` in the notebook: it is a good piece for your portfolio. And write your five lines.
