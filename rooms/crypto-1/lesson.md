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

A **hash** takes something of any size and returns a short text that always has the same length:

```
"lamp"          ──► SHA-256 ──►  4f1c…  (64 characters)
a whole film    ──► SHA-256 ──►  a07b…  (64 characters)
```

(The hashes in this drawing are invented.) Three properties:

1. The same content always gives the same hash.
2. If you change one single letter, the hash is completely different.
3. There is no way back: you cannot get the content from the hash.

[[hash]]

That is why authors publish the hash of their programs: you download the program, calculate the hash yourself and compare.

[[tampered]]

## Encoding is not encrypting

**Base64** writes any data with letters and numbers, so that it can travel in a text. There is no key and no secret. It is like writing a number in Roman numerals: it looks strange, and anybody can read it.

You will recognise it because it uses letters, numbers, `+` and `/`, and it often ends in `=`.

[[encoded]]

## Encryption with one key

In **symmetric** encryption, the same key closes and opens the box. It is fast, and it is what protects your disk. The best known is **AES**.

```
 text ──► [ AES + key ] ──► nonsense ──► [ AES + the same key ] ──► text
```

`openssl` is the all-purpose tool:

```
openssl enc -aes-256-cbc -pbkdf2 -in a.txt  -out a.enc      close
openssl enc -d -aes-256-cbc -pbkdf2 -in a.enc               open  (-d: decrypt)
```

`-pbkdf2` turns your password into a strong key. Without it, trying passwords is much faster for an attacker.

[[safe]]

The encryption was perfect, and it did not help at all: the password was next to it. It is almost always like that. **People do not break the lock. They find the key.**

## Encryption with two keys

If two people have never met, how do they share a key? With **asymmetric** encryption, each person has two keys that belong together:

```
   PUBLIC key                           PRIVATE key
   you give it to everybody             you never give it to anybody
        │                                    │
        └── closes the box        opens the box ──┘
```

It is like a letter box: anybody can put a letter in, and only you have the key to take it out.

[[letter]]

## Signatures: the same keys, the other way round

If you use your **private** key on a text, you get a **signature**. Anybody with your public key can check that it was you and that nobody has changed the text. Only you could have made it.

```
openssl dgst -sha256 -verify PUBLIC_KEY -signature SIGNATURE TEXT
```

[[genuine]]

Look at what a signature does **not** do: the text can be read by anybody. Signing and hiding are different things.

## Certificates: whose key is this?

One problem is left. A website gives you its public key. How do you know that it is really the key of your bank, and not of somebody in the middle?

With a **certificate**: a file that says *this key belongs to `shop.lantern.example`*, signed by an authority that your browser already trusts. When you see the padlock (HTTPS, with a protocol called **TLS**), your browser has checked three things:

1. The name in the certificate is the name of the site that you asked for.
2. The date is right: it has not expired.
3. The signature belongs to an authority that it knows.

The padlock means that **nobody can listen to the conversation**. It does not mean that the shop is honest: a thief can get a certificate for the thief's own website.

```
openssl x509 -in website.crt -noout -subject       whose it is
openssl x509 -in website.crt -noout -dates         from when, until when
```

[[year]]

[[differences]]

## Now, repair something

[[vault]]

You have only moved the problem: now the secret is the key. But it is a small secret, in one place, with its own permissions. That is how it is done in real life too.

## What you can do now

When somebody says *it is encrypted, so it is safe*, you know the next questions: with what, who has the key, and where is it kept?

One last rule for a programmer: **never invent your own encryption.** Use the known tools, with the options that their manuals recommend.

Write your five lines in the notebook.
