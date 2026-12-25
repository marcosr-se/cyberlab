## Now it works. With everybody

*Lamps & Sea* is a magazine, and it has an agreement with Lantern Supplies: beside each article, a reader can see their points of the club. On Tuesday the points did not come out. In the browser there was a red line that spoke of something called *CORS*.

Leo looked for that line in a forum. He copied four lines of code, and the points came out. The magazine sent him a cake.

He repaired it for the magazine. Let us see who else has a piece of the cake.

Press **Start machine** and then **Open the website**. It is the club, and you are Mia: in this lab you do not have to log in. Now open another tab, with this address:

```
http://localhost:8088/street
```

It is the page of a stranger. It is in the same machine, because there is only one, but for your browser it is **another website**: its name is `localhost`, and the one of the club is `127.0.0.1`. Press its first button.

[[phone]]

## Whose page is this?

A browser has many websites open at the same time: the bank, the club, a page of free lamps. All of them can run programs, as you saw in **Someone Else's Script**. What stops the free lamps from reading the bank?

The browser puts a surname to each page. It is its **origin**, and it has three pieces:

```
 https://lantern.example:443/orders?page=2
 └─┬─┘   └──────┬──────┘ └┬┘ └─────┬─────┘
 scheme        name      port    this does not count
 └────────── origin ───────┘
```

If one of the three changes, it is somebody else. The port is not written when it is the usual one: 80 in `http`, 443 in `https`.

[[origin]]

And this is the rule. It is called the **same-origin policy**, and every browser has it:

| A page of another origin wants to | Can it? |
|---|---|
| **send** something to your shop: a form, a photo that it asks for | yes. It is the problem of **Clicks You Never Made** |
| **read** what your shop answers | **no** |
| put your page inside of its own | yes, if you do not say anything |

So the attack of that room was blind: the change was done, and the attacker did not see the answer. Reading is another thing, and there the browser is a good wall.

## A hole in the wall, with permission

The wall is also in the way of friends. The magazine is another origin, and it has to read the points. So the shop can give a permission, in a header of the answer. This is **CORS**, *cross-origin resource sharing*:

```
 a page of the magazine                                       the shop

  "bring me /me"  ────  GET /me                          ───►  looks for the points
                        Origin: https://magazine.example       (the browser writes this one)

                  ◄───  200 OK, and the data             ────
                        Access-Control-Allow-Origin: https://magazine.example
  the browser looks:
  is it the origin of this page?   yes: the page can read it
                                   no, or nothing: a red line, and the page has nothing
```

Look at where the lock is. The request **has arrived**, and the shop **has answered**. It is the browser of the visitor that gives the answer to the page, or keeps it.

| The header of the answer | It says |
|---|---|
| `Access-Control-Allow-Origin: https://…` | the pages of this origin may read me. Only **one** origin fits here |
| `Access-Control-Allow-Origin: *` | everybody may read me. Good for the weather. It does not work together with cookies |
| `Access-Control-Allow-Credentials: true` | also when the request came with a cookie |

[[read]]

> And `curl`? It is not a browser, and it reads everything. CORS does not protect the shop from whoever asks. It protects **Mia**, who has her session open and has gone to see a page of lamps.

## May I?

A form can only send a `GET` or a `POST`. Those could always travel, so the browser sends them without asking. But a program in a page can want more: a `PATCH`, or a body in JSON. For those, the browser **asks first**. It sends a request with the method `OPTIONS`, without the cookie and without the data. It is called the **preflight**:

```run
curl -s -i -X OPTIONS -H "Origin: https://m.lantern.example" -H "Access-Control-Request-Method: PATCH" http://localhost/me
```

If the answer does not say that this origin may do a `PATCH`, the real one never goes out.

`https://m.lantern.example` is the page of the club for telephones. It is ours, but its name is another one, so for the browser it is another origin. It also needs permission.

## The lines of the forum

Now read what Leo copied:

```run
grep -A 7 "Web.Reply share(" /srv/site/App.java
```

*Who are you? The free lamps? Then I write that the free lamps may read me.* It is a guard that asks for your name, and writes it in the list.

There are three classic mistakes here. You will see them again and again:

| The mistake | Who comes in |
|---|---|
| return whatever origin asks | everybody |
| look only at a piece: `endsWith("lantern.example")`, `startsWith("https://magazine.example")` | `https://prizes-lantern.example`, or `https://magazine.example.gifts.example`. Those names can be bought |
| trust `null` | the browser writes `Origin: null` when a page has no clear origin, such as a file, or a frame that is closed in a box. Any website can make one of those |

You know the repair, because it is the one of always: **a list, and compare the whole text**. In Java, a list to look in is a `Set`:

```java
static final Set<String> READERS = Set.of("https://one.example", "https://two.example");
…
READERS.contains(origin)     // true or false. But with null, it breaks: look at that first
```

And one header more. There are programs on the way that keep a copy of an answer, to be quicker. If the answer changes with the `Origin`, you have to say so, or somebody will receive the copy of another one: `Vary: Origin`. The next room is about those copies.

[[cors]]

Restart, and press the button of the stranger again.

## The glass over the button

In the page of the stranger there is a second thing: *You have won a lamp!* Press **I want my lamp**. Nothing happens. Now go back to the tab of the club, and reload it. How many points do you have?

Reload the page of the stranger too, and mark **show the glass**.

```
 what you see                 what is there

 ┌───────────────────┐        ┌───────────────────┐   the page of the club, whole and
 │  I want my lamp   │        │ Give 50 points…   │   transparent. Your click stops here
 └───────────────────┘        └───────────────────┘
                              ┌───────────────────┐
                              │  I want my lamp   │   the button that you wanted
                              └───────────────────┘
```

A page can have another one inside, in an `<iframe>`. This one has the club, and has made it invisible. It is called **clickjacking**: they steal a click.

Think of your walls. The stranger has not read anything. The form is the real one, with its **token** inside. The click was of a person. Every wall says that all is well.

> In a real shop there is one more. If the cookie says `SameSite=Lax`, it does not travel to a page inside of another website, and the club would come out without a session. But this magazine needs the cookie, so this shop wrote `SameSite=None`. Each permission opens more than one thing.

What is missing is one sentence: *do not put me inside of anybody*. There are two ways of saying it:

| The header | |
|---|---|
| `Content-Security-Policy: … frame-ancestors 'none'` | the one of today. `'none'` is nobody, `'self'` is only our own pages |
| `X-Frame-Options: DENY` | the old one, for old browsers. Its other value is `SAMEORIGIN` |

This shop already has a CSP, `default-src 'self'`. It looks as if it covered everything, and it does not: `frame-ancestors` is one of the rules that `default-src` **does not fill**. If you do not write it, anybody can.

The rules of a CSP go in the same text, with a `;` between them.

[[frame]]

## A conversation

The third thing is the chat. HTTP is for questions: one request, one answer, goodbye. In a chat the shop also has to speak first. For that there is the **WebSocket**: it begins as a normal request, and then the line stays open.

```
 GET /chat                                     ───►   ┐
 Upgrade: websocket                                   │ a normal request, with its
 Origin: https://lantern.example                      │ cookie and its Origin
 Cookie: session=…                                    ┘
                                               ◄───   101 Switching Protocols
 ─────────── from here it is not HTTP any more ───────────
 "points"                                      ───►
                                               ◄───   "you have 1000 points"
                                               ◄───   "your lamp is on its way"
```

In this machine, `chat` plays the browser of Mia. First you say in which website she is, and then what is sent:

```run
chat https://lantern.example points "order 1042"
```

And now she is in the page of the free lamps:

```run
chat https://free-lamps.example points "order 1042"
```

It is the same. But you have just closed that door with CORS, haven't you? No: **CORS does not look at WebSockets**. Any page can begin one. The cookie of this shop says `SameSite=None`, so it goes too, and here it can also **read** what comes. The browser does only one thing for you: it writes the true `Origin`. The one who has to look at it is the shop.

```run
grep -A 4 "Web.Reply chat(" /srv/site/App.java
```

The chat is only in our two pages, `https://lantern.example` and `https://m.lantern.example`. The magazine does not have it.

[[chat]]

That is the door. Inside, there is another question, and here somebody did it well:

```run
grep -A 10 "String answer(" /srv/site/App.java
```

A conversation can last for hours, and each message is a request, although it does not look like one. So with **each message** the program looks at who is asking and whose the order is, as in **Not Your Invoice**. Text that comes from a chat is also the text of a stranger: it needs its `Web.escape` before it goes in a page.

> **Two windows that talk.** With `postMessage`, a page can send a message to another one that it has inside, although it is of another origin. There the rule has two halves. Who sends says **for whom** it is, and never `*` if there is something private. Who receives looks at `event.origin`, the whole of it, before believing anything.

## A page in one minute

You have met many headers, one by one. This is the whole list. Ask for the front page with `curl -i`, and read down:

| The header | It says to the browser | If it is missing |
|---|---|---|
| `Strict-Transport-Security` | come always by HTTPS. Do not even try the other one | any visit that begins with `http` can go without encryption. With it, only the very first one |
| `Content-Security-Policy` | where the programs come from, and who puts me in a frame | there is no second wall |
| `X-Content-Type-Options: nosniff` | do not guess what this file is | a photo can become a page |
| `Referrer-Policy` | how much of my address you tell to the next website | today's browsers only tell the origin |
| `Set-Cookie` | does it have `HttpOnly`, `Secure` and `SameSite`? | you know the three |
| `Access-Control-Allow-Origin` | who can read me | **nobody can: that is good** |

The last one is the opposite of the others. When it is there, ask why.

## Who has read it?

Before the forum, the rule was another one: Leo looked if the name **ended** in `lantern.example`, or if it was the magazine. This is what the shop wrote last night, with that rule:

```run
head -4 /var/log/site/readers.log
```

```
2027-07-08T18:04:11Z  ruth  GET  /me  https://magazine.example  yes
└────────1─────────┘  └─2┘  └3┘  └4┘  └──────────5───────────┘  └6┘
        when          whose          the page where it came from  permission to read
```

A `-` is our own page: when a page asks its own origin with a `GET`, the browser does not write any `Origin`.

Now, two things. A `no` is not a theft: the page received nothing. And an `OPTIONS` is only a *may I?*, without data.

[[foreign]]

[[people]]

## The other side

In the **Web Security Academy**, one for each wall. In the three you write a small page in the *exploit server* that they give you, as in **Clicks You Never Made**:

1. [CORS vulnerability with basic origin reflection](https://portswigger.net/web-security/cors/lab-basic-origin-reflection-attack): the lines of the forum
2. [Basic clickjacking with CSRF token protection](https://portswigger.net/web-security/clickjacking/lab-basic-csrf-protected): you will need patience to put one button over the other
3. [Cross-site WebSocket hijacking](https://portswigger.net/web-security/websockets/cross-site-websocket-hijacking/lab): the chat remembers what was said

In the third one, the solution of the page uses *Collaborator*, a tool of the version of Burp that you pay for. You do not need it: what the chat says can also go to your exploit server, inside of an address, and you read it in its *Access log*.

[[outside]]

## What you can do now

For each answer of your shop, you know how to ask **who may read it**:

1. Does another website need it? Then a short list, with the names whole.
2. Can somebody put this page under a glass?
3. Is there a door that does not hang up? Then nobody looks at the `Origin` for you.

And write to the magazine: the points go on working, and the cake was very good.

Write your five lines in the notebook. The next room is **Two Readers, One Request**. Remember those programs on the way that keep copies: there, one of them gives the page of Mia to somebody else, and nobody has asked it to.
