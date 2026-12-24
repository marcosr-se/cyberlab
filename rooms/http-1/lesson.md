## A conversation in plain text

When you open a page, your browser sends a short text to the server, and the server sends another one back. That is all. You saw it in **Watching the Wire**: the language of that conversation is **HTTP**.

```
  browser                                   server
     │ ── request:  "give me /forecast" ──►   │
     │ ◄─ response: "200 OK, here it is" ──   │
```

The browser hides this conversation. In this room you will write it yourself, because almost every attack on a website is **a request that the browser would never send**.

Press **Start machine**. When it is ready, press **Open the website** too, and take a look at the weather station.

## The two texts

This is a **request**:

```
GET /forecast?day=today HTTP/1.1      ◄── method, page, version
Host: target                          ◄── headers: "name: value"
User-Agent: Safari
```

And this is its **response**:

```
HTTP/1.1 200 OK                       ◄── status
Content-Type: text/html               ◄── headers
                                      ◄── an empty line
<h1>Forecast for today</h1>           ◄── body: the page itself
<p>Nothing special.</p>
```

In the names of the headers, small and capital letters are the same: `Content-Type` or `Content-type`.

## Your new browser

`curl` sends a request and shows the response. It does not draw anything: you see the text as it arrives.

It needs the full address of the page, which is called the **URL**:

```
http://target:8080/forecast
└─┬─┘  └─┬──┘ └┬─┘ └───┬──┘
language machine port   page
```

Without a port, it is 80. When the page is only `/`, it is the **front page** of the site.

| You type | You get |
|---|---|
| `curl http://target/forecast` | only the body |
| `curl -i http://target/forecast` | status, headers and body (*include*) |
| `curl -s http://target/forecast` | only the body, and *silent*. Use it with a pipe: without it, `curl` draws a table of its progress |
| `curl http://target:8080/` | the front page of a website on port 8080 |

Try these two and compare them:

```run
curl http://target/forecast
curl -i http://target/forecast
```

The line that starts with `<style>` is only the colours of the page. Ignore it.

The button *Open the website* uses another address, `127.0.0.1:8088`, because your own computer is outside the lab's network. It is the same site.

## A number says how it went

The first line of the response has a **status code**. The first digit tells you almost everything:

| Code | It means | The ones that you will see most |
|---|---|---|
| 2xx | it went well | `200 OK` |
| 3xx | go somewhere else | `302 Found` |
| 4xx | **you** made a mistake | `401`, `403`, `404` |
| 5xx | the **server** made a mistake | `500 Internal Server Error` |

Three codes matter a lot in security:

| Code | The server says |
|---|---|
| `401 Unauthorized` | your password is wrong or missing |
| `403 Forbidden` | you may not see this |
| `404 Not Found` | there is nothing with that name |

[[status]]

## What the browser does not show

Pages are written in **HTML**. The words between `<` and `>` are **tags**: they tell the browser how to draw the text.

```
<h1>Forecast</h1>                  ◄── a title
<p>It will <b>rain</b> today.</p>  ◄── a paragraph, with one word in bold
<!-- ask Omar about this -->       ◄── a comment, like /* */ in Java
```

A comment arrives with the page, but the browser does not draw it. The headers arrive too, and the browser does not draw them either.

[[comment]]

[[header]]

## Sending data in the address

After the `?` come the **parameters**, as the `name=value` that you know. If there are several, `&` goes between them:

```
http://target/search?text=rain&page=2
                     └───┬───┘ └──┬─┘
                    parameter   parameter
```

In a Java program they would be the arguments of a method: `search("rain", 2)`. The difference is that here **the visitor writes the arguments**, and can write anything.

In the terminal, always put these addresses between quotes. The `&` means something else for the shell.

```run
curl "http://target/forecast?day=today"
```

[[query]]

## GET asks, POST sends

The first word of a request is the **method**. There are two that you will see every day:

| | `GET` | `POST` |
|---|---|---|
| Used to | ask for a page | send something: a form, a password |
| The data goes | in the address, after the `?` | in the body of the request |
| In the log of the server | you can see the data | you only see the page |

```
GET /search?text=rain HTTP/1.1        POST /login HTTP/1.1
Host: target                          Host: target

                                      user=marta      ◄── the body
```

So, when a log says `POST /login`, somebody has **sent** something to that page.

## A form, written by hand

This is a form in HTML:

```
<form method="post" action="/login">   ◄── the method, and the page that receives it
  <input name="user">                  ◄── a box to write in. Its value is called "user"
  <button>Log in</button>
</form>
```

When you write `marta` and press the button, the browser sends `POST /login`, with `user=marta` in the body.

`curl -d` (*data*) sends the same `POST` without any form:

```
curl -d "user=marta" http://target/login
```

[[post]]

## Cookies: a memory for the web

HTTP forgets everything. Each request is new, and the server does not know that it has already seen you.

A **cookie** solves that. The server gives you a small text, and your browser brings it back in every request:

```
 1st request   ──────────────────────────────────►
               ◄── Set-Cookie: colour=blue ───────   "keep this"
 2nd request   ─── Cookie: colour=blue ──────────►   "here it is"
```

`curl -i` shows you the cookie that the server gives, because it is a header. With `-b` you bring one:

```
curl -b "colour=blue" http://target/
```

The question of an attacker is always the same: *what if I bring a different one?*

[[cookie]]

## Who keeps the truth?

Serious sites do not write anything important in the cookie. They write a long random number, which is called a **session**. The server has a table with the rest:

```
 the cookie                 the table, in the server
 ──────────                 ─────────────────────────────
 session=8f3a91c2…   ───►   8f3a91c2…   marta   staff
                            c07e55d1…   ivan    guest
```

If you change the number, it is not in the table, and you are nobody.

[[trust]]

> This is the most important idea in web security: **everything that comes from the visitor can be a lie.** The address, the form, the cookies and even the name of the browser.

## Go somewhere else

With a code `3xx`, the server says that the page is in another place, and the header `Location` says where. The browser goes there without telling you. `curl` stays, unless you use `-L`.

[[redirect]]

## What you can do now

You can read a request and a response, and write any request that you like, with no browser in between.

Write your five lines in the notebook. Next comes **Between Browser and Server**: how to stop a request on its way and change it.
