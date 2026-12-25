## He only wanted to read it

It is eleven in the morning, and Omar telephones Lantern Supplies:

> *Your website says that the shop is closed. I am at the door, and I can see Sara with a coffee.*

Tom began to work here on Monday. He had found the name of a file in the notes of Ada, `tools/close-day.php`, and he wanted to know what was in it. He remembered **Reading the Wrong File**, so he wrote this in the browser:

```
/old?page=../tools/close-day.php
```

He expected to see the text of the file. Press **Start machine** and then **Open the website**. Look first at *Opening hours*, and at the end of its address. Then do the same as Tom.

[[ticket]]

Now open *Opening hours* again, and look at the first line. Tom has not read a file. **He has started it.**

## Ten lines of PHP

The new website of the shop is in Java. These pages are older, and they are in **PHP**, a language that was made for writing pages. You do not have to know it. You have to read ten lines.

A file of PHP is a page of HTML with holes. What is between `<?php` and `?>` is a program, and what the program writes goes in that place. The rest goes out as it is.

| PHP | In Java |
|---|---|
| `$page = "x";` | `String page = "x";` All the variables begin with `$` |
| `$_GET["page"]` | `request.query.get("page")`: what the visitor wrote |
| `$a ?? "x"` | *if there is no* `$a`*, then* `"x"`, as in `getOrDefault` |
| `"pages/" . $page` | `"pages/" + page`. The dot joins two texts |
| `echo "hello";` | writes in the page |
| `["a", "b"]` | `List.of("a", "b")` |
| `in_array($x, $list, true)` | `list.contains(x)`. What the `true` does comes later in this room |
| `http_response_code(404);` | the status of the answer |
| `include "a.php";` | nothing in Java is like it |

Now you can read the page of Tom:

```run
cat /srv/site/old/index.php
```

A page is made of **pieces**: the top, the menu, the text. `include` brings another file, and puts it here. If there is PHP in that file, it **runs** it, as if it were written in this place.

```
 last time     Files.readString(file)     the visitor SEES the file
 this room     include $file              the server DOES what the file says
```

Both begin in the same way: the visitor chooses the name of a file. This one is called **file inclusion**, and it is worse:

| Which piece is brought | What happens |
|---|---|
| a file without PHP, such as `../notes.txt` | it is shown, as in **Reading the Wrong File** |
| a program of yours, such as `close-day.php` | it runs, when and for whom it should not |
| a file where the **visitor** has been able to write: a photo, a record | now they write the programs of your server |

In old programs it could even be a file of another website. In PHP there is a setting for that, `allow_url_include`. It is turned off by default.

## The menu decides

How many pieces does this page have? Three, and you know their names. So you do not need to clean what the visitor writes, or to look for `..`. **You need a list**:

- the name is in the list: bring it
- it is not: a `404`, and a calm sentence

You have the two pieces in the table, `in_array` and `http_response_code`. An `if` with its `else` is written as in Java.

Edit the file with `nano`. For PHP there is no `restart-site`: it reads the file again in each visit. If you forget a `;`, the page fails. This looks for mistakes without running anything:

```run
php -l /srv/site/old/index.php
```

And to open the shop again:

```run
echo open > /srv/site/old/today.txt
```

[[piece]]

## Four filters, one behind another

Now a page of the new website, in Java. The leaflets have had four problems in four years. After each one, somebody added a line:

```run
grep -A 10 "Reply leaflet(" /srv/site/App.java
```

It looks like a wall with four rows of bricks. Look at each one:

| The filter | What it does not see |
|---|---|
| `replace("../", "")` | it goes through the text **once**. When you take a piece out of `....//`, what is left joins, and it is `../` again |
| `contains("office")` | a list of **forbidden words** only has what somebody remembered. The same thing can be written in another way |
| the two before `URLDecoder.decode` | they looked **before decoding**. What was hidden inside a `%` comes out after the guard has gone home |
| `Pattern … .find()` | *is there a piece like this in some place?* It has no **beginning and no end**, so `../../anything/lamp.txt` is good too |

The third one needs a drawing. You know from **Trust No Input** that `%2F` is `/`, and that `%25` is `%`. So something can be wrapped twice:

```
 in the address      %252F
 the server opens    %2F          ◄── here the filters look: there is no / anywhere
 the method opens    /            ◄── and here it is
```

Letters can be wrapped too: `%6F` is an `o`.

Work out the next one with a pencil, a line of the method each time. Then try it with `curl` to see if you were right.

[[gets]]

## One filter, in its place

The four lines ask *what is bad?* There are infinite answers. Ask **what is good?** There is one: the name of a leaflet, which is small letters and spaces, and `.txt`.

And the order is always the same:

```
 1. open     decode, all the times that you are going to do it
 2. look     only now, at the whole text, from its first letter to the last one
 3. use      exactly what you have looked at, without touching it again
```

For *the whole text* you have `matches`, from **The Obedient Server**. These two are not the same:

```java
Pattern.compile("[a-z ]+[.]txt").matcher(name).find()     // somewhere in the text
name.matches("[a-z ]+[.]txt")                             // all of the text
```

In other languages there is no `matches`, and you write the two ends in the pattern. `^` is the beginning, as in `grep`, and `$` is the end: `^[a-z ]+[.]txt$`.

In the pattern, `[a-z ]` is *a small letter or a space*, and `[.]` is a real dot.

[[leaflet]]

> If a customer needs a name that your pattern does not know, do not add a hole to it. Think again of **what is good**: a list, a number, or the walk of **Reading the Wrong File**, with `normalize` and `startsWith`. All of them are good after decoding.

## You are my…

Iker has bought a lamp for Noa, and he writes a message for the card:

> You are my {{favourite person}}

He is a programmer, and he thought that the braces were elegant. The card says *You are my*, and nothing else. Noa has asked him what he meant.

Do the same in the box of the website. And then try this message:

```
{{7 * 7}}
```

The card says `49`. Who has done that sum?

A **template** is a text with gaps, and a program fills them. Every website has one, because it is comfortable. Look at how this one is used:

```run
grep -A 8 "Reply card(" /srv/site/App.java
```

```
 a text with gaps                       a text MADE of what the visitor writes

 "For {{to}}, with a {{what}}"          "For {{to}} … " + message + " …"
        ▲                                                   ▲
   the visitor goes IN a gap              the visitor writes the GAPS
```

It is the drawing of the two envelopes, once more. The template is the command, and the message had to be the data. This is called **server-side template injection**, SSTI.

The template can fill a gap with anything that it has in its hands. Look in the program which file those `values` come from, and then at the first line of that file. The customer should not see one of its columns.

[[cost]]

This engine is a small one of this lab, `Template`, and it only knows names and sums. The real ones, such as FreeMarker in Java, Twig in PHP or ERB in Ruby, can do much more: some call methods, and there are ways to end by starting a program in the machine. There, this flaw is as serious as **One Command Too Many**.

## Take the visitor out of the template

You can guess the ideas that do not work: take out the braces (and Iker?), forbid the word `cost`, forbid the sums. They are the filters of before.

The one that works is in the first line of the template already. The name of Noa goes in a gap, `{{to}}`. If somebody is called `{{cost}}`, nothing happens: the engine writes it as it is, and does not look at it again.

> The template is written by the programmer, whole, before any visitor arrives. What the visitor writes goes in as a **value**.

[[card]]

## Two cards that are equal

The last page. Ruth has a gift card of 50 euros, with the code `QNKCDZO`. Yesterday Paul made a mistake, and wrote his telephone in that box: `240610708`. The page said *Thank you, Ruth!*

```run
curl -s "http://localhost/gift?code=240610708"
```

```run
cat /srv/site/old/gift.php
```

The program does something that you know from **Hash Day**: it does not keep the code, only its hash. It uses an old one, MD5. These are the two:

```
 QNKCDZO      0e830400451993494058024219903391
 240610708    0e462097431906509019562988736854
```

They are different. But PHP has two ways to compare:

| | What it asks |
|---|---|
| `$a === $b` | are they the same, letter by letter? |
| `$a == $b` | are they *more or less* the same? If the two **look like numbers**, compare the numbers |

And `0e83…` looks like a number: `0e5` is a zero with five more zeros. In both cards everything after the `0e` is a digit, so for `==` they are zero and zero.

| PHP | Answer |
|---|---|
| `"10" == "1e1"` | true: ten and ten |
| `"10" === "1e1"` | false |
| `0 == "hello"` | true until PHP 7, and false since PHP 8 |

Only one hash in 340 million has this shape, so Paul had a lot of luck. Somebody who knows it does not need any: there are lists.

Java has another trap with the same sign, and you know it from first year: with `==`, two texts are compared by *where they are*, and not by what they say. There you use `equals`. In PHP and in JavaScript, use `===`. And that `true` at the end of `in_array` says the same: *compare with* `===`.

[[gift]]

## It always says 200

These are the visits of last night to the old page, before your repair:

```run
head -3 /var/log/site/last-night.log
```

```
2027-06-10T18:04:11Z  203.0.113.8  /old?page=hours.php  200  253
└────────1─────────┘  └────2────┘  └────────3────────┘  └4┘  └5┘
        when              who           what they asked for   size of the page
```

You want to know who tried pieces that do not exist. In other rooms you looked for `404`. Here there is none:

```run
grep ' 404 ' /var/log/site/last-night.log | wc -l
```

When PHP does not find a piece, `include` complains in the record of errors, **and goes on**. The visitor gets a page without its middle, and a `200`. So look at the size. A page with nothing in it is always the same size. An example is `offers.php`, a piece that was deleted in the winter, and that an old link still asks for:

```run
grep offers /var/log/site/last-night.log | tail -2
```

[[seeker]]

[[worked]]

## The other side

In the **Web Security Academy**, three with the filters and the templates of this room. In the first two, the flaw is in the address of the **photos** of the products, so look for it in Burp. They ask you for `/etc/passwd`, as in **Reading the Wrong File**:

1. [File path traversal, traversal sequences stripped non-recursively](https://portswigger.net/web-security/file-path-traversal/lab-sequences-stripped-non-recursively): the filter of 2022
2. [File path traversal, traversal sequences stripped with superfluous URL-decode](https://portswigger.net/web-security/file-path-traversal/lab-superfluous-url-decode): the one of 2024
3. [Basic server-side template injection](https://portswigger.net/web-security/server-side-template-injection/exploiting/lab-server-side-template-injection-basic): the engine is ERB, of Ruby, and its gaps are written in another way: `<%= 7*7 %>`

Begin the third one with the sum. When you see `49`, you know that the text is a template. The rest is reading the documentation of Ruby, and that is the exercise: nobody knows all the engines by heart. Its page has the solution at the end, if you need it.

[[outside]]

## What you can do now

A page is made of pieces, and you know how to ask who chooses each one:

1. **Which file?** From a list. Never from the visitor, and even less with `include`.
2. **Which template?** Yours, whole. The visitor goes in a gap.
3. **Is it good?** First open, then look at the whole text, and compare with `===`.

And when somebody shows you four filters, one behind another, you will not ask what is missing in them. You will ask what is good, and you will write one.

Tell Tom that nothing happens. He has found in his first week what nobody saw in five years.

Write your five lines in the notebook. The next room is **Other Languages, Same Mistake**: there are databases without any SQL, and they can also be asked too much.
