## People forget

You know now how to find a flaw and how to repair it. Next month, somebody who has never heard of it writes the same line again. It is not a bad colleague: people forget, and they are in a hurry.

A machine does not forget. In this room you teach one to look at **every change**, before it gets in:

```
 a change ──► is there a key in it? ──► is there a line that we know is bad? ──► it gets in
                     │ yes                          │ yes
                     └────────► NO ◄────────────────┘
```

Press **Start machine**. You have the code of the shop of Lantern:

```run
cd ~/shop
ls
```

The shop, its people and its keys are invented. The tools are the real ones.

## A folder with memory

**Git** is a program that remembers every version of a folder. Most programmers use it every day. A folder with this memory is called a **repository**, and `~/shop` is one.

Each time that somebody says *remember this*, Git makes a **commit**: a photo of the changes, with a name, a date and one sentence.

```
 commit ──► commit ──► commit ──► commit
 1 Sep      4 Sep      9 Sep      today
 └──────────── the history ────────────┘
```

`git log` shows the history, with the newest one first. With `--oneline` it uses one line for each commit:

```run
git log --oneline
```

The first word of each line is the **hash** of the commit. You met hashes in **Hashes, Keys and Certificates**: the same content always gives the same one, so it is a perfect name. Here you see only its first letters.

## What a commit says

`git show HASH` opens one commit. `HEAD` is the name of the last one:

```run
git show HEAD
```

This is another one, in pieces:

```
commit 4ad61f0…
Author: Sara Vidal <sara@lantern.example>
Date:   Tue Oct 6 11:20:41 2026 +0200

    Longer hours on Sunday

--- a/config/shop.properties
+++ b/config/shop.properties
-shop.sunday=closed            ◄── a line that was taken out
+shop.sunday=from 10 to 14     ◄── a line that was put in
```

A line that changes appears twice: the old one with `-`, and the new one with `+`. Git writes a few more lines in between, with numbers. You do not need them.

## Nothing is deleted

The shop charges cards through a company called **Quaypay**. To ask for the money, the shop sends a **key**: a long text that says *I am Lantern*. Whoever has the key is Lantern.

One day in October the key was inside the code. The same day, Nina saw it and took it out. Look for that commit in the list, and open it. What does it say?

There is a second way, for when the sentence of a commit is not so honest. `git log -p` shows **all** the changes of **all** the commits, one after another. It is long, so put it through `grep`:

```run
git log -p | grep hours
```

Then try what you find. Press **Open the website**: it is not the shop, but the panel of Quaypay, where Lantern looks after its keys. In the terminal, `curl -d "key=THE-KEY" http://localhost/try` does the same.

> You may try this key because it belongs to the company that you work for. Never do it with the key of somebody else.

[[flag]]

## First, close the door

Two months later, the key still works. Everybody who has a copy of the repository has the key: the old colleagues, a laptop that somebody lost, a robot, if one day the code was public.

So the order matters a lot:

```
 1. revoke the old key ──► it opens nothing, whoever has it
 2. make a new one      ──► and put it in a better place
 3. look at who used the old one
 4. and then, if you want, clean the code
```

To **revoke** a key is to tell its owner, here Quaypay, *do not accept it any more*. Many people begin with number 4, because it is what they see. Meanwhile, the door is open.

There are tools that write the history again without the key. They are useful, but they do not reach the copies that other people already have. For you, **a key that has been in a repository is known**.

[[enough]]

Now do it. In the panel, look for the old key of the **shop** by its last four characters, and press its button.

[[revoke]]

## Where a key lives

Code is for everybody in the team, and it is copied all the time. A key is for one program, on one machine. They need different places:

```
 repository ─── the code ───►┌──────────┐
 (the team reads it)         │  server  │   System.getenv("QUAYPAY_KEY")
 secret manager ─ the key ──►└──────────┘
 (very few people, and it writes down who takes each one)
```

- The **environment** is a list of variables that a program receives when it starts. In Java you read one with `System.getenv("NAME")`, and in a script with `$NAME`, like any other variable.
- In the shell, `export NAME=VALUE` puts a variable there. All the programs that you start later receive it.
- A **secret manager** is a program that keeps the keys of a company, encrypted. It gives each one only to who needs it. It can also change them often.

Look at `src/Payments.java`. That part is right since October:

```run
grep getenv src/Payments.java
```

[[where]]

## A dog that smells keys

You have found one key because you knew that it was there. **Gitleaks** reads the whole history and looks for everything that has the shape of a key. It knows what the keys of many companies look like. It also stops at a word such as `key`, `token` or `password` with a long text beside it that makes no sense.

```run
gitleaks git
```

Read two numbers: how many commits it has read, and how many keys it has found (*leaks*). The first one matters too. A scan that reads 0 commits also says *no leaks found*.

With `-v` (*verbose*) it shows each one:

```run
gitleaks git -v
```

| Field | What it says |
|---|---|
| `Secret` | the text that looks like a key |
| `RuleID` | the rule that found it |
| `File`, `Line` | where it is |
| `Commit`, `Author`, `Date` | when it came in, and with whom |
| `Fingerprint` | the name of this finding: commit, file, rule and line |

The dog smells, and you decide. A finding is a question: *is this a real key?* To answer it, read the lines around it, and ask the only one who knows: Quaypay.

[[second]]

## Your first commit

You are going to change the shop, so you need to know how to save a change. It takes two steps, because you choose what goes in:

```
 your folder ──── git add ───► the next commit ──── git commit ───► the history
 (you work)                    (what you choose)                    (it stays)
```

Try it with something small:

```run
echo "Night shift: you" >> team.txt
git status
git add team.txt
git commit -m "Say who works tonight"
```

- `git status` says what has changed, and what is ready for the next commit. Use it all the time.
- `-m` (*message*) is the sentence. Say what the change is for.

Look at the history again with `git log --oneline`. The first one is yours.

## Two honest endings

A finding can end in two ways, and there is no third one:

| It is | What you do |
|---|---|
| a real key | revoke it, take it out of the code, and only then close the finding |
| not a key | close the finding, and write why |

To close one, write its **fingerprint** in the file `.gitleaksignore`, in the main folder of the repository. A line that starts with `#` is a comment, and there you say why:

```
# The number of a parcel, not a key
9c1e77a0…:docs/parcels.md:generic-api-key:12
```

The fingerprint is long. You do not need to type it, because you can keep only those lines and add them to the file:

```
gitleaks git -v | grep Fingerprint | awk '{print $2}' >> .gitleaksignore
```

The drawing of Gitleaks still appears on the screen, but it does not go into the file. Then open the file with `nano` and write the comments.

There are shorter ways: to leave out the whole folder `docs`, or to turn the rule off. You know this from **Rules That Catch**: an exception is a hole that you make yourself. One day somebody will write a real key in `docs`.

[[clean]]

## A rule that understands Java

Now the second question of the drawing: the lines that we know are bad. In **When Errors Talk** you learnt that a visitor must never read the text of an exception. Is the shop clean? Look for `getMessage` in every file (`-r`, *recursive*), with the number of the line (`-n`):

```run
grep -rn getMessage src
```

Four lines. One is a comment, two write in the log, and that is right. Only one is a mistake. `grep` sees letters, and it does not know what a method is.

**Semgrep** does. It reads the code as Java does, and looks for a **pattern**: a piece of Java with holes.

| Hole | It means | Example | It finds |
|---|---|---|---|
| `...` | anything: many things, one, or none | `send(...)` | `send()`, `send(a, b)` |
| `$X` | exactly one thing, with any name | `send($X)` | `send(a)`, but not `send()` |
| `<... P ...>` | `P`, at any depth | `send(<... $X.name() ...>)` | `send("Dear " + user.name())` |

The name after `$` is yours, always in capital letters. The holes can go together. This one finds a name in **any place** between the brackets, with anything around it:

```
send(..., <... $X.name() ...>, ...)
```

## Finish the rule

The rules are written in YAML, like the ones of Sigma:

```yaml
rules:
  - id: no-names-by-mail                      ◄── the name of the rule
    languages: [java]
    severity: ERROR
    message: Do not send names. Use the number.   ◄── what your colleague will read
    pattern-either:                           ◄── OR: one of these is enough
      - pattern: send(..., <... $X.name() ...>, ...)
      - pattern: sendList($LIST)
```

Sara began one for the shop, and she did not finish it. Beside it there is a file with examples. `// ruleid:` means *the rule must find the next line*, and `// ok:` means *it must not*:

```run
cat rules/error-in-page.yml
cat -n rules/error-in-page.java
semgrep --test rules
```

Semgrep writes a lot. The `✘` of *Semgrep Code* and *Semgrep Supply Chain* are not mistakes of yours: they are advertisements for its paid products. Go to the last lines:

| It says | It means |
|---|---|
| `missed lines` | the rule should have found them |
| `incorrect lines` | the rule should have been quiet there |
| `All tests passed` | the rule does what the examples say |

If you see a long text with the word *Traceback*, Semgrep could not read your file. Look at the spaces at the beginning of the lines.

[[rule]]

> **And `e.toString()`?** You learnt that it is the same mistake. But `toString()` is everywhere in Java, almost always for a good reason, so that rule would warn all day. No rule catches everything. That is why people still read the changes of other people.

## What nobody had seen

The rule works with the examples. Now let it read the shop. `--config` says where the rules are, and then comes the folder with the code:

```run
semgrep scan --config rules src
```

[[place]]

It came in on a normal day, in a commit with a nice name. Somebody wanted to help the visitor, and everybody saw it and nobody **saw** it.

The shop already has the answer for a page that fails, `App.failed(request, e)`. It does what you built in **When Errors Talk**: the trace goes to the log, and the visitor gets a reference.

[[repair]]

## The guard at the door

You have two tools that you can run by hand, and one day you will forget. A **hook** is a script that Git starts by itself at a certain moment. The one called `pre-commit` runs **before** each commit:

```
 git commit ──► .git/hooks/pre-commit ──► ./check.sh ──► exit code 0?   ──► the commit gets in
                                                         another one?  ──► there is no commit
```

First write the check in a script of its own, `check.sh`, in the main folder of the shop:

| Command | Its exit code |
|---|---|
| `gitleaks git --staged` | looks only at what is ready for the next commit. `1` if it finds a key |
| `semgrep scan --config rules src` | **`0`, even if it finds something!** |
| `semgrep scan --error --config rules src` | `1` if it finds something |

Two more options are useful here. `--redact` tells Gitleaks not to write the key on the screen, and `--quiet` tells Semgrep to speak only when it finds something.

Remember from **Make the Shell Work for You** that the exit code of a script is the one of its **last** command. So if the first tool says no, the script has to stop there.

Then write the hook. It is a file with the exact name `.git/hooks/pre-commit`, with no ending. Git starts it from the main folder of the shop, so it only needs to call `./check.sh`. Both files need permission to run.

## Try your guard

Try to get past it before you trust it. Put a key in a file, for example the new one that Quaypay gave you, and make a commit. It has to say no. Two commands take you back:

| Command | What it does |
|---|---|
| `git restore --staged FILE` | takes the file out of the next commit |
| `git restore FILE` | puts the file as it was in the last commit. **What you wrote in it is lost** |

[[gate]]

## The guard that nobody can skip

Your guard lives in your computer, and that has two problems:

- `.git/hooks` is not part of the history. The colleague who arrives on Monday does not have your hook.
- `git commit --no-verify` makes a commit without starting it.

The code of a team lives on a server, for example GitHub, and `git push` sends your commits there. So the same check runs again on the server, and the team decides that nothing is accepted without it:

```
 your computer                                 the server
 commit ──► hook ──► check.sh      push ──►    check.sh ──► the code of everybody
             └─ fast: you know it now            └─ slower, but nobody skips it
```

For keys there is something better than looking after the `push`: **not letting it in**. GitHub calls it **push protection**. If it recognises a key in what you send, it stops the `push`. Somebody with permission can still pass it, and a key with an unknown shape is not recognised, so keep your `check.sh`.

After an incident with a key, this is what repairs the **cause**. To revoke the key repairs one case. To ask people to be careful repairs nothing: one day they will be tired.

[[skip]]

## Read a workflow

On GitHub, a file in the folder `.github/workflows` says what to do after each `push`. A new computer starts, follows the steps, and disappears. The shop has one:

```run
cat .github/workflows/check.yml
```

```yaml
on: [push, pull_request]           ◄── when
permissions:
  contents: read                   ◄── it may read the code, and nothing else
…
    steps:
      - uses: actions/checkout@3d3c42e5…  # v7.0.1   ◄── a program of other people: it brings the code
        with:
          fetch-depth: 0                             ◄── with the whole history
      - run: gitleaks git --redact                   ◄── a command, like in your terminal
      - run: ./check.sh
```

Look at what comes after the `@`. There are two ways to say which version you want:

| You write | What it is |
|---|---|
| `@v2` | a **tag**, a label that its owner can move to other code at any moment |
| `@3d3c42e5…`, with its 40 characters | the hash of a **commit**. If the code changes, the hash is another one |

In March 2025 somebody got into `tj-actions/changed-files`, a program that thousands of projects used in this way. They moved most of its tags to a commit of their own, which wrote the keys of each project in its log. The projects had not changed anything. The ones that had written the hash of an older commit received the same code as always.

This lab does it too: look at `.github/workflows` in its repository.

[[tag]]

## Who presses the button?

The check says yes. And then, when does the customer have the new version? Each company stops at a different place, and each place has its name:

```
 a change ──► joined with the rest, ──► a package that is ──► the customers
              built and tested          ready to go out       have it
 ├─ continuous integration (CI) ──┤                       │
 ├─ continuous delivery (CD) ───────────────────────┤     └─ here a PERSON presses the button
 ├─ continuous deployment (CD too!) ──────────────────────────────────┤  nobody presses anything
```

| Name | Its promise | What you need to sleep well |
|---|---|---|
| **continuous integration** | everybody joins their changes often, each day, and a machine builds and tests each one | tests that people believe |
| **continuous delivery** | what has passed is always **ready** to go out. A person decides when | a package that nobody can change after the tests |
| **continuous deployment** | what has passed **goes out** by itself, in minutes | very good checks, a small group of customers first, and a quick way back |

The whole road is called the **CI/CD pipeline**, and `check.yml` is its first piece.

A road that arrives at the customers is also a road for a thief, because the pipeline has the keys of the servers. Whoever can change `.github/workflows` has them too. So a second person reads each change of that folder, and each step has only the keys that it needs.

Four teams tell you how they work:

- **A.** *Each change is joined and tested when it arrives. If it passes, ten minutes later the customers are using it.*
- **B.** *Each of us works alone for two months. The week before the summer we put it all together, and we cry.*
- **C.** *Each change is joined and tested, and a package is left ready. On Tuesday, Vera says "now", and it goes out.*
- **D.** *Each change is joined and tested the same day. For the street, Tom prepares something by hand once a year.*

[[button]]

## Asleep and awake

All this looks at the code while it sleeps. It is called **SAST**, *static analysis*. There is a second guard, that starts the website in a test machine and knocks on it from outside: **DAST**, *dynamic analysis*. The best-known free one is [ZAP](https://www.zaproxy.org/). The first one says in which line the mistake is, and shouts too much. The second one only finds what it manages to reach. It has seen the website answer, so it is usually more sure, and it can be wrong too: check it by hand. Companies put both, and the second one only against their own test machine.

And how good is a company at all this? **SAMM** (*Software Assurance Maturity Model*), of OWASP, is a list of questions about the whole work: how you decide, design, build, test and look after a program. Each practice has a level from 0 to 3. Nobody needs a 3 in everything. You mark where you are, where you want to be in a year, and the first step.

## What you can do now

You can read the history of a repository, and close a key that has escaped in the right order. You can write a rule that understands Java. And you can put both at the door, so that nobody has to remember.

Write your five lines in the notebook. For your portfolio, put this `check.sh` in a project of your own: there are few things that a company likes more.

Next comes **Code You Did Not Write**. You look at each change of your code now. But most of the code of your program is not yours.
