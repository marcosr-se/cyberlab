## A site that explains too much

Every program fails some day. What matters is **who gets the explanation**.

You are going to do the whole cycle again, as in **Not Your Invoice**: attack, fix and detect. This time you need no trick at all, because the site itself will tell you what you want to know.

Press **Start machine** and then **Open the website**. It belongs to a weather station of the company Lantern, which opens its doors in January. You have no account.

| Page | What it is for |
|---|---|
| `/visit?day=14` | the hour and the free places of one day |
| `/manual` | the manual of the station |
| `/console` | for the team. It asks for a user and a password |

## Whose mistake is it?

You know from **How the Web Talks** that the first digit of a status code says who made the mistake. The person who writes the program has to answer that question each time:

```
                       ┌─ the visitor asked for something impossible ──► 4xx
 something is wrong ───┤
                       └─ the visitor asked well, and we failed ───────► 5xx
```

| The visitor asks for | What happens | The right answer |
|---|---|---|
| day 14 | everything goes well | `200 OK` |
| the day *potato* | that is not a day | `400 Bad Request` |
| day 14 | the file of that day is damaged | `500 Internal Server Error` |

`400 Bad Request` is new. It means: *I cannot understand what you ask for*.

[[predict]]

## What nobody imagined

The programmer tried the page with day 14, and it worked. The form only lets you choose from 1 to 31. But you know from **Between Browser and Server** that this check lives in your house. In the address you can write anything.

So a tester writes, one by one, the values that nobody imagined:

| Kind of value | Example |
|---|---|
| nothing | `day=` |
| a word | `day=soon` |
| lower than the first one | `day=-1` |
| higher than the last one | `day=99` |
| another kind of number | `day=1.5` |

They are not strange or dangerous. Anybody could write them by mistake.

You can do it in the browser, or in the terminal. This is the page when everything goes well:

```run
curl -s "http://target/visit?day=14"
```

[[line]]

## What a trace gives away

For the team, a stack trace is a treasure: it says what failed, and where. A stranger can read it too. This one belongs to another site, the one of a library:

```
java.lang.IllegalStateException: Unknown book. Ask Nina to look at books-2.inside.library.example
    at Catalogue.find(Catalogue.java:118)
    at org.example.xml.Reader.read(Reader.java:52)  [xml-reader-1.2.jar]
Caused by: java.io.FileNotFoundException: /home/nina/library/books.xml
```

| In the trace | What a stranger learns |
|---|---|
| `Catalogue.java:118` | the site is written in Java, and the names of its classes |
| `xml-reader-1.2.jar` | a library and its version. There are public lists with the known holes of each version |
| `/home/nina/library/books.xml` | a folder of the server, and the name of one of its users |
| `books-2.inside.library.example` | a machine that nobody can see from outside |

Look at the first line again. The text after the name of the exception is its **message**. A programmer wrote it for another programmer, and did not think of anybody else.

[[status]]

## What comes in the box

A product arrives ready to **work**, and not ready to be safe. What it brings is called the **default**, and everybody who has the same product knows it:

| By default | Why it is there | On the street |
|---|---|---|
| a password, the same for everybody | so that you can get in the first day | anybody can read the manual |
| errors with all the details | they help while you write the program | they help the attacker |
| pages with the settings | they help the team | nobody remembers that they are open |
| accounts and pages of example | you learn with them | one more door |

These mistakes have a name, **security misconfiguration**, and they are number 2 in the OWASP Top 10 of 2025. Errors that nobody handles well have their own place there too, the number 10.

[[console]]

[[why]]

## Two readers, two texts

When a page fails, there are two people who want to know, and they need different things:

```
                    ┌──► the visitor:  "Something has failed. Reference 7c1f09e2"
 a page fails ──────┤                                                  │
                    │                                          the same number
                    │                                                  │
                    └──► the log:      "7c1f09e2 /visit"  and the whole trace
```

If a visitor writes to the team, they give the number, and the team finds the complete story in the log. A stranger has only a number that says nothing.

A good error page follows four rules:

1. It says what happens in one short sentence that anybody understands.
2. It gives a **reference number**, a different one for each failure.
3. It **never** shows the text of the exception.
4. It does not repeat what the visitor wrote. A later room shows what can happen with that.

## How the mistake looks in Java

Learn to recognise these three lines, because you will find them in the code of other people:

```java
return Web.page(500, "Error", trace.toString());     // the whole trace
return Web.page(500, "Error", e.toString());         // the exception and its message
return Web.page(500, "Error", e.getMessage());       // only the message
```

The third one is the most common, because it looks harmless. But the message is the text for the team: you have just seen what one of them said. For the visitor, **all three are the same mistake**.

## One place for all the failures

The tab **root@target** is open now, and the site is yours to repair. First look at what its log knows about your attack:

```
root@target:~# cat /var/log/site/error.log
```

It is empty. The site has told everything to a stranger, and nothing to you.

In `/srv/site/App.java`, every page that fails ends in the same method. That is a good design, because there is only one place to repair, and no page is forgotten:

```java
static Web.Reply failed(Web.Request request, Exception e) {
    StringWriter trace = new StringWriter();
    e.printStackTrace(new PrintWriter(trace));                // the trace, as a text
    return Web.page(500, "This page has failed", "<pre>" + … + "</pre>");
}
```

You need these pieces to write it again:

| Piece | What it does |
|---|---|
| `UUID.randomUUID().toString()` | a random text, different every time: a good reference |
| `System.err.println("text")` | writes a line in the log, `/var/log/site/error.log` |
| `e.printStackTrace()` | with nothing between the brackets, writes the whole trace in the log |
| `Web.page(500, "title", "text")` | the answer for the visitor |

## The mistakes of the visitor

`day=soon` is not a failure of the site, so it must not arrive at `failed`. The method `visit` has to look at the value **before** it uses it:

```
 day=… ──► is it a number? ──no──► 400, with a clear text
                 │ yes
           is it from 1 to 31? ──no──► 400, with a clear text
                 │ yes
           read the file and show the page
```

`Integer.parseInt` throws a `NumberFormatException` with a word, with an empty text and also with `null`, when nobody writes the day. One `catch` is enough for the three. Put only that line inside the `try`: if you put the whole method, a damaged file would look like a mistake of the visitor.

Repair both methods with `nano`, as in **Not Your Invoice**, and run `restart-site`.

## Follow a reference to the log

Now `day=soon` is a `400`. To see your other page you need a real failure, and there is one: in the file of one day of January, somebody wrote a letter in the place of a number. Go through the 31 days with a `for`, and find the page that says that something has failed.

Then be the team: a visitor has given you that reference. Look for it in the log, in the tab **root@target**. `grep -A 5` (*after*) also shows the 5 lines that come after:

```
grep -A 5 REFERENCE /var/log/site/error.log
```

You should see the exception, and the line of `App.java`. If the reference is not there, the visitor has a number that is good for nothing.

[[quiet]]

## Close what came open

Two doors are still open.

**The page of the team.** Anybody can open `/status`. If you only take its name out of the message, the page is still there, and `status` is an easy name to guess. You can remove the page, or ask who wants to see it: `currentUser(request)` gives the name of the user who has logged in, or `null`, as in **Not Your Invoice**.

**The password of the manual.** This method chooses the password when the site starts:

```java
static String adminPassword() throws Exception {
    Path file = Path.of("/srv/site/private/password.txt");
    if (!Files.exists(file)) return "lantern-200";            // ◄── what comes in the box
    return Files.readString(file).strip();
}
```

The manual says *remember to change it*, and nobody remembers. In a good design there is **no** password that everybody knows. When the file does not exist, the site can do one of these:

| The site | And then |
|---|---|
| invents a random password and writes it in the file, with `Files.writeString(file, "text")` | the administrator, who can read the file, takes it from there |
| does not start, and says in the log what is missing | the administrator writes the file |

You have seen the first one at home: many routers have a label with their own password.

[[locked]]

> The password is in a file, and whoever reads the file has it. The room **Hash Day** is about how to keep passwords better than that.

## Who was knocking last night?

The site has shown its traces for months. Did somebody use them? The log of last night is in `/var/log/site/last-night.log`, with one line for each request, as in **Not Your Invoice**:

```
2027-01-12T18:02:11Z  192.0.2.27  -  GET  /visit?day=14  200
└────────1─────────┘  └───2────┘  3  └4┘  └─────5─────┘  └6┘
        when           address    │         page        result
                                  └─ the user. "-" is somebody who has not logged in
```

Two very different things can fill a log with errors:

| | Something is broken | Somebody is looking for holes |
|---|---|---|
| The errors are | the **same** one, again and again | all **different** |
| They last | hours or days | a few minutes |
| Who has to know | the people who repair things | the security team |

A person who makes a mistake leaves one error or two.

[[hunter]]

## An alarm that knows the difference

If an alarm rings for every error, a broken screen rings it all night, and the team stops listening. You saw it in **A Day in the SOC**.

[[alarm]]

## What you can do now

You can make a site fail and read what it says without wanting to. And you can build the opposite: a site that tells the team everything, and the visitor nothing.

Write your five lines in the notebook. Two rooms start from here. **Twice at the Same Time** has no errors at all: the program does exactly what it says, and that is the problem. **Security in the Pipeline** looks for mistakes such as `e.getMessage()` in each change of the code, before it reaches the street.
