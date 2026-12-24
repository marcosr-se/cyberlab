## A conversation in plain text

When you open a page, your browser sends a short text to the server, and the server sends another one back. That is all. The rules of that conversation are called **HTTP**.

```
  browser                                   server
     │ ── request:  "give me /forecast" ──►   │
     │ ◄─ response: "200 OK, here it is" ──   │
```

The browser hides this conversation. In this room you will write it yourself, because almost every attack on a website is **a request that the browser would never send**.

Press **Start machine**. When it is ready, press **Open the website** too, and take a look at the weather station.

## The two texts

This is a real **request**:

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
<!doctype html>                       ◄── body: the page itself
<h1>Forecast for today</h1>
```

The **status code** says how it went:

| Code | It means | Example |
|---|---|---|
| 2xx | it went well | `200 OK` |
| 3xx | go somewhere else | `302 Found` |
| 4xx | **you** made a mistake | `403 Forbidden`, `404 Not Found` |
| 5xx | the **server** made a mistake | `500 Internal Server Error` |

## Your new browser

`curl` sends a request and shows the response. It does not draw anything.

| You type | You get |
|---|---|
| `curl http://target/` | only the body |
| `curl -i http://target/` | status, headers and body (*include*) |

In the lab, the terminal uses the name `target`. The button *Open the website* shows you the same site in your browser with another address, `127.0.0.1:8088`, because your Mac is outside the lab's network.

[[status]]

[[comment]]

[[header]]

## Sending data in the address

After the `?` come the **parameters**, as `name=value`. If there are several, `&` goes between them:

```
http://target/search?text=rain&page=2
                     └───┬───┘ └──┬─┘
                    parameter   parameter
```

In a Java program they would be the arguments of a method: `search("rain", 2)`. The difference is that here **the visitor writes the arguments**, and can write anything.

In the terminal, always put these addresses between quotes. The `&` means something else for the shell.

[[query]]

## Methods: asking and sending

| Method | Used to | Where the data goes |
|---|---|---|
| `GET` | ask for something | in the address |
| `POST` | send something: a form, a password | in the body of the request |

This is a form in HTML, and what the browser sends when you press the button:

```
<form method="post" action="/login">        POST /login HTTP/1.1
  <input name="user">              ──►      
</form>                                     user=marta
```

`curl -d` sends a `POST` with the data that you write:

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

With `curl` you bring the cookie with `-b`:

```
curl -b "colour=blue" http://target/
```

The question of an attacker is always the same: *what if I bring a different one?*

[[cookie]]

[[trust]]

> This is the most important idea in web security: **everything that comes from the visitor can be a lie.** The address, the form, the cookies and even the name of the browser.

## Go somewhere else

With a code `3xx`, the server says that the page is in another place, and the header `Location` says where. The browser goes there without telling you. `curl` stays, unless you use `-L`.

[[redirect]]

## What you can do now

You can read a request and a response, and write any request that you like, with no browser in between.

Write your five lines in the notebook. Next in this trial comes **Not Your Invoice**: your first complete room, with attack, fix and detection.
