## Sunday, 07:12

The panel of Lantern stopped at 07:12. Nobody attacked it, nothing burned, and nobody changed a line. At that minute its certificate turned ninety days old, and it died. Every browser put up a red page, and the warehouse could not print a single label until Monday.

It has happened to telephone companies, to banks and to the makers of browsers. It is always the same story: **a key was born, and nobody wrote down its birthday**.

In **Hashes, Keys and Certificates** you learned what these things are. Here you look after them. A key has a life:

```
 it is born ──► somebody signs for it ──► it works ──► it is changed, in time
    │                (certificate)            │
 it stays in                                  └──► or it is lost, and then you
 ONE place                                         have to say so to everybody: REVOKE
```

Press **Start machine**. The company, its certificates and its authority are invented. The commands are the real ones:

```run
cd ~/keys
ls * | less
```

(`q` closes it.) In `company` is the authority of the house: who signs. In `panel`, what the panel uses. In `found`, a file that worries Leo.

## Who dies next?

First, the photo of today. This is the one of the panel:

```run
openssl x509 -in panel/panel.crt -noout -subject -dates
panel-tls status
```

(The clock of this machine is the real one, so here it died a few hours ago.) The panel is on, and it does not know that it is dead. The visitor is the one who looks at the date.

The authority has signed twelve more, and they are in `company/issued`. With the loop of **Make the Shell Work for You** you can ask all of them the same thing. `-enddate` shows only the end:

```run
for f in company/issued/*.crt; do echo "$f $(openssl x509 -in $f -noout -enddate)"; done
```

There is also a question with yes or no: *will it be alive in 21 days?* It goes in seconds:

```run
openssl x509 -in company/middle.crt -noout -checkend 1814400
```

[[next]]

Ninety days sounds like very little. For the certificates of the internet, it will soon be a lot. The browsers and the authorities have agreed on the longest life that a new one may have:

| Since | At most |
|---|---|
| 15 March 2026 | 200 days |
| 15 March 2027 | 100 days |
| 15 March 2029 | **47 days** |

Why so short? Because a stolen key is worth something only while its certificate lives. And because with 47 days nobody can do it by hand. That is the intention: a program asks for the new one, puts it in its place and restarts the service. The language that these programs speak is called **ACME**, and *Let's Encrypt* made it famous.

## A new key

You are going to do by hand, once, what ACME does. There are three steps, and look at **who has what**:

```
      THE PANEL                                    THE AUTHORITY
 1. makes a private key
    (it never leaves here)
 2. writes a request, the CSR   ── new.csr ──►   3. looks at who asks,
    "this is my PUBLIC key,                          and signs
     these are my names"        ◄── new.crt ──
```

**CSR** means *certificate signing request*. The private key is not in it. If one day a company asks you for your private key to make you a certificate, choose another company.

The example is for another website, the one of the tea. One: the key.

```run
openssl genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -out ~/tea.key
```

`EC` means **elliptic curve**. It is a kind of key pair, like RSA, but much smaller: 256 bits here protect more or less as much as 3,072 bits of RSA. So almost everything new uses them. `P-256` is the name of the curve.

A **longer key** is more work for whoever attacks, and for you too: each page needs more time and more battery. So nobody takes the longest one. They take one that is enough for the years that the secret must last. And you only compare lengths **inside the same kind**:

| Kind | Enough today | Not any more |
|---|---|---|
| one key (AES, and before it DES) | 128 bits, or 256 for many years | 56 (the old DES) |
| RSA | 2,048 at least; 3,072 is better | 1,024 |
| elliptic curve | 256 | 160 |

Two: the request, with its names. In `subjectAltName` go **all** the names of the website. Browsers only look there, and not at the `CN`:

```run
openssl req -new -key ~/tea.key -subj "/CN=tea.lantern.example" -addext "subjectAltName=DNS:tea.lantern.example,DNS:kettle.lantern.example" -out ~/tea.csr
openssl req -in ~/tea.csr -noout -text | head -20
```

Three: now you are the authority. Before you sign, you should check that whoever asks is the owner of those names. That is the only thing that an authority does, and it is everything:

```run
openssl ca -config company/company.cnf -batch -notext -in ~/tea.csr -out ~/tea.crt
openssl x509 -in ~/tea.crt -noout -dates -ext subjectAltName
```

## The one in the middle

Who signs the ones of Lantern? Not the root:

```
  Lantern Root          its key is in a safe, switched off. It signs once every five years
      │ signs
  Lantern Websites      the middle one (intermediate). It works every day
      │ signs
  tea.lantern.example   ninety days
```

If somebody steals the key of the middle one, it is a terrible week: another one is made with the root. If they steal the one of the root, it is the end: you would have to go to each computer and take the old one out.

A visitor only knows the **root**. So the server has to send its own certificate **and the one in the middle**, in that order, in the same file. Look at the difference:

```run
openssl verify -CAfile company/root.crt ~/tea.crt
openssl verify -CAfile company/root.crt -untrusted company/middle.crt ~/tea.crt
```

`-untrusted` does not mean that it is bad. It means: *use it to follow the signatures, but do not believe it by itself*.

[[phone]]

## Which certificate do we need?

Your computer trusts your root because Ada put it there. Mia's telephone has never heard of it. So the first question is **who has to believe it**:

| Who signs | Who believes it | For |
|---|---|---|
| a **third-party** authority, such as *Let's Encrypt*. (Third: it is not you, and it is not the visitor) | every browser of the world | what the street visits |
| your **own** authority, like the one of this room | only the computers where you put its root | inside the house. It is free and fast, but you have to look after it |
| nobody: the certificate signs itself (**self-signed**) | nobody, unless each one accepts it by hand | a test, on your own computer |

The second question is **which names**. You can write each one, as you did with the tea. Or you can ask for a **wildcard**, with a `*`:

| `*.lantern.example` | |
|---|---|
| it covers | `www.lantern.example`, `tea.lantern.example`, and the one that you invent tomorrow |
| it does not cover | `lantern.example`, which has nothing in the place of the `*` |
| nor this | `old.tea.lantern.example`: the `*` is **one level** only |

It is comfortable, and it has a price. If nine servers use it, the same private key is in nine servers. A thief needs only the worst one to pretend to be **any** of your websites. And the day when you revoke it, the nine stop together.

[[which]]

## Bring the panel back

Now, the one of the panel. It has **two** names, because the screens of the warehouse use the second one: `panel.lantern.example` and `status.lantern.example`.

Make a **new** key. Reusing the old one is comfortable, and it is how a key becomes fifteen years old. When you have the certificate, the panel needs two files in its folder:

| File | What is inside |
|---|---|
| `panel/panel.key` | the private key. Only its owner may read it: `600` |
| `panel/panel.crt` | its certificate and, below it, `company/middle.crt`. (Two files in one: `cat ONE TWO > THREE`) |

After that, `panel-tls restart`. And look at it as a visitor would, one who only knows the root:

```run
openssl s_client -connect localhost:8443 -verify_hostname panel.lantern.example -CAfile company/root.crt < /dev/null 2>/dev/null | grep 'return code'
```

`s_client` opens a conversation with TLS and tells you everything. Today it says `certificate has expired`. You want to read `0 (ok)`.

[[panel]]

## A key in a drawer

Leo has found an old laptop. In it there was a file of settings. Look at it, and with a *that is not possible* face:

```run
cat found/old-settings.txt
```

It is a private key. Whose? The file does not say. But each private key has only one public key, and the public one is in the certificate. So you can take it out of both sides and compare.

`openssl pkey` reads a private key, and it does not mind the lines above it. With `-pubout` it shows only the public half:

```run
openssl pkey -in found/old-settings.txt -pubout | tee ~/lost.pub
openssl x509 -in company/issued/mail.crt -noout -pubkey
```

(`tee` writes in a file what it shows on the screen.) To compare one with twelve, put it in a loop: `cmp -s ONE TWO` says nothing, and ends well only if the two are the same. The `-` is *what comes through the pipe*:

```
openssl x509 -in FILE -noout -pubkey | cmp -s - ~/lost.pub && echo FILE
```

[[lost]]

## Tell everybody

Whoever has that file can pretend to be that website. Deleting it changes nothing: you do not know who copied it. The certificate has to stop being valid **before** its date. That is to **revoke** it.

The authority writes it in its book, `index.txt`. In the first column, `V` is valid and `R` is revoked:

```run
cat company/index.txt
```

The one of the tea was only an example, so let us bury it. You give the reason too. `superseded` means *there is a newer one*:

```run
openssl ca -config company/company.cnf -revoke ~/tea.crt -crl_reason superseded
```

But nobody reads the book of the authority. It has to publish a list, signed: the **CRL**, *certificate revocation list*:

```run
openssl ca -config company/company.cnf -gencrl -out company/company.crl
openssl crl -in company/company.crl -noout -text | less
```

Now the one that matters. The reason has a name of its own, and it is written like this: `keyCompromise`. (*Compromised*, for a key, means that somebody else may have it.)

[[revoke]]

How does a visitor find out? There are three ways, and none of them is perfect:

| Way | How | The bad side |
|---|---|---|
| **CRL** | the browser downloads the list | it is long, and it is from yesterday |
| **OCSP** | it asks the authority: *and this one, today?* | the authority learns which websites you visit. And if it does not answer, most browsers let you in |
| **A short life** | nobody asks anything: in a few days it will be dead | those few days |

So the world is going towards the third one. *Let's Encrypt* switched its OCSP off in August 2025.

[[ways]]

## Where does a key live?

You have seen a private key in a file, and that is the most common thing. There are better houses:

| House | What it is | What it is for |
|---|---|---|
| **TPM** | a small chip inside your computer | the disk only opens in this computer |
| **HSM** | a box, or a card, that signs without ever letting the key out | an authority, a bank |
| **KMS** | an HSM of the cloud, that you rent and call | the keys of your programs. And each use is written down |
| **Escrow** | a copy of a key, kept by somebody that you trust | the person with the key leaves, or dies, and the files are needed |

The first three have the same idea: **you ask for a signature, and not for the key**. What cannot be read cannot be left in an old laptop.

[[houses]]

## How big is the box?

*Encrypt the data.* Yes, but at which **level**? A big box is easy, and it opens all at once. A small one is more work, and it stays closed for longer:

| Level | What is closed | What it does not stop |
|---|---|---|
| **full disk** | everything in the computer | once it is on and open, it is open for everybody inside |
| **partition** | one of the pieces into which a disk is divided. The small one that starts the computer usually stays open | the other pieces |
| **volume** | what you see as one drive: `C:` or `D:`. It can be one partition, or several disks together. BitLocker works at this level: it can close `D:` and not `C:` | the same as the disk, when it is open |
| **file** | one document, wherever it travels | you have to remember to do it, each time |
| **database** | its files and its copies, without changing the program. Its name is often **TDE**, *transparent data encryption* | whoever asks **through** the database: it opens the data for each question, also for the one of an attacker who got in by the website |
| **record** | only one row, or one of its cells. The program closes it before it sends it to the database | little. But you cannot search inside, or put it in order, and the program has to look after the key |

The rule is one: **a box protects from whoever is outside it**. So first say who you are afraid of, and then choose the size. You can also use two: the disk for the taxi, and the record for the curious.

[[level]]

## The computer that does not exist yet

One day there may be a big enough **quantum computer**. Nobody knows when. For it, RSA and elliptic curves are easy: from the public key it would get the private one. Hashes and encryption with one key, such as AES-256, stay strong.

Then why hurry? Because of this:

```
 today      somebody records your encrypted conversation. They cannot read it. They keep it
 in 20..    they get the machine, and open it

 so the question is:   for how many years must THIS stay secret?
```

It is called *harvest now, decrypt later*. A signature does not have that problem: nobody can go back to last Tuesday and sign.

The new pieces exist already. NIST published the first three in August 2024: **ML-KEM**, to agree on a key, and **ML-DSA** and **SLH-DSA**, to sign. Its plan, closed in October 2026, does not recommend RSA and curves after 2030, and does not allow them after 2035. Your browser is probably already using one: `X25519MLKEM768` is a curve and ML-KEM **together**, in case one of the two fails.

What does a normal company do? The boring thing, and first of all a list: which keys do we have, where, with which algorithm, and what do they protect? You cannot change what you do not know that you have.

[[quantum]]

## It must not happen again

The panel works. Ada wants to know why it died on a Sunday, and what will stop the next one: it has a name, and you know its date.

[[sunday]]

## What you can do now

You can make a key, ask for a certificate with all its names, sign it, send the whole chain, find the owner of a lost key, and revoke it so that others know. And when somebody says *quantum* in a meeting, you know which question to ask.

Two names more, for the exams (the rest are in **The Words of the Exam**). **GPG** is this same idea for emails and files between people, without any authority: each one decides whose key to believe. And **steganography** is not encryption: it is hiding a message inside a photo, so that nobody knows that there is one.

Write your five lines in the notebook. Whoever has a key today, and should not have it any more, is the subject of **Who Still Has a Key?**
