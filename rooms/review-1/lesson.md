## Four eyes

It is Friday, and it is five in the afternoon. Nina has finished six files of the new shop, and she wants to put them on the street before she goes home. In this shop there is a rule: **nobody sends out their own code without somebody else reading it**. Today it is your turn.

There is no website, and there is nothing to try. There is only code, and you.

It is the work that finds the flaws that nobody finds by touching. And it is a good half of the hardest exams of this trade. You can already do it: you have met all these flaws, one by one. The new thing is to recognise them when nobody tells you which one there is.

Press **Start machine**:

```run
cd ~/shop
ls
```

There is one mistake in each of the six files: `Codes`, `Jobs`, `Orders`, `Pages`, `Papers` and `Search`. The other two, `Shop` and `Visit`, are tools that somebody has looked at already.

> Do not read from the first line to the last, as if it were a novel. After ten minutes you are looking at the letters and thinking about dinner. Go in with a question, and look for the answer.

## Where does the stranger speak?

This is the first question, always. All that comes from outside has been chosen by somebody that you do not know.

Each program has its own way of receiving things. This one has only one, and it is in `Visit`:

```run
cat Visit.java
```

There are two things there, and they are very different. `visit.sent(…)` is what the visitor **has written**. `visit.user` comes from the session, and the visitor cannot choose it.

So this gives you the list of all the doors of the program:

```run
grep -n "visit.sent(" *.java
```

[[doors]]

In other programs the doors have other names: `getParameter`, `@RequestParam`, the cookies, the headers, the files, what arrives from another API. And one that everybody forgets: **the database**, when what is in it was written by a visitor yesterday.

## The places that can hurt

Second question: *where could it do damage?* You know those places. For each one, there is something that has to be true:

| If you see | Ask |
|---|---|
| `Shop.ask(` | Is the text always the same, with a `?` for the value, which travels apart? |
| a path, `Files.` | Does it stay inside its folder? |
| a piece of HTML | Has each value gone through `Shop.escape`? |
| `Shop.run(` | Is there a shell? |

And now go **backwards**. Begin at the place that can hurt, take what goes into it, and ask *where does this come from?* Go up, line by line, until you reach one of three ends: it is written in the program, it has been looked at, or it comes from a visitor as it is.

Begin with the search:

```run
cat Search.java
```

[[search]]

Did you see another `+` in the same file? A tool that looks for a `+` inside a `Shop.ask` would shout there too. Go backwards from that one, and see how it ends.

[[fine]]

Knowing how to say *this one is right, and this is why* is worth the same as finding the bad one. Somebody who shouts at everything is not listened to for long.

## A folder has walls

The methods of this file all have some protection. So the question is not *is there any?*, but **does it do what it says?**

```run
cat Papers.java
```

Take `../` in your hand, and walk with it through each method. What is left of it in the last line? You have the table of **Reading the Wrong File**, if you need it.

[[papers]]

A list of what is allowed, such as *only letters and numbers*, is **input validation**. It is done in the server, because whoever attacks does not use your form. It makes the door narrower, but O'Brien also needs his apostrophe. So the lock is still the other one: the question and the values apart.

## Pages and programs

In the pages, follow each `%s` to its value. One by one, also the ones that seem the same:

```run
cat Pages.java
```

[[pages]]

And in this one, look for the shell. Remember that a shell is not a mistake by itself. It is a mistake when it reads something that a stranger has written:

```run
cat Jobs.java
```

[[jobs]]

## What is not there

Until now you looked for something that was wrong. The next one is more difficult, because you have to look for **something that is missing**, and no `grep` finds that.

There is a trick: compare. When several methods do similar things, they should look similar. Where one is different, ask why.

```run
cat Orders.java
```

[[orders]]

[[tool]]

## The quiet ones

In the last file there is no database, no folder and no shell. There are only three rules of **Who Are You?**, and one of them is not respected:

```run
cat Codes.java
```

[[codes]]

One more quiet one: a `try` around the permission, and a `catch` that only writes a line and goes on. If the check breaks, everybody comes in. It is **unsafe exception handling**. When something breaks, the answer must be *no*, and the visitor must not see the details.

## The box that is too small

The shop is in Java, and there is one flaw that you will not find in it. But the machine that prints the labels has a small program in **C**, an older language, and one day somebody will ask you to read that.

In Java, if you write in place 8 of an array of 8, you get an `ArrayIndexOutOfBoundsException`. C does not look. It writes in the next piece of memory, whatever was there:

```
 char name[8];          the program keeps 8 places for the name

 BEFORE     [ L  e  o  .  .  .  .  . ][ where to go back when I finish ]
              └────── name ─────────┘  └── the program needs this ────┘

 "Maximiliana Fernandez"
 AFTER      [ M  a  x  i  m  i  l  i ][ a  n  a     F  e  r  n  a  n … ]
                                       └── it is not there any more ───┘
```

This is a **buffer overflow**. A *buffer* is a box of a fixed size, and more has gone in than what fits. With luck, the program **crashes**: it stops at once. Without luck, a stranger has chosen what is written on top, and with it what the program does next.

So, when you read C, ask before each copy: **has somebody looked at the size?** `strcpy(TO, FROM)` copies until the text ends, and it never asks. `strlen` counts the letters, and C needs one more place to mark the end. Three pieces of that program:

```c
// A
char city[16];
if (strlen(sent) < 16) strcpy(city, sent);

// B
char street[32];
strcpy(street, sent);

// C
char code[8];
strncpy(code, sent, 7);      // 7 at most
code[7] = 0;                 // the mark of the end
```

The repair is in the code: look at the size, or use a language that does it alone, such as Java or Rust. But not everything can be written again, so there are guards around it:

| Guard | What it does |
|---|---|
| **stack canary** | a secret value after the boxes. If it has changed, something overflowed, and the program is stopped |
| **DEP** (or NX), *data execution prevention* | what is in the memory for **data** cannot be run as a program |
| **ASLR**, *address space layout randomization* | at each start, everything is in another place, so a stranger does not know where to point |

None of them repairs the flaw. They turn a theft into a crash. And a crash leaves a line. These are the logs of the label machine:

```
1  09:14:02  labels: printed 40 labels for order 9096
2  09:20:47  labels: request of 4096 letters in the field "street"
3  09:20:47  labels: *** stack smashing detected ***: terminated
4  09:20:49  labels: started again
```

A `segmentation fault` (or *segfault*) is the other famous line: the program touched memory that is not its own. One alone may be a simple fault. Many together, after strange and very long texts, are probably somebody trying.

[[overflow]]

## Mend it

A finding with its repair is worth double. Now you can change the files, with `nano`. The check builds the shop apart, and tries it with good visitors and with others.

Change only what is needed. Whoever reads your change on Monday has to see one idea, and not twenty lines that have moved.

[[values]]

[[rules]]

## Say it to Nina

She has worked for two weeks, and it is Friday. What you write is going to decide if next time she wants you to read her code, or if she sends it out on a Sunday night, so that you do not see it.

A good note has four pieces: **where** it is, **what somebody could do** with it, **how to repair it**, and how much it hurries. It speaks about the code, and not about the person.

[[note]]

## Your own code

Nobody has all their own code clean, and with your own you have an advantage: you know what it should do.

Take any program that you have made, of your studies or yours, in any language. It does not have to be a website. Everything that reads a file, or asks for something on the keyboard, has a stranger.

[[yours]]

## What you can do now

You can read a program that you have never seen, with four questions and in this order:

1. Where does the stranger speak?
2. Where could it do damage? And from there, backwards.
3. The protections that there are: do they do what they say?
4. What do all the others have, and this one does not?

In C there is one more, before each copy: does it fit?

There are tools that do the first two very quickly, and **Security in the Pipeline** is about them. The other two are still yours.

Write your five lines in the notebook. The next room is **Talking to the Machine**: a program that cannot tell the difference between what it is told and what it reads.
