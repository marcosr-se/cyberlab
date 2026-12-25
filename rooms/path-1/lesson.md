## A link with a mistake

Nina works in the office of Lantern Supplies. This morning she wanted to send a customer the link of a manual. She wrote it by hand, she made a mistake, and she got this page:

> **Prices for shops. Only for the team**
> Reading lamp: 14 euros · Barometer: 61 euros

That page is not on the website. Nobody has ever put a link to it. But the shop gave it to her, and she had not even logged in.

Press **Start machine** and then **Open the website**. Open the manual of the lamp, and look at the end of the address:

```
/manual?file=lamp.txt
```

Now do what Nina did. In the address, change what comes after `file=`, and press Enter:

```
/manual?file=../office/prices.txt
```

## Where does it go?

You have used `..` since **First Shell**: `cd ..` goes one folder up. In a path it means the same. This is the shop from the inside:

```
 /srv/site
   ├── App.java
   ├── manuals          ◄── the program starts to walk here
   │     ├── lamp.txt
   │     └── guides
   ├── news
   └── office           ◄── only for the team
         └── prices.txt
```

And this is the walk of Nina, one step each time:

```
 manuals  +  ../office/prices.txt

 /srv/site/manuals              start
 /srv/site                      ..            one up
 /srv/site/office               office        go in
 /srv/site/office/prices.txt    prices.txt    read it
```

This is **path traversal**: a visitor walks out of the folder that you wanted to show.

[[where]]

## A name, or a path?

Go to the tab **root@target** and look at the method:

```run
grep -A 5 "Reply manual(" /srv/site/App.java
```

`-A 5` (*after*) also shows the five lines that come after the one that it finds.

```java
String name = request.query.getOrDefault("file", "");
Path file = MANUALS.resolve(name);
```

`MANUALS` is the folder, and `resolve` puts the text of the visitor after it. The programmer was thinking of a **name**, such as `lamp.txt`. But `resolve` accepts a whole **path**, and a path can walk.

It is the same mistake as in **Trust No Input**. There, the text of a visitor became SQL. Here, it becomes a path.

## Keep the visitor inside

First walk, and then look at where you are. Java has the two pieces:

| Piece | What it does | With `manuals/../office/prices.txt` |
|---|---|---|
| `file.normalize()` | does the walk, and removes the `..` | `office/prices.txt` |
| `file.startsWith(MANUALS)` | is it inside this folder? | `false` |

The order matters. Before the walk, that path **does** start with `manuals`. The question is only useful at the end.

There is a trap here. The shop has another folder, `manuals-draft`, with the things that are not on sale yet. And in Java, two different things have a `startsWith`:

```java
Path.of("manuals-draft/heater.txt").startsWith(Path.of("manuals"))     // 1: two paths
"manuals-draft/heater.txt".startsWith("manuals")                       // 2: two texts
```

The first one compares whole folders. The second one compares letters.

[[starts]]

Look also at the repairs that seem good and are not:

| The idea | What happens |
|---|---|
| delete every `../` from the text | when you take a piece out, what is left can join, and make another `../` |
| say no if there is a `..` | a path that starts with `/` needs no `..`: `resolve` forgets your folder, and goes straight there |
| keep only the last name, `prices.txt` | nobody gets out, but the guides are in a folder, and now they do not open |

All three look at **how the text is written**. Yours looks at **where it arrives**.

[[manual]]

## When you do not need a path

The news have the same problem, and it is less visible:

```java
String page = request.query.getOrDefault("page", "1");
Path file = Path.of("news/" + page + ".txt");
```

Somebody thought: *I add `.txt` at the end, so nobody can read another thing*. But look at the files of the office. How do their names end?

You could repair it as before. There is something better. What is a page of the news? A number: 1, 2, 3. So do not accept a text at all. **If the visitor cannot write a path, there is nothing to check.**

You have already seen how a text becomes a number, and what this shop answers when it is not one: a calm `400`.

[[news]]

## What the program can read

Nina asks a very good question: *and why could the website read our papers?*

The website is a process, and every process has a user, as you saw in **Who Can Do What**. Look at which user it has, and at the folders:

```run
ps aux | grep App.java
ls -l /srv/site
ls -l /srv/site/office
```

The papers belong to `nina`, and to the group `team`. Look at the last three letters of each line, the ones of *the others*. The website is one of the others.

Your repair in the code closes the two holes that you know. This one closes the ones that you do not know yet: even if the program walks there one day, the door is locked.

[[office]]

## Who went for a walk last night?

The records are in `/var/log/site/last-night.log`. You know from **Trust No Input** that an address can write a character as a `%` and two more. Here you need these:

| In the address | It is |
|---|---|
| `%2F` or `%2f` | `/` |
| `%2E` or `%2e` | a dot |

A browser writes `%2F` by itself very often, so it is not suspicious. But nobody needs to write a dot in this way. Who does it wants somebody not to see the dots.

When you do not know what you are looking for, do not look for a word. Make a list of **everything that the shop gave**, and look at what is rare:

```run
grep ' 200$' /var/log/site/last-night.log | cut -d' ' -f5 | sort | uniq -c | sort -n
```

Two of the addresses in that list go out of the folder. Do the walk of each one, with your finger, as you did with the one of Nina. One of them goes out and comes back in: it is an old link of a forum, and it did no harm.

[[taken]]

[[alarm]]

## The other side

Now you, in a place where you have permission. In the **Web Security Academy**, with the account that you made in **Trust No Input**:

- [File path traversal, simple case](https://portswigger.net/web-security/file-path-traversal/lab-simple)

There the flaw is in the address that brings the **photos** of the products. You do not see that address in the bar of the browser, so look for it in Burp, as in **Between Browser and Server**.

They ask you for the file `/etc/passwd`. It is the list of the users of a Linux machine. It is in all of them, always in the same place, and any user can read it, so it is the usual way of proving this flaw without doing harm.

You do not know in which folder the photos are. How many `..` do you need? Remember that above `/` there is nothing: if you go up from there, you stay there. So you can write too many.

[[outside]]

## What you can do now

When you read a line of code that opens a file, you ask two questions: *who has written this name?* and *where can it arrive?* And you know the three repairs, from the best one to the last one:

1. Do not accept a path. A number, or a name from a list, is enough.
2. If you need one, walk first, and then look at where you are.
3. Always: the program can only read what it needs.

Answer Nina: her mistake was the best test that the shop has had this year.

Write your five lines in the notebook. The next room is **Someone Else's Script**. The mistake is the same one again, and this time it lands in the page.
