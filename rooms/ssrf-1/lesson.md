## That is not my house

Omar writes to Lantern Supplies:

> *My photos are in a small computer that I have at home. I pasted the address of one of them in your page, as it says:* `http://192.168.1.20/`*. But I do not see my photo. I see a page that is called* Stock panel*, and it has a code. Is it mine?*

It is not his. It is yours.

Press **Start machine** and then **Open the website**. You will find two services: one goes to look for a photo that is already on the internet, and the other one asks where a parcel is.

Do the same as Omar: paste `http://192.168.1.20/` in the box of the photo.

[[code]]

## Who made the trip?

Addresses such as `192.168.1.20` are **inside** addresses. They are like *the second door on the right*: they exist in every house, and in each house it is another door. When Omar writes it in his browser, it is his computer. But here it was not his browser that went:

```
 Omar ──── "bring me http://192.168.1.20/" ────►  the shop
                                                     │
      his house                                      │  the shop goes, from INSIDE of its house
   192.168.1.20 = his photos                         ▼
                                               192.168.1.20 = the stock panel
```

The panel had no password, because *only the people of the shop can reach it*. And it was true. But the shop can reach it too, and the shop does whatever it is asked.

This is **SSRF**, *Server-Side Request Forgery*: somebody makes your server ask for something in their place. There is no strange text in it and nothing breaks. It is a servant who is too obedient.

[[who]]

What can be inside:

| Address | What it is |
|---|---|
| `127.0.0.1`, `localhost` | the machine itself. You know it from **Mapping a Target**: there are programs that listen only there, because *nobody from outside can come* |
| `10.…`, `192.168.…`, and from `172.16.…` to `172.31.…` | the network of the house: panels, printers, databases |
| `169.254.169.254` | in the machines that are rented in the cloud, a service that gives the machine **its own keys**, to anybody who asks from inside. In AWS, the new version (**IMDSv2**) first makes you ask for a pass, with a `PUT` and a special header, and most SSRF cannot do that. But many machines still accept the old one |

[[cloud]]

## When you know where to go

Open the program and read the method `parcel`, and the link of the front page:

```run
grep -n "parcel" /srv/site/App.java
```

The shop always talks to the same partner, `parcels.example`. But the whole address goes to the browser, and it comes back from there. Why?

Because it was easy. The visitor only had to say **a number**.

> Whatever you already know, do not ask for it. The address is written in the program, and from the visitor you only take the piece that changes.

And look at that piece too, before you put it in an address: a number of a parcel only has digits. You have a tool for it in Java, `matches`. `[0-9]+` means *one digit or more, and nothing else*:

```java
if (!number.matches("[0-9]+")) return …400…;
```

[[parcel]]

## When you do not know

With the photo it is not so easy. The photos of the customers can be anywhere on the internet, so you cannot write a list of what is allowed.

First, three ideas that seem good:

| The idea | Why it is not enough |
|---|---|
| forbid the texts `localhost`, `127.0.0.1` and `192.168.` | the same address can be written in many ways: `127.1`, `0.0.0.0`, `[::1]`… |
| look at the text, and only let names in | a name is only a label. Anybody can buy `my-lamps.example`, and say that it lives in `192.168.1.20` |
| look at the address before going | and what if the machine of the street answers *it is not here, go to* `http://localhost:9000/`? |

The three have the same mistake: they look at **what somebody wrote**, and not at **where the shop is going to go**.

Look at the method that makes the trip:

```run
grep -A 12 "Answer fetch(" /srv/site/App.java
```

`Street` is a class of this lab, because here there is no internet. It has two methods, and in a real program they have other names:

| Here | In Java | What it does |
|---|---|---|
| `Street.lookup(name)` | `InetAddress.getByName(name)` | from a name to its address |
| `Street.get(address, page)` | an `HttpClient` | asks that machine |

Between one line and the other there is a moment in which you know the **real** address, and you have not gone yet. That is the place.

And Java already knows how to answer if an address is from inside. You do not have to write any list. An `InetAddress` has these questions, and each one answers `true` or `false`:

```java
address.isLoopbackAddress()     // the machine itself: 127.…, ::1
address.isAnyLocalAddress()     // 0.0.0.0, another way of saying the same
address.isSiteLocalAddress()    // 10.…, 172.16 to 172.31, 192.168.…
address.isLinkLocalAddress()    // 169.254.…
```

If one of them says yes, do not go: `throw new IOException("…")`. The method `photo` already knows what to do with it.

[[photo]]

> **In a real program**, there is a detail more. If you look at the address and then the `HttpClient` looks for the name **again**, the answer can have changed in the middle. So you have to go to the same address that you looked at. In this lab, `Street.get` receives the address, and it is already well done.

## Last night

The shop writes down each trip of the photos:

```run
head -3 /var/log/site/last-night.log
```

```
2027-05-20T18:02:11Z  203.0.113.8  http://photos.example/f214.png  203.0.113.20  200
└────────1─────────┘  └────2────┘  └─────────────3──────────────┘  └─────4─────┘ └5┘
        when             who                what they asked for      where it went
```

If nobody answered, there is a `-` in the end. Several people have done the same as Omar, and it is only a mistake. Another one was not looking for photos.

[[visitor]]

[[door]]

[[alarm]]

## The other side

In the **Web Security Academy**, these two are the drawing of this room:

1. [Basic SSRF against the local server](https://portswigger.net/web-security/ssrf/lab-basic-ssrf-against-localhost)
2. [Basic SSRF against another back-end system](https://portswigger.net/web-security/ssrf/lab-basic-ssrf-against-backend-system)

You need Burp for the two: the address travels hidden in a form. In the second one there is something to try many times. Burp has a tool for that, the *Intruder*, or you can do it with Python.

[[outside]]

## What you can do now

When you see a program that goes to look for something, you know the first question: **who decides where it goes?** You will find it in the previews of links, in the imports from an address, in the documents that are converted to PDF.

And answer Omar: *it was not yours, it was ours, and thank you. For your photo, you can upload the file.*

Write your five lines in the notebook. The next room is **Dangerous Documents**: this time, the one who asks the server to go somewhere is a file.
