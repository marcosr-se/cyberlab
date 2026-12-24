## The easiest door is a person

Why spend a week looking for a flaw, if somebody will give you the password when you ask nicely? A false message that tries to make you do something is called **phishing**, and it is one of the most common ways into a company.

Almost all of them use one of these three feelings: **hurry** (*before 18:00*), **fear** (*your messages will be deleted*) or **authority** (*I am the director*).

This room has six emails that your colleagues at Lantern have reported. Your company's domain is `lantern.example`. All the emails are invented, and so is the *malware*, which is only a text file.

Press **Start machine**.

```
cd ~/inbox
ls
less mail-1.eml
```

> **You are reading them as text.** That is the safe way: no images are loaded, no link can be pressed, and nothing runs. Never investigate an email by opening it in your normal mail program.

## What is inside an email

```
Received: from mail.shop.example ([203.0.113.9]) by mx.lantern.example; …   ◄─ written by YOUR server
Authentication-Results: mx.lantern.example; spf=pass …                      ◄─ written by YOUR server
From: Shop <hello@shop.example>                                             ◄─ written by the sender
Reply-To: other@place.example                                               ◄─ written by the sender
Subject: Hello                                                              ◄─ written by the sender

The text starts after the first empty line.                                 ◄─ written by the sender
```

It is like a letter. Anybody can write any name on the back of the envelope. The postmark is what the post office adds.

So the question is always the same: **who wrote this line?**

[[reply]]

[[lookalike]]

## How to read an address

Domains are read **from right to left**:

```
http://portal.lantern.example.quickdesk7.example/holidays
       └────────┬───────────┘ └───────┬────────┘
     anything the owner wants      the owner
```

You need the last two pieces before the first single `/`. (Some countries use three, such as `.co.uk`.)

And in a web page or an email, what you see and where it goes are two different things:

```html
<a href="where it REALLY goes">what you SEE</a>
```

[[link]]

## Three checks that the servers do

| Check | The question it answers |
|---|---|
| **SPF** | Is this machine allowed to send emails for that domain? |
| **DKIM** | Does it have the signature of that domain, and is the message unchanged? |
| **DMARC** | Do those two agree with the `From` that the person sees? And if not, what should we do? |

DKIM is the signature that you studied in **Hashes, Keys and Certificates**: a private key signs, and the public one is in the DNS of the domain.

[[failed]]

Be careful with the opposite mistake: `pass` does **not** mean that the email is good. It means that it really comes from that domain. If the domain belongs to the attacker, everything passes.

## Attachments: look without touching

An email is only text, so files travel in Base64. `munpack` takes them out and saves them. It does not open them:

```
munpack mail-1.eml
```

Then you calculate the **hash**. If somebody has already studied that same file, its hash will be on a list. In real life there are public sites for this. Look for the hash there, and do not upload the file: it could have data from your company, and the attacker could notice.

[[malware]]

## Not everything is an attack

If you mark everything as dangerous, your colleagues will stop asking you. Being able to say *this one is fine* is as useful as finding the others.

[[genuine]]

## Who believed it?

Many companies send all the web traffic through a **proxy**, which writes down who visits what:

```
2026-12-23T12:10:07Z  mia  GET  https://news.example/today  200
```

[[victim]]

[[message]]

## What you can do now

You can take a suspicious email apart without risk, say why it is false with proof, find out who has been affected and tell people about it.

Try it today with a real one from your spam folder: use *Show original* in your mail program, read the headers, and press nothing. Write your five lines in the notebook.
