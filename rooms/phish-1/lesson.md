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

## Who is the hook for?

The more they know about you, the more work it cost them, and the more they want something of **yours**:

| Name | Who receives it | How you recognise it |
|---|---|---|
| **phishing** | thousands of people, the same text | *Dear customer*. It would be good for anybody |
| **spear phishing** | one person, or one team | your name, your project, the fair of last week |
| **whaling** | a spear phishing for a big fish: the director | courts, contracts, something *confidential* |
| **business email compromise** (BEC) | whoever can pay, or send data | it speaks **as** the boss or a supplier, often from their real mailbox. Usually no link and no file: only a request |

An email *to* the director is whaling. An email *from* the "director" to the person who pays is BEC.

These five arrived in other shops of the street:

1. To the person who pays, from the real mailbox of a supplier: *from today, please use our new account.*
2. To four thousand addresses: *your parcel is waiting, pay 1.99 euros.*
3. To the director of a shop, with her full name and the number of her company: *a court calls you, open the document.*
4. To one seller: *I liked your talk about shelves on Thursday. Here are my photos of it.* And a link.
5. To the same director, and to the whole street: *you have won a telephone!*

[[aim]]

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

And sometimes you cannot read where it goes, because the address is a **shortened** one, such as `https://sho.rt/x7Qp`. It only says *ask me, and I will send you to another place*. That is useful on a poster, and very useful for a thief. Do not open it to find out. Many of these services show the destination if you add a sign at the end, such as `+`. If not, somebody opens it in a virtual machine that is only for that, and that is deleted afterwards.

## Three checks that the servers do

| Check | The question it answers |
|---|---|
| **SPF** | Is this machine allowed to send emails for that domain? |
| **DKIM** | Does it have the signature of that domain, and is the message unchanged? |
| **DMARC** | Does one of those two pass, for the same domain that the person sees in the `From`? If not, what should we do? |

DKIM is the signature that you studied in **Hashes, Keys and Certificates**: a private key signs, and the public one is in the DNS of the domain.

Your server writes the three results in `Authentication-Results`: `pass`, `fail`, or `none` if there was nothing to check.

[[failed]]

SPF looks at the **machine**: an honest email that somebody forwards can fail it, because now it comes from another machine. DKIM looks at the **seal**: it breaks if the text changes on the way. This one came from the supplier of glass (*body hash* is the fingerprint of the text):

```
Authentication-Results: mx.lantern.example;
   spf=pass smtp.mailfrom=glass.example;
   dkim=fail (body hash did not verify) header.d=glass.example;
   dmarc=pass header.from=glass.example
```

[[seal]]

Be careful with the opposite mistake: `pass` does **not** mean that the email is good. It means that it really comes from that domain. If the domain belongs to the attacker, everything passes.

You do not have to read these records one by one. **MXToolbox** is a website that asks the DNS for you: which servers receive the mail of a domain (its `MX`), what its SPF and its DMARC say, and if its address is on a black list. It can also put the headers of an email in order, with how long each step took. What you paste there leaves your company, so take the names out first.

## Now protect your own name

Somebody can also write to a customer in the name of Lantern. So the owner of a domain publishes in the DNS what the others should do with an email that fails DMARC:

| The policy | What the other servers are asked to do |
|---|---|
| `p=none` | nothing, only send me reports: who writes in my name? |
| `p=quarantine` | put it in the spam folder |
| `p=reject` | do not let it in |

Nobody begins with `reject`. In the reports there is always an honest machine that everybody had forgotten, such as the one of the newsletter.

At the end there is a prize. **BIMI** (*Brand Indicators for Message Identification*) shows the **logo** of the company next to its emails. It is not a fourth check: it needs the others, with DMARC in `quarantine` or `reject`.

Many mailboxes also ask for a certificate that says that the logo is yours, and each one decides if it shows it. So *no logo* does not mean *false*.

[[logo]]

## Attachments: look without touching

An email is only text, so an attached file travels in Base64, after a line with `filename=`. `munpack` takes it out and saves it in your folder. It does not open it:

```
munpack NAME.eml
```

Then you calculate the **hash**, with `sha256sum`. If somebody has already studied that same file, its hash will be on a list. Yours is `known-bad.txt`: each line has a hash, and the name of the malware.

In real life there are public sites for this. Look for the hash there, and do not upload the file: it could have data from your company, and the attacker could notice.

[[malware]]

## More than words

Links, pictures, a document inside: all that a message carries is **embedded content**, and each thing is a door:

| What it carries | What can go wrong | What helps |
|---|---|---|
| **a remote image**, sometimes of one *pixel* that you cannot see | it is on the server of the sender. When it loads, they know that you exist, and when you read it | the mail program does not load images until you say yes |
| **text inside a picture**, or a square for the phone (a *QR code*) | the filter reads words, and here there are none | an email that is **only** a picture is strange |
| **a document inside another one** | the first one looks clean, and asks you to open the second | do not open it. Look at its hash |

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
