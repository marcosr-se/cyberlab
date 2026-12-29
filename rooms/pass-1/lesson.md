## The file that got out

Lantern Supplies is the shop of **Not Your Invoice**. Somebody has found a copy of its user file on a public website. Today you work for the shop.

Any file can be stolen one day: through a flaw, a lost backup or an angry employee. How the passwords were **kept** decides what happens next:

```
                       ┌─► kept well   ──►  an incident: a bad week
 the file is stolen ───┤
                       └─► kept badly  ──►  a disaster: the passwords are known that night
```

You have to find out which of the two it is, say who is in danger, and repair the shop.

Press **Start machine**, and look at the file that got out:

```run
cd ~/leak
head -5 users.txt
```

Each line is a user:

```
nora27:0c1f7d…9ab2
└─┬──┘ └────┬────┘
 name     record: what the shop keeps in the place of the password
```

The **record** is the SHA-256 of the password. You know it from **Hashes, Keys and Certificates**: 64 characters, and no way back.

## Same password, same record

Remember the first rule of a hash: *the same content always gives the same hash*. Look at what it does here:

```
 ada     "my-boat-9"   ──► SHA-256 ──►  77e0…
 bruno   "my-boat-9"   ──► SHA-256 ──►  77e0…     ◄── the same record
 carla   "snow-2031"   ──► SHA-256 ──►  b94d…
```

So the file already tells a secret, and you have not broken anything: it says who has the same password as somebody else. You only need commands that you know, with `:` between the pieces.

[[twins]]

When so many people have the same password, it is not a coincidence. It is a password that everybody thinks of.

## No way back, but a way round

Nobody can calculate a password from its record. But people choose the same few passwords again and again, and there are lists of them. So an attacker goes **forwards**, with a list:

```
 the list                                   users.txt
 "sunny-day"  ──► SHA-256 ──► 5b0e…   ──►   is 5b0e… there?  ──►  no
 "blue-door"  ──► SHA-256 ──► e1d7…   ──►   is e1d7… there?  ──►  yes: diego31, wanda14
```

This is a **dictionary attack**. It breaks nothing: it only tries and compares.

You are going to do the same, for the opposite reason: to warn those people before somebody else gets there. Your list is `common.txt`, with 3,000 common passwords.

> The professional tools for this are called Hashcat and John the Ripper. You do not need them today: ten lines of Python are enough. A company may do this with **its own** file. With the file of somebody else you have no permission, and you know the answer from **Rules of Engagement**: stop.

## A hash in Python

The library is called `hashlib`. Try it:

```
student@target:~/leak$ python3
>>> import hashlib
>>> hashlib.sha256("boat".encode()).hexdigest()
'25cdb46d8d2115a24eb15c3c58f34f3330cfca4fec249ff70b7cad2bb560a0dd'
>>> exit()
```

| Piece | What it does |
|---|---|
| `"boat".encode()` | from text to bytes, because a hash works with bytes. It is the opposite of the `decode()` of **Small Tools, Big Help** |
| `hashlib.sha256( … )` | calculates the hash |
| `.hexdigest()` | writes it with 64 characters, as `sha256sum` does |

**Is something wrong?** In **Hashes, Keys and Certificates**, the hash of `boat` started with `c988ce`. That one was made with `echo`, which adds the end of the line, and the end of the line was hashed too. One invisible character, and everything is different. That is why your program needs `strip()`.

Two more pieces of Python:

| Piece | What it does |
|---|---|
| `"ada:77e0".split(":")` | cuts at the `:` and not at the spaces |
| `if key in table:` | true if the dictionary `table` has that key, like `containsKey` in Java |

## Who is in danger?

Here is the program, with two gaps. Type `nano weak.py`, copy it from here and fill the gaps:

```
import hashlib

table = {}                              # from each hash to its password
for line in open("common.txt"):
    word = line.strip()
    table[______________] = word        # gap 1: the hash of this word

for line in open("users.txt"):
    user, record = line.strip().split(":")
    if ______________:                  # gap 2: is this record in our table?
        print(user)
```

An attacker would also print `table[record]`, and that is the password. You print only the name. You have to warn these people, and for that you do not need to know their secrets.

[[danger]]

[[staff]]

It took less than a second, because each hash of the list is calculated **once** and works against everybody. The next two steps take away those two advantages: *once for everybody*, and *less than a second*.

## Salt: once for everybody is over

A **salt** is some random data, different for each user. It is added to the password before the hash, and it is kept in the record, where everybody can see it:

```
 ada     "my-boat-9" + 7f3c…  ──► hash ──► 19be…     in the file:  ada:7f3c…:19be…
 bruno   "my-boat-9" + c05a…  ──► hash ──► e447…     in the file:  bruno:c05a…:e447…
```

- Two equal passwords do not look equal any more.
- The work done for Ada is useless for Bruno. The attacker has to calculate the whole list again for each salt.

**The salt is not a secret.** The shop needs it to check a password, so it is in the file, and whoever steals the file has it too. Its job is not to hide anything. Its job is to make each user a separate problem.

[[salt]]

## Slow: less than a second is over

SHA-256 was made for files, and for a file you want it to be fast. For a password you want the opposite. So you repeat the hash, many times:

```
 password + salt ──► hash ──► hash ──► hash ──►  …  ──► hash ──► record
                     └──────────── 100,000 rounds ───────────┘
```

A person who logs in waits for this once. An attacker waits for it with **every** try.

This is called **PBKDF2**, and you have already used it: it was the option `-pbkdf2` of `openssl`. The number of **rounds** says how slow it is.

`speed.py` counts how many passwords this computer can try in one second. Give it a few seconds:

```run
python3 speed.py
```

[[million]]

## Slow does not save a bad password

`slow.txt` has one record of the new kind. The team made the account `tester` only for this experiment:

```
tester:pbkdf2:100000:d8c4…:6c8a…
  │      │      │      │     └─ the hash
  │      │      │      └─────── the salt
  │      │      └────────────── the rounds
  │      └───────────────────── how it was made
  └──────────────────────────── the name
```

Its password is in `common.txt`. To find it, you need to calculate the same thing for each word of the list. These two lines read the record and make one guess:

```
user, kind, rounds, salt, record = open("slow.txt").read().strip().split(":")

guess = hashlib.pbkdf2_hmac("sha256", word.encode(), bytes.fromhex(salt), int(rounds)).hex()
```

| Piece | What it does |
|---|---|
| `hashlib.pbkdf2_hmac("sha256", password, salt, rounds)` | PBKDF2, with SHA-256 inside |
| `bytes.fromhex(salt)` | the salt of the file is written as text, and this gives its bytes |
| `.hex()` | from bytes to text again, to compare it with the record |
| `break` | leaves the loop, as in Java |

Now write `slow.py`. Read the record first. Then go through the words, make a guess with each one, and stop when it is equal to the record. This time it needs from a few seconds to half a minute, and that is the idea.

[[tester]]

The attacker had much more work, and still found it, because the password was on the list. **The salt and the rounds protect the passwords that are not on a list.** That is why a good shop does two things: it keeps the passwords slowly, and it does not accept the common ones.

## Long, or strange?

For years, websites have asked for *a capital, a number and a sign*. That is **complexity**. People answer with `Winter-2027!`, and every list of the thieves has it. Is it better to ask for **length**? Calculate it, for passwords that a machine has chosen at random:

| | How it is | How many there are |
|---|---|---|
| **A** | 8 characters, of the 95 of a keyboard | 95 × 95 × … eight times: `95 ** 8` |
| **B** | 14 small letters, of 26 | `26 ** 14` |

In Python, `10 ** 3` is 10 × 10 × 10, and the `_` in a number only helps you to read it. A good graphics card tries 20,000 million fast hashes in a second, and a day has 86,400 seconds. So for a list of a million million passwords, the days are:

```
student@target:~/leak$ python3
>>> 10 ** 12 / 20_000_000_000 / 86_400
0.0005787037037037037
>>> exit()
```

[[length]]

A person does not choose at random, so count well: `iloveyoumylove` also has 14 letters, and a thief thinks of it too. Four or five **words chosen by a dice** are long, and can be remembered. That is a **passphrase**.

## The shop today

The tab **root@target** is open now. The shop is still working with the old records. It is one Java file, `/srv/site/App.java`, and this is the way of a password through it:

```
 register  ──►  keep(user, Fast.record(password))  ──►  users.txt
 log in    ──►  fits(password, record)  ──►  Fast.matches(password, record)
```

| Piece | What it is |
|---|---|
| `Fast` | the old way: SHA-256, without salt |
| `Slow` | the good way: PBKDF2 with a salt. Somebody started this class and left three gaps. Nobody uses it yet |
| `keep(user, record)` | writes the record of a user in `/srv/site/users.txt` |
| `fits(password, record)` | true if that is the password of the record |

You will do it in three small steps: finish `Slow`, use it for the new customers, and renew the old ones.

## Finish the class Slow

This is what you will find. The notes on the right are a little longer here:

```java
static class Slow {
    static final int ROUNDS = 1;                 // GAP 1: one round is not slow

    static String record(String password) … {
        byte[] salt = new byte[16];              // sixteen bytes, all of them zero
                                                 // GAP 2: fill it
        byte[] hash = hash(password, salt, ROUNDS);
        return "pbkdf2:" + ROUNDS + ":" + hex(salt) + ":" + hex(hash);
    }

    static boolean matches(String password, String record) … {
        String[] part = record.split(":");       // "pbkdf2", rounds, salt, hash
        byte[] kept = bytes(part[3]);            // the hash that is in the file
        byte[] now = hash(password, …);          // the hash of what they type now
        return false;                            // GAP 3: compare them
    }
    …
}
```

And these are the pieces that you need:

| Java | What it does |
|---|---|
| `100_000` | the number 100000. The `_` only helps you to read it |
| `new SecureRandom().nextBytes(data);` | fills the array `data` with random bytes. The ordinary `Random` is not good here, because its numbers can be predicted |
| `MessageDigest.isEqual(a, b)` | true if two arrays of bytes are equal. It always reads them to the end |

- **Why not another comparison?** Most of them stop at the first difference. So the time that they take says something about how much was right. With a hash the risk is small, but the good habit costs nothing.
- **How many rounds?** For PBKDF2 with SHA-256, OWASP recommends **600,000** (checked in December 2026). This machine is small and its Java runs in an economy mode, so here 100,000 is enough. In a real shop, use the highest number with which a login still feels quick, and never less than what OWASP says.
- The method `hash` is finished. It calls the PBKDF2 that comes with Java. You do not have to learn it by heart: nobody does.

Open the file. In `nano`, Control+W (F6 on Windows and Linux) searches for `class Slow`:

```
root@target:~# nano /srv/site/App.java
```

[[gaps]]

## New customers

The class is ready, and nobody calls it. Two things have to change:

1. `register` keeps a `Fast` record.
2. `fits` only understands the old records. From now on, the file has two kinds.

```
 how does the record start?
    with "pbkdf2:"      ──►  Slow.matches(password, record)
    with anything else  ──►  Fast.matches(password, record)
```

In Java, `record.startsWith("pbkdf2:")` answers that question.

After your changes, compile the shop and start it again:

```
root@target:~# restart-site
```

Then press **Open the website**, register two people with the same password, and look at the last two lines of the file:

```
root@target:~# tail -2 /srv/site/users.txt
```

[[new]]

## Old customers

A new record is made from the password. The shop does not have it, and from the old record there is no way back. But there is one moment when the shop has the password of Mia in its hands. It is when she logs in:

```
 log in ──► is the password right? ──no──►  "Wrong user or password", and touch nothing
                     │ yes
                     ▼
            is it an old record? ──yes──►  keep a new one, made by Slow
                     │                         │
                     ▼                         │
                  "Hello"  ◄───────────────────┘
```

Here are two old customers to try it with, `mia` with `mia-Bird-27` and `leo` with `leo-Lamp-58`. Look at the record before and after:

```
root@target:~# grep "^mia:" /srv/site/users.txt
```

[[old]]

The number of rounds is in the record too. The day that they are too few, your `if` can also look at that number, and everybody is renewed again.

**And the ones who never come back?** Their fast records are still in the file. After some months, a shop deletes them, and asks those people to choose a new password if they return.

## What the repair does not repair

You have protected the shop against the **next** theft. The copy that got out is still out there, with its fast records, and nothing that you do on this machine can change it.

And the worst damage is not in the shop. People use the same password in many places:

```
 users.txt ──► a name and a password ──► the same password opens their email
                                                     │
              all their other accounts  ◄── "I have forgotten my password"
```

Trying stolen passwords on other websites is called **credential stuffing**. Nobody wants to steal your account in a shop of rain gauges. They want your email.

[[who]]

## Rules that people can live with

The people who work at the shop have a **password policy**: the settings that decide which passwords are good and how long they live. This is the old one:

| | Setting | Value | What it is for |
|---|---|---|---|
| 1 | **minimum length** | 6 | too many to try |
| 2 | **complexity** | a capital, a number, a sign | the same, but it helps much less |
| 3 | **maximum age** (*expiration*) | 30 days | a stolen password dies one day |
| 4 | **minimum age** | 0 days | how long you wait before you change it **again** |
| 5 | **password history** | 1 | how many of the last ones you cannot use again, with today's one in the count (*reuse*) |
| 6 | **compromised credential monitoring** | off | looks for it in the lists of what has been stolen |

Number 4 looks strange. Why stop somebody who wants to change? Because without it, the history does not work: with a history of 5, you change six times in two minutes and you are back at your favourite. With one day, that costs a week, and nobody does it.

[[policy]]

Today the guide of NIST, the American agency of standards, says (SP 800-63B, 2025): **at least 15 characters** if the password is alone, or 8 with a second step; **no complexity**; **no change by calendar**, only when there is a sign that it was stolen; and **always** a look at the list of the known ones. If a contract still asks for expiration, put a long one, such as a year.

The history stops reuse in **your** shop. For reuse in **other** shops there is no setting. Only number 6 sees it.

## Is it on the list of the thieves?

*Have I Been Pwned* keeps hundreds of millions of stolen passwords. But you are not going to send it the password of Nina to ask! You send **five characters** of its hash:

```
 the shop                                             the list
 hash of the password: 5BAA6 1E4C9…
 "what do you have that starts with 5BAA6?"  ──────►
                                             ◄──────  hundreds of endings, all of them
 is 1E4C9… there?  the shop looks, at home
```

The list never knows which one you were looking for: you are hidden among hundreds. This is **k-anonymity**. The best moment to ask is when the password is chosen, and again at each login.

After a yes: block the password, close the open sessions, ask for a new one, and look at what the account did. It is not a punishment, and it does not wait for Monday.

This is the **policy report** of the shop, one month after the new rules (15 characters, minimum age of one day, history of 24, and the list on). It cannot say how long a password is, because the shop only has a hash. It says **under which rules** it was made:

```
account        last change       made under   on the list   changes today
staff-ada      25 days ago       new rules    no            0
staff-tom      200 days ago      old rules    no            0
staff-nina     12 days ago       new rules    YES           0
staff-leo      today             new rules    no            25
staff-sara     3 days ago        new rules    no            0
```

[[report]]

A report like this is one part of **account auditing**: you look at the **accounts themselves**, and ask if each one is alive and normal. Besides the password, look at:

- the **last login**. An account that nobody has used for 90 days is **dormant**: close it, and wait to see who asks. A thief likes it, because its owner will not notice.
- **where and when** it is used, and if that has changed.
- **new accounts**, and accounts that have become administrators. Who asked for them?

It is not the same as an *access review*, where a boss answers *does this person still need this?* The audit looks at what the account **does**. The review looks at what it **may** do.

## What would you choose tomorrow?

| Name | When |
|---|---|
| **Argon2id** | the first choice today, if you can add a library. Each try also needs a lot of memory, and that is hard for the attacker's graphics cards |
| **bcrypt** | older, and you will find it in many projects. With a good setting, it is still acceptable |
| **PBKDF2** | when you want what already comes with the language, as here |

With a library it is even easier than what you have done: one call makes the record, with its salt inside, and another one checks it.

**And nobody writes their own.** A bad way of keeping passwords works perfectly on the first day: everybody can log in, and no test fails. You only learn that it was bad on the day when the file is stolen.

## What you can do now

You can look at a stolen user file and say how bad it is, and you can write a login that makes the next theft much less serious. You can also repair a password policy, and read the report of who does not follow it.

Write your five lines in the notebook, and keep your two programs there too. This room is one of the two roads to **Thinking Before Coding**, where you look for flaws like this one before the program exists. The other road goes through **What Happened Last Night** and **When Errors Talk**.
