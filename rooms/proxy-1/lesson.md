## Somebody in the middle, and it is you

With `curl` you wrote requests from nothing. That is hard when a page sends twenty values. It is easier to let the browser prepare the request, **stop it on the way**, change one thing and let it go on.

The program that does that is a **proxy**:

```
 browser ───► proxy ───► website
              ▲
              └── you read and change what goes through
```

Press **Start machine** and then **Open the website**. It is the box office of a cinema.

## First, the tools that you already have

Every browser can show the requests that it makes. In Safari, turn it on once: *Settings → Advanced → Show features for web developers*. Then press **Option+Command+I** and open the *Network* tab.

Buy two tickets in the page and click on the request called `buy`.

[[predict]]

Those tools are good for looking. To change things, you need the proxy.

## Burp Suite

**Burp** is the proxy that almost every web tester uses. The *Community* edition is free. Install it on your Mac, not in the lab: look for *Burp Suite Community Edition* on `portswigger.net` and choose the version for Apple Silicon.

1. Open Burp. Accept *Temporary project* and the default settings.
2. Go to **Proxy → Intercept** and press **Open browser**. It opens a browser that already goes through Burp.
3. In that browser, open `http://127.0.0.1:8088/`.

| Place in Burp | What it is for |
|---|---|
| **Proxy → Intercept** | stops each request until you press *Forward* |
| **Proxy → HTTP history** | the list of everything that has gone through |
| **Repeater** | sends one request again and again, with your changes |

While *Intercept* is on, the page will seem frozen: it is waiting for you. Turn it off when you do not need it.

> If you prefer not to install it now, you can do the whole room with `curl` in the terminal. The hints say how. But come back to Burp: from the next stage on, it saves a lot of time.

[[price]]

## Checks that live in your house

The page of the cinema checks the number of seats with JavaScript. That code runs **in your browser**, so it is under your control:

```
  YOUR COMPUTER                     │   THE SERVER
                                    │
  page ─► "more than 4? stop!" ─► request ─► sells the ticket
          └── you can skip this ┘   │        └── nobody checks here
```

[[seats]]

[[seat]]

## The browser's name

Each browser introduces itself with the `User-Agent` header. It is only a text. Your browser says that it is Safari because it wants to.

[[agent]]

[[server]]

## What you can do now

You can catch any request, read it, change it and send it as many times as you want. The rest of the web rooms start from here.

Write your five lines in the notebook.
