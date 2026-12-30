## The small part is yours

In **Security in the Pipeline** you put a guard at the door: it reads every line that your team writes. But look at a normal program from far away:

```
 ┌────────┬─────────────────────────────────────────────┐
 │ yours  │  libraries: code that other people wrote    │
 └────────┴─────────────────────────────────────────────┘
```

The company Black Duck reads the code of many companies every year. It says that more than 70 % of a typical program is open source, in about a thousand pieces. A piece gets in with a few lines in a file, and nobody reads it.

Press **Start machine**. This is another program of Lantern. Every evening, it reads the orders of the website and tells the team:

```run
cd ~/shop
cat src/Shop.java
mini-mvn run
```

The program has very few lines, because six libraries do the work. Look at the `import` lines.

Now read what it prints. One line has nothing to do with the orders. Remember it: you will meet it again.

## The shopping list

**Maven** is a program that many Java projects use. You write the libraries that you want in a file, `pom.xml`, and Maven brings them:

```run
cat pom.xml
```

It is written in **XML**: each `<tag>` opens something, and `</tag>` closes it. A library that you ask for is a **dependency**, and it has three pieces:

```xml
<dependency>
  <groupId>example.web</groupId>        ◄── who makes it
  <artifactId>sunny-web</artifactId>    ◄── what it is called
  <version>2.1.0</version>              ◄── which one
</dependency>
```

Maven downloads each library from **Maven Central**, a public store on the internet. It arrives as a **jar**: one file with the compiled classes inside.

This machine has no internet. So the lab has a small imitation of Maven, with its own store:

| Here | In a real project | What it does |
|---|---|---|
| `mini-mvn tree` | `mvn dependency:tree` | shows all the libraries |
| `mini-mvn build` | `mvn package` | brings the libraries to `libs`, and compiles |
| `mini-mvn run` | | starts the program |
| `mini-mvn versions NAME` | the page of the library on the web | shows its versions, and what changed |

The libraries here are invented and very small. You will also see some famous names. Only the **name** is real: the version and the jar are from the lab.

## Who comes with whom

A library needs other libraries. They come too, and nobody asks you:

```
 pom.xml ──► sunny-web ──► sunny-http ──► north-json
             direct        transitive     transitive
             (you asked)   (they came with it)
```

A **direct** dependency is in your `pom.xml`. A **transitive** one is not. Your program has both:

```run
mini-mvn tree
```

This is how you read it, in another program:

```
[INFO] +- example.web:sunny-web:jar:2.1.0:compile            ◄── direct
[INFO] |  +- example.web:sunny-http:jar:2.1.0:compile        ◄── sunny-web brought it
[INFO] |  |  \- example.json:north-json:jar:1.3.0:compile    ◄── sunny-http brought it
[INFO] |  \- example.log:old-log:jar:1.0.2:compile           ◄── sunny-web brought it
[INFO] \- example.dates:quick-dates:jar:1.2.0:compile        ◄── direct
```

The further to the right, the further from you. To know who brought a library, read **upwards**: the first line that starts further to the left is the one.

[[count]]

## Three numbers

Most libraries give their versions three numbers. Each one is a promise:

| From `2.4.1` to | It is called | It says |
|---|---|---|
| `2.4.2` | **patch** | something was repaired. Your code stays the same |
| `2.5.0` | **minor** | there is something new. Your code stays the same |
| `3.0.0` | **major** | something has changed or has gone. You may need to change your code |

This is **semantic versioning**. Two warnings:

- It is a promise of people, and people make mistakes. Try your program after every update.
- They are three numbers, and not one number with decimals. `1.10.0` comes **after** `1.9.0`.

Take the name of any library of the tree, and look at its versions with `mini-mvn versions NAME`.

## The list of ingredients

A packet of biscuits has a list of ingredients. If you cannot eat nuts, you read it, and you do not need to open the packet.

The list of a program is called **SBOM** (*Software Bill of Materials*). It has every library, direct and transitive, with its version. From 11 December 2027, a European law, the Cyber Resilience Act, asks for one from the companies that sell digital products.

There are two well-known formats, **CycloneDX** and **SPDX**. Here you use the first one. `mini-mvn build` writes it, and Lantern keeps the ones of its four programs together:

```run
ls sbom
python3 -m json.tool sbom/shop.json > tidy.json
head -30 tidy.json
```

The file is **JSON**, a way to write data that every language can read. It is one very long line, and `python3 -m json.tool` writes it again with one thing on each line. There are only two shapes to know:

```
{ "name": "north-json", "version": "1.3.0" }     { } names with values, like a dictionary of Python
[ "one", "two", "three" ]                        [ ] a list
```

The libraries are in the list called `components`. Each one has a `purl`, an address that is the same in every tool: `pkg:maven/example.json/north-json@1.3.0`.

## Do we have it anywhere?

In December 2021 a flaw appeared in Log4j, a library of Java that writes logs. It was inside thousands of programs, almost always because another library had brought it. For many companies the first question was the slowest one: **where do we have it?**

This morning, a message arrives at Lantern:

> *Flaw in `walnut-zip`. Every version before 1.9.6 has it.*

With four SBOMs and a few lines of Python, you can answer in seconds. This is new:

| Python | What it gives you |
|---|---|
| `json.load(open("FILE"))` | the whole file, as dictionaries and lists. It needs `import json` |
| `bom["components"]` | the value of that name. Here, the list of libraries |
| `library["name"]` | the name of one library |

Type `nano who-has.py`, and copy this program. One piece is missing:

```
import json

for program in ["shop", "warehouse", "newsletter", "payroll"]:
    bom = json.load(open("sbom/" + program + ".json"))
    for library in bom["components"]:
        if ______________:
            print(program, library["version"])
```

Then read the versions that it prints with care, one number at a time.

[[who]]

## What is known to be broken

You asked about one library. A machine can ask about all of them, every day. It needs two lists:

```
 SBOM: what you have ─────────────┐
                                  ├──► the ones that are in both
 advisories: what is broken ──────┘
```

You know the advisories from **From CVE to Decision**. Here a small program of the lab, `deps-check`, does the job:

```run
deps-check sbom/shop.json
```

In a real project you use **OSV-Scanner**, **Trivy** or **Dependabot**. They are free, and their lists have the flaws of the whole world. Inside, the idea is the same as in this one, which has 30 lines of Python. You can read it with `cat /usr/local/bin/deps-check`.

*Clean* only means *nothing that is on the list*. The news of `walnut-zip` arrived this morning, and the list does not have it yet.

One of the three flaws is on the known-exploited list, and its library is not in your `pom.xml`.

[[parent]]

What you have just done, to look at which pieces a program is made of and compare them with the list of known flaws, is called **software composition analysis** (**SCA**). It is not SAST: that one reads the code that **you** wrote. SCA looks at the code that you did **not** write.

## Is the broken part used?

A library has many methods, and your program uses a few. If nobody calls the method with the flaw, nobody can reach it through your program:

```
 the flaw is in a method ──► do we call it? ──► who writes what it receives?
                                │ no                  │ a visitor
                                ▼                     ▼
                             less urgent           very urgent
```

The last line of each finding starts with the name of the method. You already know how to look for a word in a whole folder of code.

[[used]]

*Less urgent* is not *repaired*. Another library may call that method without telling you. And tomorrow a colleague may use it for the first time.

## Which one first?

Before you decide, look at what each update costs you:

- For a **direct** library, use `mini-mvn versions NAME`, and look for the first version with the repair.
- For a **transitive** one, there is nothing to change in `pom.xml`. Ask about the library **that brings it**: maybe a new version of that one already brings the good one.

Patch, minor or major? That tells you how much of your code you may have to touch.

[[first]]

## A name that is almost right

Now something different. A flaw is a mistake. The next two are not mistakes: somebody wants to get in.

On Maven Central anybody can publish, and you ask for a library **by its name**. So an attacker publishes one with a name that is almost the same as a famous one, and waits for a tired hand. This is called **typosquatting**. It happened in December 2025:

| | The group | The name |
|---|---|---|
| the real one | `com.fasterxml.jackson.core` | `jackson-databind` |
| the false one | `org.fasterxml.jackson.core` | `jackson-databind` |

Can you see it? To use a group, you show that you own the web address with that name. `fasterxml.com` belongs to the authors. Eight days before, somebody had bought `fasterxml.org`. The library was taken away an hour and a half after a security company told the store.

A wrong name can also come from an old forum, or from an AI assistant that invents a library which sounds right. So **copy the name from the page of the project**, and read it one letter at a time.

`popular.txt` has some of the famous libraries of Java, with their real group and name:

```run
head popular.txt
```

[[impostor]]

The program compiles with it, and nobody complains. Nobody even uses it: there is no `import` for it in the code.

## The same name, another content

A name can be perfect, with the right version, and the **file** can be another one. Somebody has changed it on the way, or on your own disk.

You already know the tool. The same content always gives the same hash. The authors publish the hash of each jar. Somebody at Lantern has just brought their list from the store, `published.sha256`:

```run
head -3 published.sha256
```

You compared a list like this one with `sha256sum -c` in **Hashes, Keys and Certificates**. Two details are different here:

- The list has versions that you do not have. `--ignore-missing` jumps over those.
- The list has only names of files, without a folder. So go into `libs` before you compare.

[[changed]]

And there is your strange line. This is all that somebody added to the jar:

```java
static { System.out.println("Hello from a jar that nobody has looked at."); }
```

A `static` block runs by itself, the first time that your program uses the class. This one only says hello. But it runs **inside your program**, so it can do all that your program can: read its files, its variables and its keys. Java does not ask who wrote each line.

A hash has a weak point: who gives you the list? If somebody can change the jar on that website, they can change the list too. So many programs come **signed**. It is the signature of **Hashes, Keys and Certificates**, and here it is called **code signing**:

```
 the author:   hash of the program ──► signed with their PRIVATE key ──► travels with the program
 your machine: opens it with the PUBLIC key of the author ──► is it the same hash? whose certificate is it?
```

| The signature tells you | It does not tell you |
|---|---|
| **who** signed it | that they are good people. A bad author can buy a certificate |
| that nobody has changed it **since then** | that it was clean **before** they signed it |

The second line happened. In 2020 somebody got into the place where SolarWinds builds its program, and put a door in it. Then the company signed the update, as always, and thousands of customers installed it. The signature was perfect.

So you refuse what has no signature, and what is signed by somebody you do not expect. The author keeps that key in a place where nobody can copy it. If it is stolen, the certificate is **revoked**: it is on a list of the ones that are not good any more.

## Take them out

You have two visitors that nobody invited. Each one leaves in its own way:

| | Where it is | What you change |
|---|---|---|
| the false name | in `pom.xml`, so it comes back every time | the list |
| the changed jar | only in `libs`. The list is right | the file |

`nano pom.xml` opens the list. A dependency goes from `<dependency>` to `</dependency>`, with both lines.

Then, `mini-mvn build`. Read what it says: it brings the jars that are **missing**, and it does not touch the ones that are already there. Maven does the same with what it has downloaded once.

```run
cd ~/shop
```

[[out]]

> In a real company this is not the end. Somebody changed a file on your disk: that is an **incident**. You keep a copy of the jar, you tell the team, and you change the keys that this program could read.

## The version that moves

Before you update, look at one more line of `pom.xml`. One library has a strange version:

| You write | What you get |
|---|---|
| `1.1.0` | always that one |
| `[1.0,)` | `1.0`, or **any later one**: the newest that there is today |

It looks comfortable. But look for that library with `mini-mvn versions NAME`. For the shop, today is 24 December. When did its newest version come out? Nobody at Lantern decided to use it, and nobody noticed.

An exact version is the first lock. The second one is the **hash** of each file, so that another jar with the same name does not get in. The files of npm (`package-lock.json`) keep it by themselves, and in Gradle you can turn it on. With Maven, exact versions are the least that you do.

## Update

Now repair the three flaws, and lock the version that moves. The way is always the same:

```
 change pom.xml ──► mini-mvn build ──► mini-mvn run ──► deps-check sbom/shop.json
       ▲                  │ it does not compile
       └── or your code ──┘
```

Go **one library at a time**. If something breaks, you know which one did it.

One of the three is a major version. The compiler will show you the line of `src/Shop.java` that does not work any more, and `mini-mvn versions` says what the method wants now.

[[update]]

## Two years to open a door

Sometimes the danger does not come from a stranger with a similar name. It comes from inside the project. This is a real story, of a program called **xz**. It makes files smaller, and almost every Linux has it.

| When | What happened |
|---|---|
| 2021 | An account with the name *Jia Tan* begins to help. The project has **one** maintainer, who works in his free time and without pay |
| 2022 | Other accounts complain that everything is slow, and ask for a new maintainer. He answers that it is an unpaid hobby. At the end of the year, the new account can change the code |
| 2023 | *Jia Tan* publishes the new versions |
| 24 February 2024 | Version 5.6.0 comes out with a hidden door. On some systems, it lets its owner in through SSH |
| 29 March 2024 | Andres Freund tells the world. He works on PostgreSQL, a database. His SSH was slow, 0.8 seconds and not 0.3, and he wanted to know why |

The flaw is `CVE-2024-3094`, with a CVSS of 10.0. The door was in pieces. One was in the repository, inside files that looked like tests. The line that started it was **only in the package** that people downloaded.

It was public for five weeks. It reached mostly the test versions of a few Linux systems, and not the ones that companies use, because those wait before they take something new. Nobody has proved who was behind the account.

[[xz]]

## Before you add one

A library is not only code. You also trust the people behind it, today and in three years. Five questions, five minutes:

| Ask | Because |
|---|---|
| 1. **Who** keeps it alive? | you need somebody who answers when there is a flaw |
| 2. **How many** people are they? | one tired person is a risk for them and for you |
| 3. When was the **last version**? | after years of silence, nobody will repair it |
| 4. What does it **bring** with it? | each transitive one asks the same five questions |
| 5. Can I write it in **twenty lines**? | then you do not need it |

Nina wants to add a library that turns `1234.5` into `1,234.50`. This is what its page says:

```
 cents-format 0.9.1
 people:        1
 last version:  March 2021
 it brings:     14 more libraries
 its own code:  18 lines
```

[[before]]

And if your company depends on a library that one person keeps alive for free, there is another answer: help them, or pay them.

## A machine proposes, a person decides

You have done all this by hand, once. A new flaw can appear any morning, so it needs a rhythm:

```
 every week     a machine looks for new versions ──► it proposes each change ──► check.sh ──► a person says yes
 a known flaw   the same, but today
```

On GitHub the machine is **Dependabot**. This file in your repository, `.github/dependabot.yml`, is enough:

```yaml
version: 2
updates:
  - package-ecosystem: maven
    directory: "/"
    schedule:
      interval: weekly       ◄── once a week, so that it never becomes a mountain
    cooldown:
      default-days: 7        ◄── a new version waits seven days
```

Why wait? In September 2025, somebody published poisoned versions of very popular libraries of JavaScript. They were taken away about two hours later. Whoever waited one day never saw them. Since July 2026, Dependabot waits three days, even if you do not say anything.

The updates that repair a **known flaw** do not wait.

[[wait]]

## What you can do now

You can read the tree of a program and say who brought each library. You can answer *do we have it anywhere?* in seconds. You know which update goes first, and why. And you have seen two ways to get in with a library: a name that is almost right, and a file that is not the one of its authors.

Write your five lines in the notebook. For your portfolio, put a `dependabot.yml` in a project of your own, and read the first change that it proposes before you say yes.

Next comes **Containers Are Not Walls**. You know what comes inside a program now. A container brings a whole small Linux around it, and you did not write that either.
