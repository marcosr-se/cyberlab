## The easiest door is a person

Why spend a week looking for a flaw, if somebody will give you the password when you ask nicely? A false message that tries to make you do something is called **phishing**, and it is one of the most common ways into a company.

Almost all of them use one of these three feelings: **hurry** (*before 18:00*), **fear** (*your messages will be deleted*) or **authority** (*I am the director*).

This room has six emails that your colleagues at Lantern have reported. Your company's domain is `lantern.example`. All the emails are invented, and so is the *malware* (a program made to do harm), which is only a text file.

Press **Start machine**, and read the first email (`q` to leave):

```run
cd ~/inbox
ls
less mail-1.eml
```

> **You are reading them as text.** That is the safe way: no images are loaded, no link can be pressed, and nothing runs. Never investigate an email by opening it in your normal mail program.

## What is inside an email

The lines before the first empty line are the **headers**, as in **How the Web Talks**:

```
Received: from mail.shop.example ([203.0.113.9]) by mx.lantern.example; …   ◄─ written by YOUR server
Authentication-Results: mx.lantern.example; spf=pass …                      ◄─ written by YOUR server
From: Shop <hello@shop.example>                                             ◄─ written by the sender
Reply-To: other@place.example                                               ◄─ written by the sender
Subject: Hello                                                              ◄─ written by the sender

The text starts after the first empty line.                                 ◄─ written by the sender
```

It is like a letter. Anybody can write any name on the back of the envelope. The postmark is what the post office adds. So the question is always the same: **who wrote this line?**

- `Reply-To` says where the answer goes when you press *Reply*. If it is not there, the answer goes to the `From`.
- The **domain** of an address is what comes after the `@`.

To see one header of all the emails at once, use `grep` with `*`. It writes the name of the file before each line:

```run
grep '^Subject' *.eml
```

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
| **DMARC** | Does one of those two pass, for the same domain that the person sees in the `From`? If not, what should we do? |

DKIM is the signature that you studied in **Hashes, Keys and Certificates**: a private key signs, and the public one is in the DNS of the domain.

Your server writes the three results in `Authentication-Results`: `pass`, `fail`, or `none` if there was nothing to check.

[[failed]]

Be careful with the opposite mistake: `pass` does **not** mean that the email is good. It means that it really comes from that domain. If the domain belongs to the attacker, everything passes.

## Attachments: look without touching

An email is only text, so an attached file travels in Base64, after a line with `filename=`. `munpack` takes it out and saves it in your folder. It does not open it:

```
munpack NAME.eml
```

Then you calculate the **hash**, with `sha256sum`. If somebody has already studied that same file, its hash will be on a list. Yours is `known-bad.txt`: each line has a hash, and the name of the malware.

In real life there are public sites for this. Look for the hash there, and do not upload the file: it could have data from your company, and the attacker could notice.

[[malware]]

## Not everything is an attack

If you mark everything as dangerous, your colleagues will stop asking you. Being able to say *this one is fine* is as useful as finding the others.

[[genuine]]

## Who believed it?

Many companies send all the web traffic through a **proxy**, which writes down who visits what. The file is `proxy.log`:

```
2026-12-23T12:10:07Z  mia  GET     https://news.example/today  200
└────── when ──────┘  who  method            page             status code
```

Remember the two methods of **How the Web Talks**: `GET` asks for a page, and `POST` sends something, such as a form.

[[victim]]

[[message]]

## What you can do now

You can take a suspicious email apart without risk, say why it is false with proof, find out who has been affected and tell people about it.

Try it with the next strange email that you receive: most mail programs have *Show original* or *View source*. Read the headers, and press nothing.

Write your five lines in the notebook. Next comes **Windows Remembers**: what a Windows computer writes down when somebody gets in.
