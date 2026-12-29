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

## Before the first key

An email arrives: *"I am Jonas, the new designer. I need my account today."* Before you make it, somebody checks that Jonas is Jonas. That is **identity proofing**: the staff department (*HR*) looks at his document and his contract, in person or in a video call. It comes **before** the account. The password comes after, and only proves that he is still the same person.

The same check is needed when "Jonas" telephones because he has lost his second step. Today a computer can copy a voice.

Making the account with its permissions is **provisioning**. Taking them away is **de-provisioning**. So that nobody forgets, a script compares the list of HR with the accounts, every night:

```
cut -d, -f1 hr.csv | while read p; do
  grep -q "^$p," accounts.csv || echo "CREATE $p"
done
cut -d, -f1 accounts.csv | while read p; do
  grep -q "^$p," hr.csv || echo "CLOSE $p"
done
```

It only prints. Read it with these two lists, which are not on your machine:

| `hr.csv` | `accounts.csv` |
|---|---|
| `nina,sales` | `nina,yes` |
| `tom,warehouse` | `tom,yes` |
| `jonas,design` | `ruben,yes` |
| `ines,accounts` | `ines,yes` |
| | `copies-robot,yes` |

[[provision]]

Three words go together, **AAA**, and each one answers a question. **Authentication**: are you who you say? **Authorisation**: may you do this? **Accounting**: what did you do, and when? The third one is only a record with names. That is why a shared account breaks it: the record says `admin`, and `admin` is six people.

## Who decides who may?

There are several ways of deciding, and each one has a name:

| | Who decides | Where you have seen it |
|---|---|---|
| **DAC** (*discretionary*) | the owner of each thing | `chmod` on your own files |
| **MAC** (*mandatory*) | the system, with labels that nobody can change | the army: *secret*, *top secret* |
| **RBAC** (*role based*) | your work | the groups of the directory |
| **ABAC** (*attribute based*) | several facts at the same time | *from accounts, from a computer of ours, in working hours* |
| **rule-based** | the same rule for everybody, whoever they are | a firewall: *nobody comes in from outside to port 22* |
| **time-of-day** | only the clock | *the account of the cleaners works from 6:00 to 8:00* |

RBAC and rule-based look alike in a list, and they are not. **Role**: *who are you here?* **Rule**: nobody asks who you are. And an hour together with other facts is ABAC.

The rules for who may come in also live in two places, and you need both:

- The **administrative** policy (or *business* policy) is a paper: *only accounts sees the salaries, and Hugo says yes to each new person*. It decides, and stops nobody.
- The **logical** policy (or *technical* policy) is the same sentence inside a system: the folder opens only for the group `accounts`. It stops people, and does not know why.

When they say different things, the system wins that day, and the auditor finds it later.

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
| a code by **SMS** | somebody convinces the telephone company to give them your number |
| a **soft token**: a program in the phone that makes the codes | you type the code in a false page, and it uses it at once |
| a message: *is it you?* | they ask you at three in the morning until you say yes |
| a **hard token** (or *hardware token*): an object that does only this | it can be lost. If it shows a code, the false page is still a problem |
| **a hard token that is a security key, or a *passkey*** | almost nothing: the key only answers to the real page |

The last one is called **phishing resistant**. For whoever has the big keys, it should be compulsory.

And if the phone falls in the sea? On the first day, the website gives you some **backup codes**: ten codes on paper, and each one works **once**. Keep them away from the phone and from the password. A photo of them in your email is a present for a thief. If you lose the paper, ask for new ones, and the old ones die.

## No password at all

A **passkey** is a pair of keys, like the ones of **Hashes, Keys and Certificates**. Your device makes a new pair for each website:

```
 the website keeps the PUBLIC key              your device keeps the PRIVATE key
 "sign this number"  ───────────────────────►  finger or PIN, and it signs
                     ◄───────────────────────  the signature, only for the address
                                               where the pair was born
```

A false page has another address, so there is nothing to give. And a thief who robs the website gets only public keys.

So you can come in without any password: **passwordless**. It is not the same as **MFA** (*multifactor*), which counts how many **kinds** you show:

| | Passwordless | MFA |
|---|---|---|
| a password and a code | no | yes |
| a link in an email | yes | no |
| a passkey, opened with a finger | yes | yes: you have it, and you are you |

[[factor]]

## How sure is a finger?

A password is right or wrong. A **biometric** reader only says *it looks like her, 93 %*, and somebody decides how much is enough:

| Mistake | Its name | Who suffers |
|---|---|---|
| a stranger comes in | **FAR**, *false acceptance rate* | the company |
| Nina stays outside | **FRR**, *false rejection rate* | Nina |

If you make the reader stricter, the first goes down and the second goes up. The point where they are equal is the **CER** (*crossover error rate*). The lower it is, the better the reader. But it is **not** always the setting that you want.

A reader can also be shown a photo, a false finger or a recorded voice. A good one has **liveness detection**: it looks for signs of life. And nobody can change a stolen finger. So for a serious door, it goes together with a card or a PIN.

This is the new reader of Lantern:

| Setting | FAR | FRR |
|---|---|---|
| 1 | 8 % | 0.5 % |
| 2 | 2 % | 2 % |
| 3 | 0.1 % | 5 % |
| 4 | 0.01 % | 20 % |

[[reader]]

## One login for everything

Two words travel together here, and they are not the same:

| | What it gives you | At Lantern |
|---|---|---|
| **SSO** (*single sign-on*) | you log in **once**, and all your programs open | Nina logs in at nine. The mail, the files and the tickets do not ask again |
| **Federation** | a program of **another company** believes the login of yours | the program for the holidays belongs to somebody else, and asks Lantern who Nina is |

SSO is about how many times you type. Federation is about **trust between two companies**. You can have SSO with nobody from outside: the mail and the files of one office. And when the federation works, the program of the other company is one more door that opens with your single login.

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

**If the identity provider falls, nobody works. If somebody steals it, they are everybody, in every program.** So its administrators use a security key, its signing key lives where nobody can copy it, a new administrator or a new trusted company rings an alarm, and there is one account that does not depend on it.

## The big keys

The accounts that can do everything need three habits more:

- **Apart.** Ada reads her mail with `ada`, and looks after the servers with `ada-admin`, and does nothing else with it. If she opens a bad email, it falls on the small one. It is *least privilege*, inside one person.
- **For a while.** The permission is asked for, somebody else says yes, and it goes away by itself in two hours. It is called **just in time** (JIT), and the program that does it, **PAM** (*Privileged Access Management*, and not the PAM of Linux).
- **In an envelope.** What if the second step stops working for everybody? There is an account for emergencies, **break glass**: it does not depend on anything, its password is in a safe, and **every use rings an alarm**.

The use of the envelope is written in a book. The computer also writes it down:

```run
cat emergency.log
cat book.txt
```

[[glass]]

## Where does an account live?

An account is not only *big* or *small*. Ask also **where it works**, and **who uses it**:

| Account | Where it works | How it is looked after |
|---|---|---|
| **Global administrator** | everywhere: the whole directory or the whole cloud | two or three people, a security key, just in time |
| **Local administrator** | on **one** machine, and it is kept in that machine | a different password on each one. If they are all the same, one stolen laptop opens the others |
| **Service account** | where its program runs. **No person** uses it | nobody can log in with it at a keyboard, it may do only what its program needs, and it has an owner |

The local one stays outside the directory. So when you close the account of Tom in the directory, a local account of his still opens that laptop.

And the third one is the favourite of a thief: it is always awake, and nobody notices that it works at night. If `copies-robot` logs in to a laptop with a keyboard, it is not the robot.

## The key of the visitor

Rollo, the company that repairs the label printers, needs to come in. A **third party** gets less than your own people, and never a loose key. Its account has:

- **an owner at Lantern**, who answers for it, and **a last day**, the one of the contract;
- **one name for each technician**, so that the record says who it was;
- **a second step**, as everybody;
- **only its machine**, `labels-1`, and only while there is work: just in time.

This is the record of one Thursday. Everything here worked, and nobody received an error:

```
A  09:05  ada         reads her mail
B  09:20  ada-admin   looks for a printer driver on the web, and opens three pages
C  09:50  rollo-luis  asks for labels-1, from 10:00 to 12:00. Reason: paper jam
D  09:55  ada         says yes to rollo-luis, until 12:00
E  10:02  rollo-luis  comes in to labels-1, with his hard token
F  10:40  rollo-luis  comes in to labels-1 from the phone of his colleague Eva: "he lent me his codes"
G  11:10  rollo-luis  comes in to files-1
H  12:00  (system)    takes labels-1 away from rollo-luis
I  15:00  tom-admin   uses the permission on the servers that he was given "for two hours", in March
```

[[lend]]

## The review

Twice a year, somebody sits down with the list and asks for each line: *do you still need it?* It is called an **access review**, and an auditor will ask you for it. It goes wrong when a boss receives four hundred lines and presses *yes to everything*. So give each one only theirs, begin with what is strange, and what nobody answers is taken away.

With twenty people, a sheet is enough. With a thousand, there is a program for each part:

| Name | What it does |
|---|---|
| **directory** | keeps the list of accounts. The language for asking it is **LDAP** |
| **IdP** | checks who you are, and tells the other programs |
| **SCIM** | takes each new or closed account from the IdP to the other programs. It is our script, as a standard |
| **IGA** (*identity governance and administration*) | who **should** have what: requests, roles and this review |
| **PAM** | lends the big keys, and records their use |
| **RADIUS** | the Wi-Fi and the VPN ask with it: *does this person come in?* |
| **NIST SP 800-63** | not a program: the guide that says how sure the proofing, the login and the federation have to be |

Now you do it. You have found what is wrong: put the list right. `nano` opens each file, and Control+K deletes a line.

[[review]]

And not all the accounts are of people. A program that makes the copies, a robot that publishes the website and a camera also have one, and nobody ever goes on holiday from them: they have no second step, nobody changes their password, and no list of leavers mentions them. Each one needs an **owner**, a person with a name, and its own line in this review.

[[last]]

## What you can do now

You can check who somebody is before the first key, and follow the account to the last day. You can name how it is decided who may do what, and find the keys that pile up. You can choose a second step, set a reader of fingers, read a SAML card, and lend a key to a visitor for two hours.

Write your five lines in the notebook. And tonight, for yourself: put a passkey on your email. Whoever has your email has all the others, because of *I have forgotten my password*. Next, the place where most of these accounts live today: **The Office in the Cloud**. If you still have pending the map of the company through which all these cards travel, it is **The Map of a Company**.
