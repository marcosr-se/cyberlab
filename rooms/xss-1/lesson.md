## Half a page in giant letters

Leo bought a battery pack, and he wrote a review. Since then, half of the page is in giant letters, and everybody thinks that the shop has been attacked.

Press **Start machine** and then **Open the website**. Find the place where the letters change, and read the review of Leo.

It says *good for all the tents, , and it is not heavy*. There is something missing between the commas. The browser has not shown you everything, so ask for the page without a browser:

```run
curl -s http://localhost/ | grep Leo
```

[[gone]]

## A text that becomes a page

You know from **How the Web Talks** that a page is a text, and that what goes between `<` and `>` is a tag. Leo wrote a `<` because he wanted a parenthesis. But there is a tag that is called `big`, and it makes the letters bigger:

```
 what Leo wrote      … all the tents, <big or small>, and it is not heavy.
                                      └─────┬──────┘
 what the browser reads              a tag. It is not text any more
```

You have seen this twice. In **Trust No Input**, the text of a visitor became SQL. In **Reading the Wrong File**, it became a path. Here it becomes **a piece of the page that everybody reads**.

## A page can bring a program

Big letters are only ugly. But there is a tag that changes everything:

```
<script> … </script>
```

Between those two there is a **program**, in a language called JavaScript. The browser runs it when it arrives there. All the big websites use it: for the menus, the maps, the chats. You do not need to know that language here. You only need to know where it runs.

See it with your eyes. Write a review with any name, and with this text:

```
<script>document.body.style.background = "gold"</script>
```

The page is golden now. And it is golden **for every person who opens it**, because your review is kept in the shop.

[[runs]]

This is called **XSS**, *cross-site scripting*. Somebody else's program runs in the page of the shop, in the browser of a customer. And that program can do in the page everything that the customer can do: read what is written there, fill in forms, and send them. The shop only sees that the customer has done it, with their session.

> The cookies of **Not Your Invoice** had a word at the end: `HttpOnly`. It means that no program of the page can read them. It helps, but the program does not need to read the cookie if it can press the buttons.

## Write it as a text

The repair is to say to the browser: *this is a `<` that you have to draw, and not the beginning of a tag*. HTML has a way of writing each one:

| The character | In the page |
|---|---|
| `<` | `&lt;` |
| `>` | `&gt;` |
| `"` | `&quot;` |
| `'` | `&#39;` |
| `&` | `&amp;` |

```
 kept in the shop      <big or small>
                             │   Web.escape(…)
 sent to the browser   &lt;big or small&gt;
                             │
 what the person sees  <big or small>
```

To do this is **to escape** the text. The shop has a method for it, `Web.escape(text)`. Go to the tab **root@target**, and look at who uses it:

```run
grep -A 5 "String show(" /srv/site/App.java
```

Somebody knew it, and did it in two of the three texts.

Before you repair it, look at the ideas that seem good and are not:

| The idea | What happens |
|---|---|
| delete the word `<script>` | there are many more tags, and some of them can also bring a program |
| delete every `<` | *tents < 2 kg* loses a piece, and nobody understands the review |
| escape it when it arrives, before keeping it | the reviews that were already there stay as they were. And an email or a PDF would show `&lt;` |

So: keep what the person wrote, and escape it **at the exit**, each time that you put it in a page.

[[reviews]]

## The one that travels in a link

Look for `lamp` in the box of the website, and look at two things: the address, and the page. The word that you have written comes back in the page, in **two** places.

```
 stored      somebody writes a review   ──►  the shop keeps it  ──►  everybody who reads
 reflected   somebody prepares a link   ──►  a person opens it  ──►  only that person
                /search?q=…                  the shop returns the text at once
```

The second one keeps nothing in the shop. It travels inside the link, in an email or in a message, and the link is of **your** shop, so people trust it.

[[search]]

## A link is not only a text

Each customer can give their website, and their name becomes a link:

```
<a href="https://ada.example/tents">Ada</a>
         └──────────┬───────────┘
          where you go when you press it
```

That address is escaped already, so nobody can get out of the quotes. And it is not enough. An address begins with a word that says **how** to go there: `https:`, `mailto:`… There is one, `javascript:`, that does not go anywhere: what comes after it is a program, and it runs when you press the link.

There is no strange character in it, so there is nothing to escape. You know this situation from the `ORDER BY` of **Trust No Input**. When the text chooses *what happens*, use a **list of what is allowed**.

[[website]]

## The second wall

You have repaired the places that you know. One day, somebody will write another page in a hurry. For that day there is a header, the **Content Security Policy**, or CSP. With it, the shop says to the browser which things it may use:

```
Content-Security-Policy: default-src 'self'
                         └────┬────┘ └─┬──┘
                         everything   only from this same website, from its own files
```

A program that is written **inside** the page does not come from a file. So the browser does not run it, even if somebody forgets to escape a text.

It has a price: the shop cannot write its own programs inside the page either. This shop has none, so for you it is free.

In this code, a reply can bring a header with `.header("Name", "value")`. The shop has more than one page, so find **the place where all of them go through**.

[[wall]]

You can see it work, if you want: take away one of your `Web.escape`, restart, and write the golden review again. The page stays white. Then put the `Web.escape` back.

## Who opened the link?

On the morning after a bad night, you find this address in `/var/log/site/last-night.log`:

```
/search?q=%3Cscript+src%3D%2F%2Flantern-gifts.example%2Fg.js%3E%3C%2Fscript%3E
```

You know the `%` from **Trust No Input**. Three more: `%3C` is `<`, `%3E` is `>`, and `%3D` is `=`. The `src` says that the program is in a file of another website.

Be careful with what these lines mean. In the other rooms, the address in a line was the one of the attacker. Here, somebody has sent a link to many people. **Each line is a person who has opened it**, and in their browser the program has run.

But before you send a link, you try it. One of those addresses belongs to who prepared it. Look at what each one did before:

```run
grep %3C /var/log/site/last-night.log
```

[[victims]]

[[alarm]]

## The other side

In the **Web Security Academy**, these two are the two ways of this room:

1. [Reflected XSS into HTML context with nothing encoded](https://portswigger.net/web-security/cross-site-scripting/reflected/lab-html-context-nothing-encoded)
2. [Stored XSS into HTML context with nothing encoded](https://portswigger.net/web-security/cross-site-scripting/stored/lab-html-context-nothing-encoded)

They ask you to call `alert`. It is a function of JavaScript that opens a small window with a message: `alert(1)`. It does no harm and everybody can see it, so in this job it is the usual way of showing that a program has run.

[[outside]]

## What you can do now

You can look at a page and ask of each text: *who has written this, and where does it land?*

| It lands in | You need |
|---|---|
| the page | `Web.escape` at the exit |
| the value of a box | the same, and its quotes |
| a link | the escape, and a list of the ways that are allowed |
| any place that you have forgotten | a CSP |

And tell Leo that nobody has attacked anything. It was his parenthesis.

Write your five lines in the notebook. The next room is **One Command Too Many**. It is the last of this family, and the most serious one.
