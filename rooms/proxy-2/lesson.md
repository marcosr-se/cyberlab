## The shop speaks Italian to me

Nina looks at the shop from her telephone, and she writes to Ada:

> *At five past ten the lamps were in Italian. I do not speak Italian. At seven minutes past ten they were in Spanish again. I have not touched anything. Is the shop on holiday?*

The program has not changed for a week. But on Monday Ada put something **in front** of it, so that the shop would be quicker.

Press **Start machine**. First comes somebody from Italy, and then Nina. The browser says the language in a header, `Accept-Language`:

```run
curl -s -i -H "Accept-Language: it" http://localhost/lamps
curl -s -i -H "Accept-Language: es" http://localhost/lamps
```

Nina has received the page of the Italian. Look at the headers of the two answers: there is an `X-Cache`, and it has changed from `miss` to `hit`.

Wait one minute, and send only the second one. Now she has her Spanish.

## Who else reads your letter?

In the drawings of the other rooms there was a browser and a shop. In real life there are more people on the way:

```
 the browser ──►  proxy / CDN ──►  cache ──►  balancer ──►  the program of Leo
                                     │
                                     └── "I have a copy of this. I answer, and the program can rest"
```

| Program | What it does |
|---|---|
| **proxy** in front (*reverse proxy*) | receives everything, takes care of HTTPS, and sends each thing to its place |
| **cache** | keeps copies of the answers. When the copies are in many countries, near the people, it is called a **CDN** |
| **balancer** | shares the work among several machines that are the same |

They all read the same request. And when two programs read the same thing **in different ways**, there is a hole between them. This room has four of those holes.

A cache has to decide if two requests are *the same one*. For that, it takes some pieces of the request and makes a **key**. If it has a copy with that key, it is a **hit**, and the shop does not notice anything. If not, a **miss**: it asks the shop.

In this lab, the cache and the shop are two halves of one file. The cache is the first one:

```run
grep -A 3 "String key(" /srv/site/App.java
```

[[language]]

You will repair it later, with something worse that has the same cause. First, two things about what the shop believes.

## What am I called?

An email cannot have a link such as `/new-password`. It needs the whole address, with the name of the shop. Where does the program take that name from?

```run
grep -A 5 "String home(" /srv/site/App.java
```

From the request. The browser always sends a header `Host`, because one machine can have many websites. And a proxy, when it changes the `Host`, writes the first one in `X-Forwarded-Host`. It is comfortable: it works in the computer of Leo and in the shop, without touching anything.

But who writes a request? You know it from **How the Web Talks**. Somebody asks for a new password **for Mia**, and says that the shop is called something else:

```run
curl -s -o /dev/null -H "Host: lamps-today.example" -d "user=mia" http://localhost/forgot
tail -1 /var/log/site/emails.log
```

Read that email with the eyes of Mia. The shop has really sent it. The code is good. But the link goes to another house, and it takes the code with it.

And now, the same lie with a cache in the middle. One visitor asks for a page of the lamps:

```run
curl -s -o /dev/null -H "X-Forwarded-Host: lamps-today.example" "http://localhost/lamps?page=2"
```

And then comes a normal one, who does not write anything strange:

```run
curl -s "http://localhost/lamps?page=2" | grep "Log in"
```

```
 one visitor:  /lamps?page=2  + X-Forwarded-Host   ──►  the shop writes the link with it
                       │                                       │
                       │  the key does not have the header     ▼
 all the others: /lamps?page=2   ◄──────────────────  the copy, with that link inside
```

This is **web cache poisoning**. One person writes something that changes the page and that is **not in the key**. The cache gives it to everybody who comes later. They have not pressed any strange link.

There are two mistakes, one in each half. The one of the cache is its key, and you will arrive there. The one of the shop comes first: it should not ask a stranger what it is called. It is in its settings:

```run
cat /srv/site/settings.json
```

The program has already read them. `settings.get("home")` gives you the name.

[[link]]

## Where do you come from?

This shop has the brake of **The Front Door**: ten wrong passwords from one address, and that address waits.

But for the shop now everybody comes from the same place. Who knocks at its door is always the cache. So the cache writes the address of the visitor in a header, `X-Forwarded-For`. If there was something in it, it adds its own **at the end**:

```
 the visitor writes this        X-Forwarded-For: 198.51.100.7
 the cache adds                 X-Forwarded-For: 198.51.100.7, 203.0.113.8
                                                 └─────┬────┘  └────┬────┘
                                                  a stranger     our cache
                                                  says it         has seen it
```

And the shop takes one of them:

```run
grep -A 3 "String visitor(" /srv/site/App.java
```

| What somebody does | What the brake sees |
|---|---|
| writes a new address in each attempt | a new visitor each time. There is no brake |
| writes the address of Leo, and fails ten times | Leo has failed ten times, and now he has to wait |

The rule is not *do not believe the header*. It is *believe only the piece that one of ours has written*.

[[address]]

> With two programs of ours in front, the good one is the second from the end. Many frameworks have a setting for it, with a name such as *trusted proxies*. And it is only true if nobody can knock at the door of the shop **without** going through the cache: close that way with the firewall.

## The photo that was not a photo

Now the second half of the cache. Which answers does it keep?

```run
grep -A 4 "boolean keep(" /srv/site/App.java
```

What ends in `.png` is a photo, and a photo is the same for everybody. It sounds good. Now look at how the shop reads the same address:

```run
grep -n "/account" /srv/site/App.java
```

For the shop, `/account/` followed by **anything** is the account of who is asking.

```
 /account/lamp.png

    the cache:   it ends in .png        ──►  a photo. I keep it for everybody
    the shop:    it begins by /account  ──►  the telephone and the address of this person
```

Somebody sends a link to Mia: *look at this lamp!* She presses it. It is a link of the real shop, and her cookie goes with it:

```run
curl -s -o /dev/null -b "session=$(cat /root/files/mia.session)" http://localhost/account/lamp.png
```

You have one minute. You are nobody, you do not have any cookie, and you ask for the same photo.

[[photo]]

This is **web cache deception**. Compare the two:

| | Who writes | Who receives |
|---|---|---|
| **poisoning** | the attacker puts something in the copy | the customers |
| **deception** | the customer, without knowing it, leaves her page in the copy | the attacker |

## Who knows what can be kept?

The cache cannot guess it from a name. The one who knows is the program that makes the page, and there is a header to say it:

| The answer says | It means |
|---|---|
| `Cache-Control: public, max-age=60` | anybody can keep it, for 60 seconds |
| `Cache-Control: private` | only the browser of this person can keep it |
| `Cache-Control: no-store` | nobody keeps it, not even the browser |
| `Vary: Accept-Language` | this page changes with that header: put it in your key |

Be careful with `no-cache`: its name lies. It means *you may keep it, but ask me before you use it*.

For the page of a person, people write `private, no-store`. The second word is enough by itself. The first one also says why.

This shop already says `public` in the lamps and in the photos. The cache does not listen to it, and the account does not say anything. So there are **three** repairs, one for each hole:

1. the **key** has everything that changes the page: also the language. There is a method that knows it, `language(request)`
2. the cache **keeps** only what the shop has called `public`, and it does not look at the name any more
3. the **account** says that it is of one person

A `Reply` has its headers in a `Map`, called `headers`:

```java
reply.headers.getOrDefault("Cache-Control", "")     // what the shop has said, or nothing
```

[[cache]]

## Where does this request end?

The last hole is the most difficult one. You will not repair it with your hands today, but you have to recognise its name: **request smuggling**.

Between the program in front and the shop there is one line, always open. The requests of all the visitors go through it, one behind another, as the wagons of a train. So each program has to know **where one ends**. HTTP/1.1 has two ways of saying it:

| | | |
|---|---|---|
| `Content-Length: 11` | *the body has 11 bytes* | you count |
| `Transfer-Encoding: chunked` | *the body comes in pieces* | each piece says its size, and one of size 0 is the end |

What if a request brings **the two**, and they do not say the same?

```
 what goes through the line     ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓░░░░░░
 the program in front reads     └────── one request ─────┘
 the shop reads                 └─── one request ──┘└────┘  ◄── "the beginning of the next one"

 and then comes the next one    ░░░░░░▓▓▓▓▓▓▓▓▓▓▓▓▓
                                └── of a stranger, and stuck to the request of Mia
```

That piece never went through the rules of the program in front, because for it there was no second request. And who comes behind, who has done nothing, pays for it.

Nobody has written a bad line in the shop. Two good programs, of two companies, do not agree. It is closed like this:

| | |
|---|---|
| **one way of reading** | the rule of HTTP says that this request ought to be an error. The one in front refuses it, and closes the line |
| **do not translate** | in HTTP/2, each message says its size in only one way. But many programs speak HTTP/2 with the browser, and HTTP/1.1 with the shop. Then the doubt comes back: HTTP/2, up to the end |
| **do not write your own reader** | and keep up to date the ones that you use. These mistakes are found every year |

[[end]]

## One page, and many eyes

This is the record of the cache of last night. In those days a copy lived for **one hour**:

```run
head -4 /var/log/site/last-night.log
```

```
2027-07-12T18:04:11Z  203.0.113.8  5ecb845c  /lamps  hit
└────────1─────────┘  └────2────┘  └──3───┘  └──4─┘  └5┘
        when           the visitor  session   page    a copy, or not
                                    (- is nobody)
```

A `hit` in `/lamps` is the cache doing its work. A `hit` in the page of a person is another thing. Who received it, and whose was it? The page was made for the one of the `miss`.

Somebody had put a link in a forum of lamps. The first person who pressed it had the session open.

[[page]]

[[people]]

## The other side

In the **Web Security Academy**, one for each hole. The four with Burp and its *Repeater*:

1. [Basic password reset poisoning](https://portswigger.net/web-security/host-header/exploiting/password-reset-poisoning/lab-host-header-basic-password-reset-poisoning): the email of Mia
2. [Web cache poisoning with an unkeyed header](https://portswigger.net/web-security/web-cache-poisoning/exploiting-design-flaws/lab-web-cache-poisoning-with-an-unkeyed-header): try first with a `?` of your own, so that you do not poison yourself
3. [Exploiting path mapping for web cache deception](https://portswigger.net/web-security/web-cache-deception/lab-wcd-exploiting-path-mapping): the photo
4. [HTTP request smuggling, basic CL.TE vulnerability](https://portswigger.net/web-security/request-smuggling/lab-basic-cl-te): for this one, read first the page of their topic, slowly. `CL` and `TE` are the two headers of the table

If the fourth one takes you more than an hour, look at its solution and draw the train. It is the normal thing.

[[outside]]

## What you can do now

When there is something in front of your program, ask four things:

1. What do I believe because it is in a header? **Who wrote it?**
2. What changes the page, and is not in the key?
3. Who says what can be kept: a name, or the program that knows it?
4. Do the two agree about where a request ends?

And tell Nina that the shop is not on holiday. It had a very good memory, and it did not look at who it was speaking to.

Write your five lines in the notebook. The next room is **JavaScript That Hides**: this time, what is on the way is a program, and it does not want you to read it.
