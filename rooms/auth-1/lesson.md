## The computer of the library

Mia writes to the shop:

> *Yesterday I bought a lamp from a computer of the library. I pressed* Log out*, I am sure of it. Today my address in the shop says* "Log out next time :)"*. I did not write that.*

Somebody has been kind to Mia. But she did log out. Try it yourself.

Press **Start machine** and then **Open the website**. Log in as `mia`, with the password `mia123`. Press **Log out**. Read the page, which is very polite.

Now you are the next person who sits at that computer. Write `/account` at the end of the address, and press Enter.

[[still]]

## Who has to forget?

You know from **How the Web Talks** what happens when somebody logs in. The shop writes a long number in a table, and gives the same number to the browser, in a cookie:

```
 the browser                       the shop
 ┌───────────────────┐            ┌──────────────────────┐
 │ session=5ecb845c… │  ◄──────►  │ 5ecb845c…   →   mia  │
 └───────────────────┘            └──────────────────────┘
   a copy of the key                the door that it opens
```

*To log out* is to break that. Look at what this shop does. Go to the tab **root@target**:

```run
grep -A 3 "Reply logout(" /srv/site/App.java
```

It says goodbye, and nothing more.

There are two places where it can be broken, and only one of them is yours. The browser belongs to the visitor: you can ask it to forget the cookie, and somebody can have kept a copy before. **The table belongs to you.** When a number is not in the table, all the copies of the world are worth nothing.

In this program the table is a `Map`, and it is called `sessions`.

[[logout]]

## A door that talks too much

Go back to the first page. Try to log in with the name `mia` and a wrong password, and then with the name `zoe`. Read the two answers.

The shop wants to help. But it also answers another question, one that nobody has asked aloud: *is this person your customer?* With a list of names and a little patience, somebody can find out all the customers of the shop. Think of a shop of lamps, and then think of a clinic.

It also makes the work of guessing passwords much shorter, because one half is already known.

So the shop has to say **the same thing** in the two cases. The same words, and the same status code: `curl -i` shows both to anybody.

There is another page with this problem. It is in the link *I have forgotten my password*. There, a good answer is true for everybody: *if you are a customer, you have an email*.

[[words]]

## The other door

Why would anybody attack your password, if there is another way in?

```
        front door                          back door
 ┌──────────────────────┐            ┌─────────────────────┐
 │  user and password   │            │  user and a code    │
 │  long, only in your  │            │  four digits        │
 │  head                │            │                     │
 └──────────────────────┘            └─────────────────────┘
                both arrive at the same room
```

Ask for a new password for `mia`. The emails of this lab all go to a file:

```run
tail -1 /var/log/site/emails.log
```

If nothing comes out, ask for it first in the website.

[[many]]

An account is as strong as **the weakest of its doors**.

## What a good code needs

| It has to be | Why | In this shop |
|---|---|---|
| impossible to guess | nobody can try them all | four digits, of `Random` |
| of one person | your code must not open my account | well done: it looks for the code of that user |
| for one time | an email stays in the box for years | it can be used again and again |
| short of life | fifteen minutes are enough | it lives until the next one |

The first and the third are for you. The last one is not in this exercise, but do not forget it in a real program: keep the hour together with the code.

You have used the two pieces that you need:

- For something that nobody can guess, `UUID.randomUUID()`, as in **Unwanted Guests**, or the `SecureRandom` of **Hash Day**. `Random` is made for games: whoever sees a few of its numbers can calculate the next ones.
- For only one time, the `Map` has a method that looks and removes **in one step**: `codes.remove(user, code)`. It removes that pair only if it is exactly the one that is there, and it gives you `true` if it was.

And there is one more thing that almost everybody forgets. Why do people change their password? Sometimes because they have forgotten it. And sometimes **because somebody else is inside**. If the old sessions stay open, the new password does not take anybody out.

To remove from a `Map` everything that belongs to one user:

```java
sessions.values().removeIf(user::equals);
```

Read it as: *of all the values, remove each one that is equal to* `user`.

[[code]]

## Who goes on after leaving?

The shop writes one line for each page that a session opens. The first word is the beginning of its number:

```run
head -4 /var/log/site/sessions.log
```

```
5ecb845c  2027-03-09T18:20:04Z  192.0.2.41  noa  /login
└──┬───┘  └────────┬─────────┘  └───┬────┘  └┬┘  └──┬─┘
 session          when            address   user   page
```

The lines are in the order of the clock, so all the people are mixed. If you put them in the order of the **first** word, each session comes out together, from the beginning to the end. You know the command: it is `sort`, without anything else.

After a `/logout`, a session should have nothing more. In this shop, some of them do. Most have an innocent reason: the person pressed the button *back* of the browser. For those, look at the address and at the hour.

[[victim]]

[[alarm]]

## The other side

In the **Web Security Academy** there is a shop with a back door that is even worse than this one:

- [Password reset broken logic](https://portswigger.net/web-security/authentication/other-mechanisms/lab-password-reset-broken-logic)

They give you an account, and you have to enter the one of Carlos. First ask for a new password for **your** account and do it all well, with Burp open. Then look at the last request, and ask of each value: *does the shop check this, or does it believe me?*

[[outside]]

## What you can do now

You can look at the door of a website, and look for the four questions that people forget:

1. When I leave, does **the shop** forget me?
2. Does it tell who is a customer?
3. Is the back door as strong as the front one?
4. When I change the password, who stays inside?

And you can answer Mia: she did everything well.

Write your five lines in the notebook. The next room is **Clicks You Never Made**. There, the session is the good one, and the person too. And they did not want to do it.
