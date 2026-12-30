## Four tools that people mix up

You do not need the mathematics to use cryptography well. You need to know **which tool does what**. Most mistakes are not broken locks. They are locks in the wrong place.

| Tool | Everyday thing | It answers |
|---|---|---|
| Hash | a fingerprint | *Is it the same?* |
| Encryption | a locked box | *Who can read it?* |
| Signature | a signature on paper | *Who wrote it? Has it changed?* |
| Certificate | an identity card | *Is this really your key?* |

Press **Start machine**.

## Hash: a fingerprint

A **hash** takes something of any size and returns a short text that always has the same length. The best-known way of doing it is called **SHA-256**:

```
"boat"          ──► SHA-256 ──►  c988ce…  (64 characters)
"goat"          ──► SHA-256 ──►  d4dc96…  (64 characters)
a whole film    ──► SHA-256 ──►  another 64 characters
```

1. The same content always gives the same hash.
2. If you change one single letter, the hash is completely different.
3. There is no way back: you cannot get the content from the hash.

`sha256sum FILE` calculates it. Try it with a file of your own:

```run
echo "boat" > boat.txt
sha256sum boat.txt
```

You get the same hash as in the drawing, and then the name of the file. For all the files of a folder at once, `sha256sum FOLDER/*`.

[[hash]]

## Has somebody changed it?

That is why authors publish the hashes of their programs: you download a program, calculate its hash yourself and compare.

When there are many files, the hashes come in a list. `sha256sum -c LIST` (*check*) compares them all for you:

```run
sha256sum boat.txt > list.txt
sha256sum -c list.txt
```

Next to each file you read `OK` or `FAILED`. The list only has the names of the files, so go into their folder first.

[[tampered]]

## Encoding is not encrypting

**Base64** writes any data with letters and numbers, so that it can travel in a text. There is no key and no secret. It is like writing a number in Roman numerals: it looks strange, and anybody can read it.

You will recognise it because it uses letters, numbers, `+` and `/`, and it often ends in `=`.

`base64` writes a text in that way, and `base64 -d` (*decode*) reads it:

```
student@target:~$ echo "Hello, night shift" | base64
SGVsbG8sIG5pZ2h0IHNoaWZ0Cg==
student@target:~$ echo "SGVsbG8sIG5pZ2h0IHNoaWZ0Cg==" | base64 -d
Hello, night shift
```

If the text is in a file, `base64 -d FILE`.

[[encoded]]

## Encryption with one key

In **symmetric** encryption, the same key closes and opens the box. It is fast, and it is what protects your disk. The best known is **AES**.

```
 text ──► [ AES + key ] ──► nonsense ──► [ AES + the same key ] ──► text
```

`openssl` is the tool for all of this. The first line closes your file, and the second one opens it. Invent a password. To close, you type it twice:

```run
openssl enc -aes-256-cbc -pbkdf2 -in boat.txt -out boat.enc
openssl enc -d -aes-256-cbc -pbkdf2 -in boat.enc
```

Nothing shows on the screen while you type the password. That is normal.

| Piece | What it says |
|---|---|
| `enc` | encrypt. With `-d`, decrypt |
| `-aes-256-cbc` | the exact kind of AES |
| `-pbkdf2` | makes every try slow for somebody who is guessing passwords |
| `-in`, `-out` | the file to read, and the file to write. Without `-out`, the result goes to the screen |

[[safe]]

## People find the key

The encryption of `safe.enc` was perfect, and it did not help at all: the password was next to it. It is almost always like that. **People do not break the lock. They find the key.**

```
 encrypted  +  the key   ──►  the text again
 hashed     +  nothing   ──►  no way back
```

[[differences]]

## Encryption with two keys

If two people have never met, how do they share a key? With **asymmetric** encryption, each person has two keys that belong together:

```
   PUBLIC key                           PRIVATE key
   you give it to everybody             you never give it to anybody
        │                                    │
        └── closes the box        opens the box ──┘
```

It is like a letter box: anybody can put a letter in, and only you have the key to take it out.

Keys are kept in files, often with the ending `.pem`. This opens what somebody has closed with your public key:

```
openssl  pkeyutl  -decrypt  -inkey PRIVATE_KEY  -in FILE
            │         │             │                └─ the closed box
            │         │             └─ your key
            │         └─ open it
            └─ "public key utility"
```

[[letter]]

## Signatures: the same keys, the other way round

If you use your **private** key on a text, you get a **signature**. Anybody with your public key can check that it was you and that nobody has changed the text. Only you could have made it.

To check one you need three files: the public key, the signature (often `.sig`) and the text.

```
openssl  dgst -sha256  -verify PUBLIC_KEY  -signature SIGNATURE  TEXT
```

If it is good, you read `Verified OK`.

[[genuine]]

Look at what a signature does **not** do: the text can be read by anybody. Signing and hiding are different things.

And it does something that a paper cannot always do. Only one person has that private key, so that person cannot say tomorrow *it was not me*. That is called **non-repudiation**. It is worth as much as the care that you take of the key: if three people share it, nobody signed.

## Certificates: whose key is this?

One problem is left. A website gives you its public key. How do you know that it is really the key of your bank, and not of somebody in the middle?

With a **certificate**: a file that says *this key belongs to `shop.lantern.example`*, signed by an authority that your browser already trusts. When you see the padlock (HTTPS), your browser has checked three things:

1. The name in the certificate is the name of the site that you asked for.
2. The date is right: it has not expired.
3. The signature belongs to an authority that it knows.

The padlock means that **nobody can listen to the conversation**. It does not mean that the shop is honest: a thief can get a certificate for the thief's own website.

| You type | It says |
|---|---|
| `openssl x509 -in FILE -noout -subject` | whose it is |
| `openssl x509 -in FILE -noout -dates` | from when (`notBefore`) and until when (`notAfter`) |

`x509` is the name of the format. These files often end in `.crt`.

[[year]]

## A key that nobody sends

Encryption with two keys is slow, and it only closes small things. AES is fast, but both sides need the same key. So a real conversation uses the two: the pair of keys only **starts** it. Then the two sides talk with AES and a new key, made for this conversation: the **session key**. The rules of this game are called **TLS**, and HTTPS is the web with TLS.

How do they agree on that key, if somebody is listening? With paint:

```
      LEO                     everybody sees                 THE SHOP
 secret: red                      yellow                  secret: blue
 red + yellow = orange  ──────── orange ────────►
                        ◄──────── green ─────────  blue + yellow = green
 green + red            =  the same dark brown  =         orange + blue
```

The brown never travelled. Whoever saw the yellow, the orange and the green cannot take the red out of the orange. With enormous numbers in the place of paint, this is **Diffie-Hellman**, and to agree on a key like this is a **key exchange**.

It has one hole: it does not say **who** is painting on the other side. For that there is the certificate, and the shop signs its part of the exchange with its private key.

| How somebody gets a session key | What stops it |
|---|---|
| copying it from the memory of one of the two computers | a clean computer. There is no trick with keys for this |
| in the old way, the key travelled, closed with the public key. Somebody records everything, steals the private key years later, and opens it all | a new exchange each time, whose secrets are thrown away: **perfect forward secrecy** |

Do not mix it up with the session number in the cookie of **How the Web Talks**. With the *key*, a thief reads one conversation. With the *cookie*, the thief enters the shop as you.

[[keys]]

## Who opens it on the way?

You write to a friend with an app. There is HTTPS, there is a padlock. But look at where it ends:

```
 only HTTPS     you ══════► [ server: opens it, reads it, closes it ] ══════► friend
 end to end     you ══════════════► server: only carries it ═══════════════► friend
```

In **end-to-end encryption** (**E2EE**), the keys are made in the telephones and never leave them. The company that carries the message cannot read it, and neither can a thief in its servers. Signal and WhatsApp work like this.

It does not hide everything. To carry a letter, the server has to know **who** writes to **whom**, **when**, and **how big** it is. And the two ends are open: a stolen telephone, a friend who takes a photo of the screen, or a copy in the cloud without its own encryption.

[[chat]]

## SSH: a terminal on another machine

You saw port 22 in **Talking to Machines**. **SSH** opens a terminal on another machine, and everything that travels is encrypted:

```
ssh   marta@server
 │      │     └─ the machine
 │      └─────── the user on that machine
 └────────────── the command
```

1. The first time, it shows the hash of the machine's public key and asks whether you trust it. Type `yes`.
2. It asks for the password of that user, and shows nothing while you type.
3. The prompt changes: you are inside. `exit` brings you back.

This room has only one machine, so you will go in through its own front door, as another person.

[[login]]

## Now, repair something

Somebody has "protected" a file with Base64, and you know what that is worth. Two more details of `openssl enc` will help you:

- `-pass file:NAME` takes the password from the file `NAME` and does not ask you. It works to close and to open.
- Without `-in`, it encrypts what arrives through a pipe.

And one good habit: check that you can open the new file **before** you delete the old one.

[[vault]]

You have only moved the problem: now the secret is the key. But it is a small secret, in one place, with its own permissions. That is how it is done in real life too.

## What you can do now

When somebody says *it is encrypted, so it is safe*, you know the next questions: with what, who has the key, and where is it kept?

One last rule for a programmer: **never invent your own encryption.** Use the known tools, with the options that their manuals recommend.

Write your five lines in the notebook. Next comes **Windows for Linux People**: the same questions, on the other system.
