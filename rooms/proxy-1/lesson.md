## Somebody in the middle, and it is you

With `curl` you wrote requests from nothing. That is hard when a page sends twenty values. It is easier to let the browser prepare the request, **stop it on the way**, change one thing and let it go on.

The program that does that is a **proxy**:

```
 browser ───► proxy ───► website
              ▲
              └── you read and change what goes through
```

You can do this whole room in two ways: with `curl`, which you know, or with **Burp**, the proxy that almost every web tester uses. The lesson explains both, and you may change from one to the other.

Press **Start machine** and then **Open the website**. It is the page of a cinema that sells tickets.

## Look before you touch

Every browser can show the requests that it makes. In Safari, turn it on once: *Settings → Advanced → Show features for web developers*.

1. In the page of the cinema, press **Option+Command+I** (**F12** on Windows and Linux) and open the *Network* tab.
2. Buy two tickets in the page.
3. Click on the request called `buy`. In Safari, go to the end of *Headers*, to *Request Data*. In Chrome, open *Payload*.

Those are the values that your browser has sent. You did not write all of them. A form can have values that travel and are not drawn, like this one:

```
<input type="hidden" name="colour" value="blue">     ◄── sends colour=blue
```

`curl http://target/` shows the whole form of the cinema, with its hidden values.

[[predict]]

## Way one: write it with curl

This is the same purchase, written by hand, as in **How the Web Talks**:

```run
curl -d "price=9&row=F&seats=2" http://target/buy
```

The cinema sells you two tickets, and it does not notice that there was no browser. To change a value, press the **up arrow**, edit the command and press Enter.

## Way two: stop it with Burp

Burp goes on your own computer, not in the lab. Look for *Burp Suite Community Edition* on `portswigger.net`. It is free. On a Mac with an Apple chip, choose the version for Apple Silicon. When you open it, accept *Temporary project* and the default settings.

1. Go to **Proxy → Intercept** and press **Open browser**. That browser already goes through Burp.
2. In that browser, open `http://127.0.0.1:8088/`.
3. In Burp, turn the switch to **Intercept on**. From now on, Burp stops every request.
4. Press *Buy* in the page. The page waits, and the request appears in Burp as text.
5. The last line is the body: `price=9&row=F&seats=2`. Click on it, change what you want and press **Forward**.

When you finish, turn the switch to **Intercept off**. If you forget, every page will seem frozen: it is waiting for you.

## Your price

Choose one of the two ways, and tell the cinema what you want to pay.

[[price]]

## Checks that live in your house

The page of the cinema checks the number of seats with JavaScript, a language that runs **in your browser**. So that check is under your control:

```
  YOUR COMPUTER                     │   THE SERVER
                                    │
  page ─► "more than 4? stop!" ─► request ─► sells the ticket
          └── you can skip this ┘   │        └── nobody checks here
```

[[seats]]

## The same request, again and again

A tester sends the same request many times, with one small change each time. With `curl`, that is the up arrow. In Burp there is a tool for it, the **Repeater**:

1. Go to **Proxy → HTTP history**. It has everything that has gone through Burp.
2. Right-click on the request `/buy` and choose **Send to Repeater**.
3. Go to the **Repeater** tab. Change the text of the request and press **Send**. The response appears next to it.

[[seat]]

## The browser's name

Each browser introduces itself with the `User-Agent` header. It is only a text. Your browser says that it is Safari because it wants to.

With `curl`, the option `-A` (*agent*) writes that name:

```run
curl -A "Safari" http://target/app
```

In Burp, it is one of the first lines of the request, `User-Agent: …`. Open `/app` from the link in the page, send that request to the Repeater and change the line.

[[agent]]

## Now you are the programmer

You have changed three values that the cinema believed: `price`, `seats` and `row`. In all of them, the browser decided and the server obeyed.

[[server]]

## What you can do now

You can catch any request, read it, change it and send it as many times as you want. The rest of the web rooms start from here.

Write your five lines in the notebook. Next comes **Python for Java Developers**. If you want to use this first, **Not Your Invoice** is open too: your first complete attack, with its repair.
