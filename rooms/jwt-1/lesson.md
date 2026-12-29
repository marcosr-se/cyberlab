## An old telephone

Paul was the boss of Lantern Supplies until last month. They said goodbye with a cake. Today he writes:

> *I have found my old telephone in a drawer. I opened the page of the staff, and it did not ask me for anything. I can see how much you have sold today. I do not think I should.*

Paul has sent you what his telephone keeps for that page. It is in the machine. Press **Start machine**, and look at it:

```run
cat /root/files/paul.card
```

It is a cookie, but it is not like the numbers of **Who Are You?**. It has three pieces, with a dot between them. The one in the middle is only base64, and you know how to open it:

```run
cut -d. -f2 /root/files/paul.card | base64 -d
```

It may complain at the end, with *invalid input*. These cards leave out the last `=` of the base64, and nothing else is wrong.

[[number]]

## A table, or a card

With a session, the browser keeps a number, and **the shop** keeps the table that says what it means. But Lantern Supplies now has three machines: the shop, the stockroom and the workshop. The three of them would need the same table.

So they give a **card**. All that is needed is written on it, and it is signed:

```
 session     5ecb845c…              the shop looks in its table:  "ah, it is Ruth"

 card        eyJhbGci….eyJjYXJk….QKGO2epZ…
             └───┬───┘ └───┬────┘ └──┬───┘
           how it is     what it     the signature
            signed        says
```

It is called **JWT**, *JSON Web Token*, and you will see it in half of the programs of the world. It always begins with `eyJ`, which is how `{"` looks in base64.

You know signatures with two keys, from **Hashes, Keys and Certificates**. This one is simpler, with only one secret: you calculate the hash of the text and the secret **together**. Its name is `HS256`. Whoever has the secret can do the same sum, and see if it gives the same. Whoever changes one letter of the text needs the secret to do the sum again.

[[hidden]]

## Who says how to look at it?

This is how the shop reads a card:

```run
grep -A 7 "Map<String, String> read(" /srv/site/App.java
```

`part[0]`, `part[1]` and `part[2]` are the three pieces. Read the line of the `if` slowly, as if it were a sentence:

> *If the card says that it is signed with* `HS256`*, and the signature is not good, out.*

And if the card says another thing? Then there is no *out*. Nobody looks at the signature.

The first piece is written by whoever brings the card. It is as if somebody at the door said: *my passport is of the kind that you do not have to check*. There is even a name for it in the standard, `none`, and many libraries used to accept it.

> The shop signs in only one way. So the shop knows it, and does not have to ask the card.

To compare signatures you have `MessageDigest.isEqual`, from **Hash Day**. It wants bytes: `text.getBytes()`.

[[sign]]

## A secret that is a word

The signature is as good as the secret. This one was chosen by somebody in a hurry, and it is in a file:

```run
cat /srv/site/secret.txt
```

Remember **Hash Day**. If you have the hash, you can try a whole list of words in your house, without anybody seeing it. Here it is the same: everybody who works in the shop has a card, and with one card you can try each word until the signature comes out the same. After that, they sign whatever they want.

In `/root/files/words.txt` there is one of those lists, a very short one.

[[line]]

A secret for a machine does not have to be easy to remember. So let the machine choose it. In Linux there is a file that never ends, `/dev/urandom`, and only bytes that nobody can predict come out of it. `head -c 32` takes 32 bytes, and `base64` turns them into letters:

```
head -c 32 /dev/urandom | base64 > FILE
```

The shop reads its secret when it starts, so you have to restart it.

[[secret]]

What has happened to the card of Paul? Its signature is not good any more, and neither are the ones of everybody else. **To change the secret is the emergency button**: it takes everybody out at once. For Paul alone, you need something finer.

## What the card does not know

When Paul left, somebody took him out of the list of the staff. He cannot log in. But nobody asks him to, because he has a card.

It is the price of not having a table. With a session, you erase one line and it is finished. A card is already in the street, and **it goes on saying what was true on the day that you made it**. There are two answers, and a good program has both.

**One: a card is good only for a time.** The usual name is `exp`, and the time is written in seconds, counted since the first of January of 1970. In Java:

```java
Instant.now().getEpochSecond()                  // now
Instant.now().getEpochSecond() + 3600           // in one hour
Long.parseLong(says.get("exp"))                 // from text to number
```

You have to write it in `make`, and to look at it in `read`. And what do you do with a card that has no `exp`?

[[end]]

**Two: the card says *who*, and the shop says *what they may do*.** The list of the staff is there, and it is of today. The method `person(name)` gives you the line of somebody: their name, their role and their password. If they are not in the list, it gives `null`.

[[role]]

> You may think: *if I look at the list each time, I did not need the card*. It is a good question, and many people do not ask it. For one machine, a session is simpler and better. The cards are worth it when there are many machines, and then they look at the list only for the pages that matter.

## Come in with your other account

You know the buttons that say *Continue with…*, and the name of a big company. The big company looks at your password, and then gives the shop a card, signed by them. The shop never sees your password. This is what **OAuth** and **OpenID Connect** are for.

People say the two names as if they were one. They answer different questions:

| | The question | What the program receives |
|---|---|---|
| **OAuth 2.0** (*open authorization*) | **what may this program do** for you? | an *access token*: a key for some things. *It may read your calendar* |
| **OpenID Connect** (OIDC) | **who are you?** | an *ID token*: a card with your name, signed, for this program |

OIDC is built on top of OAuth: the same road, and one card more. A program that prints your photos needs OAuth, and does not care who you are. A button *Continue with…* needs OIDC. To use an access token as if it said who you are is a mistake that has opened many accounts.

```
 you ── "I want to come in" ──►  the shop
 you ◄── "go and ask them" ────  the shop
 you ── user and password ────►  the big company
 you ◄── a code ──────────────   the big company
 you ── the code ─────────────►  the shop ── "is it good?" ──► the big company
```

There is a lot of coming and going, and in each step there is a question that people forget:

| The question | Its name | Where you have seen it |
|---|---|---|
| to which address do they send the code? | `redirect_uri` | only to one that is written before, whole. As in **The Obedient Server** |
| did I ask for this, or has somebody sent me here? | `state` | it is the hidden key of **Clicks You Never Made** |
| was this card made **for me**? | `aud` | it is new |

The last one is for you. A stranger makes a game, with the same button. You play, and the stranger receives a card with your name, signed by the big company. Then they bring that card to Lantern Supplies.

[[aud]]

## The same letter, twice

The workshop also writes to the shop, without any person in the middle. When somebody brings back a lamp, it sends a signed letter: *give 40 euros back to the card of Ruth*. The signature is perfect, and the letter travels encrypted.

One night, somebody finds a copy of one of those letters in an old log. They cannot change a comma. They do not need to: they send **the same letter** again, and again. Ruth is very happy.

This is a **replay**: something that was good once is used again. The signature answers *who wrote it?* and *has it been changed?* It does not answer *have I seen it before?*

The stolen card is the same idea. And notice what does **not** help: encryption. A closed envelope can also be sent twice.

You need two more things, and both go **inside** what is signed:

| Inside the letter | The shop | Alone, it is not enough |
|---|---|---|
| the **time** when it was written | refuses what is older than 5 minutes | for 5 minutes, it can be repeated |
| a **nonce**, a *number used once* | keeps each number, and refuses it the second time | it would have to keep all the numbers for ever |

Together they are cheap: the shop only has to remember the numbers of the last 5 minutes. (In a JWT, that number is called `jti`.)

The shop now checks three things, in this order: **1** the signature, **2** the time, **3** the number. These letters arrived last night. `A` and `B` were accepted:

```
     arrived    written    number  signature  it says
A    20:00:05   20:00:04   7f31    good       give 40 back, order 9096
B    20:01:10   20:01:09   a822    good       give 15 back, order 9101
C    20:02:30   20:00:04   7f31    good       give 40 back, order 9096
D    20:03:12   20:03:11   c015    bad        give 900 back, order 9096
E    20:19:40   20:01:09   a822    good       give 15 back, order 9101
F    20:21:00   20:20:58   1b9e    good       give 15 back, order 9120
```

[[replay]]

## Last night

The shop writes down who comes in:

```run
head -4 /var/log/site/cards.log
```

```
20:03:06  192.0.2.48  HS256  9096  omar  /notes  200
└──┬───┘  └───┬────┘  └─┬─┘  └┬─┘  └┬─┘  └─┬──┘  └┬┘
  when     address   signed card  name   page   status
                      with  number
```

One visitor made their own card.

[[forger]]

And another one did not make any: they had a good one, of somebody else. Its signature is perfect, so you have to look at something different. First, look for the cards that have been used from more than one address: with `cut` take the pieces 2 and 4, and `sort -u` leaves each pair once.

Do not accuse anybody yet. People go out of their house and go on with the telephone. Then their address changes once, and does not come back. When the two addresses take turns, minute by minute, the same person is in two places.

[[stolen]]

[[alarm]]

## The other side

In the **Web Security Academy**, two that you can already explain:

1. [JWT authentication bypass via unverified signature](https://portswigger.net/web-security/jwt/lab-jwt-authentication-bypass-via-unverified-signature)
2. [JWT authentication bypass via flawed signature verification](https://portswigger.net/web-security/jwt/lab-jwt-authentication-bypass-via-flawed-signature-verification)

You do not need any extension of Burp. Select one piece of the card, and the *Inspector*, on the right, opens it and lets you change it.

In the second one, when there is no signature, the last dot stays.

[[outside]]

## What you can do now

When you see `eyJ`, you know what to ask:

1. Does the shop look at the signature **always**, in its own way?
2. Is the secret something that a machine has chosen?
3. When does it end?
4. Who says what this person may do: the card, or the shop?
5. Was it made for me?
6. If it asks for something to be done: have I seen it before?

One more thing. There are pages where you paste a card and they open it for you. Do not paste a real one: it is a key. You have seen that `cut` and `base64` are enough.

Tell Paul that he can throw the telephone away, and thank him.

Write your five lines in the notebook. The next room is **APIs Without a Face**: what the shop says to a telephone when nobody is looking.
