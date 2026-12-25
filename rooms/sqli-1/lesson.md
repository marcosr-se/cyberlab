## A customer who breaks the shop

This email arrived this morning:

> *Hello. I want to buy the lamp of the lighthouse keeper. Each time that I write* keeper's *in your search box, the page fails. With* lamp *it works. Am I doing something wrong?*

The customer is not doing anything wrong, and is not attacking anybody. They have only written an apostrophe. But this email is one of the most valuable that a shop can receive, and you are going to see why.

Press **Start machine** and then **Open the website**. Look for `lamp`, and then for `keeper's`.

## From the box to the database

The products of the shop are in a database. The program takes the text of the box, and builds a sentence of SQL with it:

```
 the box          the program                                      the database

 lamp   ──────►   "… name LIKE '%"  +  text  +  "%'"   ──────►     … name LIKE '%lamp%'
```

In `LIKE`, the `%` means *anything*. So `'%lamp%'` is any name with *lamp* inside.

This shop writes in a file each sentence that it sends. Look for `lamp` again in the browser, and then read only the last line, with `tail -1`:

```run
tail -1 /var/log/site/sql.log
```

If nothing comes out, the shop has not sent anything yet: look for something in the browser first.

Now do the same with `keeper's`, and read the two files: what the shop sent, and what the database answered.

```run
tail -1 /var/log/site/sql.log
tail -2 /var/log/site/error.log
```

This is what the database has received:

```
 … name LIKE '%keeper's%' ORDER BY name
             └───┬───┘└────┬─────────
              a text      and what is this?
```

In SQL, a text goes from one apostrophe to the next one. The program put one at the beginning and one at the end. The customer has put another one in the middle.

[[ends]]

## The text has become a command

Read the drawing again, slowly. After that apostrophe, the database is not reading a text any more. **It is reading SQL, and a visitor has written it.**

With *keeper's* it was an accident, and it only gave an error. Somebody else can choose what comes after the apostrophe. For example, this:

```
 the box     %' OR 1=1 --

 the SQL     … WHERE public = TRUE AND name LIKE '%%' OR 1=1 --%' ORDER BY name
                                                 └─┬┘ └──┬──┘ └───────┬───────
                                             the text   SQL of      a comment: from --
                                                       the visitor  nobody reads it
```

The shop has ten products. Nine are public, and one is a surprise for the summer: its `public` is `FALSE`.

[[rows]]

This is **SQL injection**. The cause is always the same: *what the visitor writes* and *what the programmer writes* travel in the same sentence, and the database cannot tell them apart.

It is not an old story. Injection has been in every OWASP Top 10 since the first one, in 2003. In May 2023, one of these flaws in MOVEit, a program for sending files, opened the data of more than two thousand organisations.

And the search box only reads products. But the same database usually has the customers, their addresses and their orders.

## Two envelopes

The repair is to send two things, and never to mix them:

```
                      ┌──────────────────────────────────┐
 envelope 1: the SQL  │ … AND name LIKE ?                │   the database prepares it.
                      └──────────────────────────────────┘   From here, nothing changes it
                      ┌──────────────────────────────────┐
 envelope 2: the text │ %keeper's%                       │   it goes in the place of the ?,
                      └──────────────────────────────────┘   and it is only a text
```

In Java this is a `PreparedStatement`. The shop already has a method that does it well, the page of one product. It is in the tab **root@target**, in `/srv/site/App.java`:

```java
String sql = "SELECT name, price FROM products WHERE public = TRUE AND id = ?";
try (Connection db = connect(); PreparedStatement ask = db.prepareStatement(sql)) {
    ask.setInt(1, id);
    note(ask);
    ResultSet row = ask.executeQuery();
```

| Piece | What it does |
|---|---|
| `?` | the place of a value. It never goes between apostrophes |
| `db.prepareStatement(sql)` | sends the first envelope |
| `ask.setInt(1, id)` | puts a number in the first `?`. For a text it is `ask.setString(1, text)` |
| `ask.executeQuery()` | now go. Its brackets are **empty**, because the SQL has already gone |
| `note(ask)` | writes it in `sql.log`. It is only for you |

Open the page of a product in the browser, and look at how it travels:

```run
tail -1 /var/log/site/sql.log
```

At the end, between `{ }`, there is the second envelope.

## Repair the search box

The method is called `search`. Open the file with `nano /srv/site/App.java`, and go to it with Control+W (F6 on Windows and Linux). When you have finished, type `restart-site`.

A question that everybody has: *and the two `%`?* They are part of the text that you are looking for, so they go in the second envelope, with it.

Before you start, look at the repairs that seem good and are not:

| The idea | What happens |
|---|---|
| remove the apostrophes from the text | the customer still cannot find the keeper's lamp |
| write each apostrophe twice | it works here. But each database has more ways of ending a text, and one day somebody forgets it |
| accept only letters | and *Lamp 2*, and *señal*, and *O'Brien*? |
| a `PreparedStatement`, with the text still added with `+` | nothing has changed: the text is in the first envelope |

[[search]]

## What does not fit in a question mark

The shop has two links, *by name* and *by price*. Look at the address when you press them, and then at this line of `products`:

```java
String sql = "SELECT id, name, price FROM products WHERE public = TRUE ORDER BY " + sort;
```

There is no apostrophe here, and the flaw is the same: the visitor writes a piece of the sentence.

But this time a `?` does not help. A `?` is the place of a **value**, and `price` is the name of a column. If you try, the database orders by the *text* "price", which is the same for all the lamps, so there is no order at all.

When the visitor chooses a piece of the sentence, use a **list of what is allowed**. The word of the visitor only chooses, and it never goes into the SQL:

```
 the visitor says     the program writes
 price         ──►    price
 name          ──►    name
 anything else ──►    name       (or it answers 400)
```

You can do it with an `if`, with a `switch`, or with a `Map`.

[[sort]]

## The third one

You have repaired the two flaws that somebody showed you. A professional now asks: *where else?*

A quick way of looking is to search for the shape of the mistake: a quote that closes, and a `+` that adds something.

```run
grep '" +' /srv/site/App.java
```

Not all of these lines are a problem. Many of them build a page, and not a sentence of SQL. Read them one by one, and ask: *who receives this, the browser or the database?*

In a big project nobody does it by hand. Later, in **Security in the Pipeline**, a tool will look for a shape like this one in every change of the code.

[[third]]

## And if one gets away?

One day, somebody in a hurry will write a `+` again. How much can be lost on that day? It depends on a line that nobody looks at: **which user** the shop has in the database.

This shop goes in as `sa`, the owner of everything. It can delete the tables, and it does not need to. In a real database, you create a user for the shop and give it only what it uses, with `GRANT`:

```sql
GRANT SELECT ON orders TO reports;      -- the user reports can read the orders, and nothing else
```

You know this idea from **Who Can Do What**: each one, only what they need. It does not close the hole. It makes the room behind it much smaller.

[[least]]

## Who else has tried?

The records of last night are in `/var/log/site/last-night.log`. In an address, some characters cannot go as they are, so they travel as a `%` and two characters:

| In the address | It is |
|---|---|
| `%27` | an apostrophe, `'` |
| `+` or `%20` | a space |
| `%3D` | `=` |
| `%25` | `%` |

So `/search?q=keeper%27s` is our honest customer, with a `500` at the end. Not everybody who writes an apostrophe is an attacker, and not everybody who attacks gets something.

Think of what you know. In the old shop, an apostrophe by accident **breaks** the sentence, and gives a `500`. What does it mean if somebody writes one, and gets a `200`?

One help for `grep`: a `$` at the end means *here the line ends*. So `' 200$'` finds the lines that end in 200, and not the ones that have a 200 in the middle.

[[winner]]

[[alarm]]

## The other side

You know how to repair it and how to see it. Now you need to feel how it is from the other side, because in a job, and in any exam, you will have to **prove** that a flaw is real.

For that, go to the **Web Security Academy**. It belongs to PortSwigger, the company that makes Burp, which you know from **Between Browser and Server**. It is free. You make an account, and each exercise gives you a shop of your own for a while. It is made to be attacked, so you have permission there, and **only** there.

Do these two, in this order:

1. [SQL injection vulnerability in WHERE clause allowing retrieval of hidden data](https://portswigger.net/web-security/sql-injection/lab-retrieve-hidden-data)
2. [SQL injection vulnerability allowing login bypass](https://portswigger.net/web-security/sql-injection/lab-login-bypass)

The first one is the drawing of this room, with another shop. In the second one there is no list of products: draw first the sentence of SQL that you think the program builds, with the user and the password inside, and then think of what you would write.

If you are stuck for fifteen minutes, each exercise has its solution at the bottom of the page.

[[outside]]

## What you can do now

You can look at a line of Java and see that a visitor is going to write SQL in it. You know the two repairs, the `?` for the values and the list for all the rest, and why the others are not enough.

Look at your three repairs again. In none of them did you have to imagine what an attacker could write. When the text cannot become a command, it does not matter how clever it is.

And answer the email: *you were not doing anything wrong. Thank you for telling us.*

Write your five lines in the notebook. The next room is **Reading the Wrong File**. There is no database in it, and you are going to recognise the mistake very soon.
