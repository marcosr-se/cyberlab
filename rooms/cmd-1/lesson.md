## The parcels of Fox & Sons

*Fox & Sons* is a shop that buys a lot from Lantern. Today they have written:

> *All our parcels arrive with a label that only says* Fox. *We are three: my father, my brother and me. Could you write the whole name?*

Press **Start machine** and then **Open the website**. This is the workshop, where the team makes the labels. Make one for `Ada`, and then one for `Fox & Sons`.

The page does not fail. There is no error to see. It simply forgets half of the name.

But the shop writes its errors in a file. Look at the last one, in the tab **root@target**:

```run
tail -1 /var/log/site/error.log
```

If nothing comes out, make the label of *Fox & Sons* first. Then you read this:

```
sh: 1: Sons: not found
```

Somebody has tried to **run a program that is called Sons**.

## A program that calls another one

Making a label is not easy, so the website does not do it. It calls the program of the printer, which is called `label`, exactly as you would do in a terminal:

```run
cd /srv/site
./label Ada
```

Now look at how the website does it:

```run
grep -A 4 "Reply label(" App.java
```

```java
String label = run(new ProcessBuilder("sh", "-c", "./label " + name));
```

`ProcessBuilder` starts a program from Java. But the program that it starts here is not `label`. It is `sh`, **a shell**, like yours, and `-c` says to it: *read this line, and do what it says*.

And you know what a shell does with some characters, since **Make the Shell Work for You**. For `&&` and `;` you know it already. A single `&` is a relative of them: *start this, and do not wait for it: go on with the next thing*.

[[two]]

## The text has become a command

It is the fourth time. First it was SQL, then a path, then a piece of the page. This time, the text of a visitor becomes **a command of the machine**.

Do it once, to believe it. Make a label for this customer:

```
Ada; whoami
```

[[who]]

This is **command injection**, and it is the most serious of the four. With the others, somebody could read or change *one* thing: the database, the files, the page. Here they can do everything that the website can do in the machine: read its files, start programs, and talk to other machines.

## Without a shell

Do you remember the two envelopes of **Trust No Input**? Here there are also two ways of saying the same thing:

```
 one line, and a shell that reads it        "./label Fox & Sons"
                                             what is a command here, and what is a name?

 a list, one piece in each place            "./label"  │  "Fox & Sons"
                                             the program │  what you give to it
```

With the list, nobody reads the line, because there is no line. Java starts the program and gives it the pieces. An `&` in the second piece is only an `&`.

```java
new ProcessBuilder("cp", "my photo.jpg", "photos")
```

This is like writing `cp "my photo.jpg" photos`, but without any quotes: the space cannot separate anything.

Before you repair it, look at the ideas that seem good and are not:

| The idea | What happens |
|---|---|
| delete the `&` and the `;` | *Fox Sons* is not their name. And the shell has more signs: `$( )`, a new line, `>`, the pipe… |
| put the name between quotes: `'…'` | it works until *O'Brien* arrives, who closes them |
| a list that still begins with `"sh", "-c"` | there is a shell again, and it reads the line again |

[[label]]

## A dash at the beginning

A week later, somebody wants a label for the sales, `-50 % today`. It comes out empty. Look at the error:

```run
./label "-50 % today"
```

There is no shell now, and nothing has been run. But for `label`, as for almost every program of Linux, **a text that begins with a dash is an option**, such as the `-l` of `ls`. The visitor cannot start programs any more, and can still choose the options of yours. In some programs there is an option for writing a file, or for running another program.

Look at the first lines of `label`: they say which options it has.

```run
head -2 label
```

The last words are the solution, and most programs know it: after a `--`, there are no more options. All the rest is text.

```
grep -- "-50" prices.txt        ◄── look for the text -50
rm -- -strange-name.txt         ◄── delete a file with a name that begins with a dash
```

[[dash]]

## The best call is the one that you do not make

There is another box in the workshop: *What is left of…*. Look for `lamp`. Then look for `reading lamp`, and compare. Now look at its method:

```run
grep -A 4 "Reply stock(" App.java
```

You can repair it with a list and a `--`, as before. But stop for a moment. What does this program do? It reads a file, and keeps the lines that have a text. Java can do that alone, in three lines that you know since first year:

```java
for (String line : Files.readAllLines(Path.of("stock.csv")))
    if (…) …
```

If you do not call any program, there is no command, no shell and no option. There is nothing to attack. Whenever you see a website that starts a program, ask first: *does it have to?* Making a label, yes. Looking for a word, no.

[[stock]]

## What the machine started last night

For this flaw you have a witness that is better than the website. A Linux machine can write a line **each time that a program starts**. Look at them:

```run
head -5 /var/log/site/programs.log
```

```
2027-03-02T18:04:11Z  www   sh   ->  ./label Ada
└───────1──────────┘  └2┘   └3┘      └────4────┘
       when           who   who called it   what has started
```

A person can start any program. A website cannot: it always does the same two or three things. So you do not need to know what an attack looks like. You need to know **what this website does every day**, and look for the rest.

```run
grep " www sh " /var/log/site/programs.log | cut -d' ' -f5 | sort | uniq -c | sort -n
```

Every line of that list is a program that a shell of the website has started. Two of them are normal here.

[[taken]]

[[alarm]]

## The other side

In the **Web Security Academy**, the first exercise of this kind is a shop that looks at the stock of a product, like the box that you have repaired:

- [OS command injection, simple case](https://portswigger.net/web-security/os-command-injection/lab-simple)

The page sends two numbers in a `POST`, so you need Burp to change them, as in **Between Browser and Server**. They ask you for the name of the user, with the same command as in this room. Use nothing else: when the name comes out, it is proved.

[[outside]]

## What you can do now

You can read a line that starts a program, and say if a visitor can write in it. And you know the order of the repairs:

1. Do not start any program, if Java can do it.
2. If you need one: a list, without a shell.
3. And a `--` before the text of the visitor.

Tell Fox & Sons that the next parcel will have the three of them on the label.

Write your five lines in the notebook. The next room is **Unwanted Guests**. There, a visitor does not send a text. They send a whole file.
