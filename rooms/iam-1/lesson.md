## The most boring door

Behind the big break-ins of the last years there is almost never a brilliant flaw. There is an account. Somebody who left, a password without a second step, a supplier with too many permissions. To come in with a key makes no noise.

To look after the accounts is called **IAM** (*Identity and Access Management*), and it is easy to say: **the right person has what they need, while they need it**. An account has a life with three moments:

```
   comes in  ───────►  changes work  ───────►  leaves
   (joiner)            (mover)                 (leaver)
   gets what the       gets the new things,    loses everything,
   role says           and LOSES the old ones  the same day
```

The first one always works, because without an account the person cannot work, and they ask for it. For the other two nobody asks.

Press **Start machine**. You have what the people of the staff say, and what the computers say:

```run
cd ~/access
head -4 staff.csv accounts.csv grants.csv
cat left.csv
```

The people in `left.csv` do not work here any more. Look for their accounts. With `grep -E` you can ask for several words at the same time, with a `|` between them, which here means *or*:

```run
grep -E "clara|diego|elsa|fran|gala|ivan" accounts.csv
```

An open account of somebody who left is a mistake. But one of them is something worse.

[[back]]

## Who decides who may?

There are several ways of deciding, and they have names that come up in every exam:

| | Who decides | Where you have seen it |
|---|---|---|
| **DAC** (*discretionary*) | the owner of each thing | `chmod` on your own files |
| **MAC** (*mandatory*) | the system, with labels that nobody can change | the army: *secret*, *top secret* |
| **RBAC** (*role based*) | your work | the groups of the directory |
| **ABAC** (*attribute based*) | several facts at the same time | *from accounts, from a computer of ours, in working hours* |
| **rule based** | the same rule for everybody | a firewall |

Most companies live with roles, and add some facts for what is important. The role is a list that somebody has thought about once, and not a favour for each person:

```run
column -s, -t roles.csv
```

[[models]]

## Keys that pile up

Somebody works five years in a company. They change department three times, and each time they get the keys of the new one. Nobody takes away the old ones. In the end, the person with the most power in the company is not the director. It is the one who has been there the longest.

It is called **privilege creep**. To see it, compare what a person has with what their role says. `servers-admin` belongs only to the role `computers`:

```run
grep servers-admin grants.csv
grep computers staff.csv
```

[[creep]]

There is a second kind of mistake, and it does not depend on one permission, but on **two together**. Whoever can create a supplier and approve a payment can pay themselves. So these two are never given to the same person. It is the **separation of duties**, and it protects the honest one too: nobody will ever be able to accuse them.

`uniq -d` shows only the lines that are repeated:

```run
grep -E 'orders-read|customers-read' grants.csv | cut -d, -f1 | sort | uniq -d
```

These are the people with both permissions of sales, and that is all right.

[[both]]

## Two things of a different kind

To come in you show something. There are three big kinds: something that you **know** (a password, a PIN), something that you **have** (a phone, a key) and something that you **are** (a fingerprint). A second factor is only one if it is of **another kind**. A password and the name of your first dog are the same factor twice.

And not all the second ones are worth the same:

| Second step | What can go wrong |
|---|---|
| a code by SMS | somebody convinces the telephone company to give them your number |
| a code in an application | you type it in a false page, and it uses it at once |
| a message: *is it you?* | they ask you at three in the morning until you say yes |
| **a security key, or a *passkey*** | almost nothing: the key only answers to the real page |

The last one is called **phishing resistant**, and it is the only one of the four that does not depend on your looking at the address. For whoever has the big keys of the company, it should be compulsory.

A passkey can also be **the only step**: there is no password at all. It is still two factors, because you have the device and you open it with your finger or a PIN. That is called **passwordless**.

[[factor]]

## One login for everything

Lantern uses the program of another company for the holidays. Does everybody have one more password? No: the program asks **your** company who you are. It is called **federation**, and the word that people use is **SSO** (*single sign-on*).

In **Tokens and Trust** you saw it with OpenID Connect. In big companies there is an older one, **SAML**, and it does the same with XML:

```
  1. you ──► the panel of the shop: "I want to come in"        (service provider, SP)
  2. the panel ──► you: "go and ask at the login of Lantern"
  3. you ──► the login of Lantern: password and second step    (identity provider, IdP)
  4. the login ──► you: a card, signed
  5. you ──► the panel: "here it is"
```

The card goes through **your** browser, so the panel has to look at it well. It asks it four things, the same ones as you asked the other card:

| Question | Where it is |
|---|---|
| is it signed, and by the one that I know? | `Signature`, `Issuer` |
| is it for me? | `Audience` |
| is it still good? | `NotOnOrAfter` |
| who is it? | `NameID` |

It travels in base64. You have four cards of the same person. You are the panel, `https://panel.lantern.example`, and it is the **20th of September 2027, 10:01** (UTC). To open one:

```run
base64 -d cards/A.txt
```

[[card]]

You will also hear these names: **LDAP** is the language for asking a directory, **Kerberos** is the one of the tickets inside the office, and **RADIUS** is the one that the Wi-Fi and the VPN use to ask *does this person come in?*

## The big keys

The accounts that can do everything need three habits more:

- **Apart.** Ada reads her mail with `ada`, and looks after the servers with another account. If she opens a bad email, it falls on the small one.
- **For a while.** The permission is asked for, somebody says yes, and it goes away by itself in two hours. It is called **just in time**, and the program that does it, **PAM** (*Privileged Access Management*).
- **In an envelope.** What if the second step stops working for everybody? There is an account for emergencies, **break glass**: it does not depend on anything, its password is in a safe, and **every use rings an alarm**.

The use of the envelope is written in a book. The computer also writes it down:

```run
cat emergency.log
cat book.txt
```

[[glass]]

## The review

Twice a year, somebody sits down with the list and asks for each line: *do you still need it?* It is called an **access review**, and an auditor will ask you for it. It goes wrong when a boss receives four hundred lines and presses *yes to everything*. So give each one only theirs, begin with what is strange, and what nobody answers is taken away.

Now you do it. You have found what is wrong: put the list right. `nano` opens each file, and Control+K deletes a line.

[[review]]

And not all the accounts are of people. A program that makes the copies, a robot that publishes the website and a camera also have one, and nobody ever goes on holiday from them: they have no second step, nobody changes their password, and no list of leavers mentions them. Each one needs an **owner**, a person with a name, and its own line in this review.

[[last]]

## What you can do now

You can follow an account from the first day to the last one, name how it is decided who may do what, find the keys that pile up and the two that must not be together, read a SAML card, and say which second step does not fall for a false page.

Write your five lines in the notebook. And tonight, for yourself: put a passkey on your email. Whoever has your email has all the others, because of *I have forgotten my password*. Next, the place where most of these accounts live today: **The Office in the Cloud**. If you still have pending the map of the company through which all these cards travel, it is **The Map of a Company**.
