## Locked, and it was not me

> *I am Leo. My account has been locked for three days. I call the shop, they open it, and half an hour later it is locked again. I have not failed my password one single time.*

Press **Start machine** and then **Open the website**. Try to go in as `leo` with any wrong password, three times. The fourth time, write the good one, which is `leo-9Tq`.

You have just locked the account of Leo. You did not need his password for that.

[[why]]

What was happening to Leo has a boring explanation. In a drawer there is an old tablet that still has his old password, and tries it every ten minutes. But anybody could do the same on purpose, with all the customers, on the first day of the sales.

The lock wanted to stop the thief, and it has stopped the owner.

## Three ways of trying

Why is there a lock at all? Because the people who guess passwords do not do it by hand. There are three ways, and each one leaves another shape:

| | They have | They try | Its shape |
|---|---|---|---|
| **Brute force** | one name | many passwords | one name, a thousand failures |
| **Spraying** | many names | one password that somebody will have, such as `summer2027` | a thousand names, one failure each |
| **Stuffing** | pairs of name and password that were stolen in **another** shop | each pair, once | a thousand names, one failure each, and some of them go in |

The third one works because people use the same password everywhere. Nobody has to break anything: the password is the good one.

Go to the tab **root@target** and look at what this shop counts:

```run
grep -n "failures" /srv/site/App.java
```

[[kinds]]

## Count the hand, and not the name

Who is trying? You cannot know the person. But you know **the address** that each request comes from, and in this program it is in `request.address`. The visitor writes the name, and cannot write the address.

```
 old shop                              new shop

 leo          3 failures  ► locked     192.0.2.80      10 failures  ► that address waits
 (the tablet, a thief and Leo          203.0.113.7      0 failures  ► Leo goes in from his house
  all count together)
```

Four decisions, and each one has a reason:

| | |
|---|---|
| **count by address** | who tries, waits. The person whose name is used does not notice |
| **ten, and not three** | people fail more than you think. For a machine that needs thousands, ten or three are the same |
| **wait, and not lock** | a quarter of an hour is enough to make it useless, and nobody has to call anybody |
| **a good password does not clean the count** | if it did, a thief with an account of their own would go in with it after every nine attempts |

For the third one, the program has a method that nobody uses yet, `everyQuarter`. It runs something every fifteen minutes. A `Map` knows how to empty itself: `failures::clear`.

[[lock]]

> **Is it perfect?** No. A whole office goes out to the street with the same address, and somebody with money can use thousands of addresses. The big shops count in several ways at the same time, and add up. But this one stops almost everybody, and it does not hurt Leo. To allow only so many requests in a time is called **rate limiting**.

The names have to come from somewhere too. You know from **Who Are You?** that a page can say who is a customer: *we have sent you a link* for one name, and *we do not know you* for another. The sentence has to be the same for both, and it has to take the **same time**. If one answer always comes later, the clock tells the secret.

## Something that you have

Against the third way, no lock is enough. The thief has the good password, and goes in at the first attempt. So you ask for something else:

```
 something that you KNOW      a password             it can be copied without you noticing
 something that you HAVE      your telephone         if they take it, you notice
```

The best known one is the code of six digits that changes every half a minute. It looks like magic, and it is only a hash, like the ones of **Hash Day**:

```
     the shop                                   the telephone
  secret  +  the hour                         secret  +  the hour
        │ hash                                      │ hash
        ▼                                           ▼
      491 203              ══ equal? ══           491 203
```

On the first day, the shop and the telephone share a secret: it is the square that you photograph with the camera. After that they never talk to each other. They only do the same sum with the same clock.

A code that works only once is an **OTP** (*one-time password*). There are two families, and they differ in what they add to the secret:

| | They add | The code dies | It goes wrong when |
|---|---|---|---|
| **TOTP** (*time-based*) | the hour | after some seconds | one of the two clocks is wrong |
| **HOTP** (*counter*) | how many times the button has been pressed | when it is used, or when a later one is used | somebody plays with the button, and the two counts are not equal any more |

The app of a telephone is almost always TOTP. HOTP lives in some small objects with a button. The code that an SMS brings is an OTP too, but there is no sum: the shop invents a number and sends it.

[[otp]]

In this shop, Mia has a second step, with TOTP. In this lab, her telephone is a command:

```run
phone mia
```

In the browser, log in as `mia`, with `mia123`. The shop asks for the code. Now **do not write it**. Change the address by hand to `/account`.

## A door with a door beside it

The code was perfect. The sum was right. And it was not needed.

```run
grep -A 3 "String number = UUID" /srv/site/App.java
```

After the password, the shop writes the session in the table `sessions`, and only then it asks for the code. But for the rest of the shop, whoever is in that table **is in**.

```
 now        password ──► in the table ──► "and the code?" (nobody waits for the answer)

 better     password ──► in a waiting room ──► the code ──► in the table
```

You need a second table, for the people who have given one step and not the other one. When the code is good, they go from one table to the other.

And how many times may they try the code? There are only a million, and in each moment two are good. The easiest answer is: **once**. If it goes wrong, they begin again from the password, and that failure can count too. You know the method that looks and takes out in one step: `remove`.

[[second]]

## What the door saw last night

This is the record of the old shop, one line for each attempt:

```run
head -4 /var/log/site/door.log
```

```
2027-04-06T18:03:20Z  198.51.100.61  leo  no
└────────1─────────┘  └─────2──────┘  └3┘  └4┘
        when              address     user  did they go in?
```

If you count the failures of each address, the first ones of the list are the noisy ones: the tablet of Leo, and somebody who only tries with Mia. Do it, and look at them.

But the one that worries you makes little noise. It is the one that fails with **many different names**. For that, first keep the address and the name, then remove what is repeated, and only then count. You did it in **Hidden Doors** with your eyes. Now let the machine do it.

[[fell]]

[[alarm]]

## One key for all the keys

The best medicine against stuffing is a different password in each place. Nobody can remember ninety. A **password manager** can: it invents them, keeps them in an encrypted **vault**, and you remember only one, the **master password**. It also looks at the address of the page before it fills anything in. On a false page it stays quiet, and that silence is an alarm.

Now everything is in one box. So that box is what they attack:

| The attack | What stops it |
|---|---|
| they steal the file of the vault, and try master passwords at home | `A` a **long master password**, used nowhere else. The second step does not help here: the thief already has the file |
| a false copy of the program, from an advertisement | `B` download it only from the official page |
| an open vault, or a password that is still in the **clipboard** (what you have copied) | `C` it closes by itself after some minutes, and it empties the clipboard |

Against a thief who only learns the master password, a second step on the manager does help.

A company uses one with `D` **shared folders**: each team sees its own, the record says who opened what, and when somebody leaves, you know which passwords to change. And if the boss forgets the master password? That is decided before: somebody else can recover the vault of the company.

`E` is the silence of before: the manager offers nothing.

[[vault]]

## The other side

In the **Web Security Academy** there is an account with a second step that has the same problem as this one:

- [2FA simple bypass](https://portswigger.net/web-security/authentication/multi-factor/lab-2fa-simple-bypass)

They give you two accounts: yours, and the one of the victim, of whom you know the password but not the code. First go in with yours, step by step, and write down each address that you see.

[[outside]]

## What you can do now

You can look at a door and see what it counts, who suffers when it closes, and if the second step is a step or only a decoration.

And for your own life: a password manager, and the second step where it matters most, which is **your email**. Whoever has your email can ask for a new password in all the others, as you saw in **Who Are You?**.

Write your five lines in the notebook. One question stays open: where do these people get the names from? The next room, **What You Leave Behind**, begins with it.
