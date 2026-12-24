## Before you touch anything

In this lab you will break into machines. They are **yours**: they live inside your computer, they cannot reach the internet, and they are built to be broken.

The same actions against somebody else's machine can be a crime. So this comes first.

## One question decides everything

```
              Do I have permission, in writing,
              for THIS machine and THIS kind of test?
                     │                     │
                    YES                    NO
                     │                     │
                  go ahead              stop here
```

**Permission** means that the owner agreed before you started. It can come in three ways:

| Where | Why you may |
|---|---|
| This lab | The machines are yours |
| Training platforms, such as TryHackMe or PortSwigger | Their rules allow it, on their practice machines |
| A bug bounty or a paid test | A document says what you may test |

A **bug bounty** is a programme in which a company invites people to look for **flaws** (mistakes in its security) and may pay for them.

> **What the law says in Spain.** Article 197 bis of the Criminal Code punishes entering a system without authorisation by getting past its security measures. A password is a security measure, even a weak one. The penalty is 6 months to 2 years in prison. It does not require any damage, or that you copy anything. Good intentions are not a written exception.
>
> This is a summary, not legal advice.

[[permission]]

## Scope: the exact list

The **scope** is the list of what you are allowed to test. Think of a plumber: you let them into the kitchen. That does not let them open your bedroom.

[[scope]]

## What we protect

All of security tries to protect three things. The initials are easy to remember: **CIA**.

| Goal | The question | An example of losing it |
|---|---|---|
| **C**onfidentiality | Who can read it? | Somebody reads your medical history |
| **I**ntegrity | Is it still true? | Somebody changes your blood type |
| **A**vailability | Can I use it when I need it? | The hospital's computers will not open it |

Every attack in this lab breaks at least one of the three. Every fix protects at least one.

[[cia]]

## How a room works

```
 LEARN  →  ATTACK  →  WHY  →  FIX  →  DETECT  →  NOTE
```

1. **Learn.** A short explanation, with a drawing when it helps.
2. **Attack.** You try it on the machine. A **flag** is a piece of text such as `FLAG{3f9a…}`: finding it proves that you got there.
3. **Why.** You write what made it work, in your own words.
4. **Fix.** You repair the machine. The lab uses it normally and then attacks it again.
5. **Detect.** You find your own attack in the records of the machine.
6. **Note.** You write five lines in the notebook.

The first rooms do not have all six parts. You need the basics first.

**When you are stuck**, try for 15 or 20 minutes. Then open a hint. Each hint costs a few points, and that is fine: points are not the goal.

**When you finish a room**, it will come back after 2, 7 and 30 days as a short review without hints. The machine will be different, so you cannot answer from memory.

## Your notebook

At the end of every room, write five lines:

1. What was the idea?
2. Which step mattered most?
3. Why did it work?
4. How is it fixed?
5. What confused you?

Line 5 is the most useful one, both for you and for improving the lab.

[[own-words]]

## What you can do now

You can say when you may attack something, what a scope is, and what the three letters of CIA protect.

Write your five lines in the notebook, below. Next comes **First Shell**: how to talk to a machine that has no screen and no mouse.
