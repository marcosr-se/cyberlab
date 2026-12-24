## A program that does what it says

In **When Errors Talk**, a website failed and said too much. The shop of this room does not fail. There are no strange characters, no password to guess and no page that somebody left open. The program does exactly what its code says, and **what the code says is wrong**.

These are flaws of the **business logic**: the rules of the business, such as *each voucher can be used once*.

Press **Start machine** and then **Open the website**. It is the new shop of Lantern Supplies, and you are a customer again:

| User | Password | What she has |
|---|---|---|
| `mia` | `mia123` | 40 euros, and five gift vouchers of 20 euros |

| Page | What it is for |
|---|---|
| `/shop` | to buy, and to use a voucher |
| `/account` | her money, her vouchers, and every movement |

## First, be a good customer

To find what a program should not allow, you need to know what it does when everything is normal. In the browser, log in, buy **one lamp**, and look at the account.

Then do the same as in **Not Your Invoice**, and log in from the terminal:

```run
curl -s -c jar -d "user=mia&password=mia123" http://target/login
curl -s -b jar http://target/account
```

There are the codes of the vouchers. This is how you use one of them, with its own code:

```
curl -s -b jar -d "code=GIFT-…" http://target/voucher
```

Use only one for now. You will need the others later.

[[again]]

## A number that nobody imagined

The weather station costs 1900 euros, and Mia has a few. The shop does check it: when the total is more than her money, it says no.

But where does the total come from?

```
 total  =  lamps × 35   +   cables × 10   +   stations × 1900
             │                  │                  │
             └──────────────────┴──────────────────┴── these three numbers come from the visitor
```

The form of the shop does not let you write less than 0. You know from **Between Browser and Server** what that is worth. An order written by hand looks like this:

```
curl -s -b jar -d "lamp=1&cable=2" http://target/order
```

Think of what the multiplication does with each number that you could write there.

[[negative]]

## Look first, act later

The second flaw is about **time**. This is what the shop does with a voucher:

```
 1. look in the list of used vouchers: is it there?  ──yes──►  "it has already been used"
          │ no
 2. ask the bank if the voucher is good                        slow: more than a second
          │
 3. write the voucher in the list, and pay 20 euros
```

You have tried it, and it works: the second time, it says no.

But a website serves many people at the same time. Each request has its own **thread**, and several threads can go through the same code at once. Look at two requests that bring the same voucher:

```
 time   request A                      request B                      the list
  │     1. is it there?  no                                           (empty)
  │                                    1. is it there?  no            (empty)
  │     2. …asks the bank…             2. …asks the bank…             (empty)
  │     3. writes it, pays 20 euros                                   the voucher
  ▼                                    3. writes it, pays 20 euros    the voucher
```

B looked before A had written. When B pays, what it saw is not true any more, and nobody looks again.

This mistake is called **check-then-act**: a program looks, and acts later, with a **window** of time in between. It belongs to a bigger family, the **race conditions**: the result depends on who arrives first.

## Two commands at once

You need two requests inside the same second. The shell can do it with one symbol:

| You type | The shell |
|---|---|
| `A ; B` | runs A, waits until it ends, and runs B |
| `A & B` | starts A and does **not** wait: it runs B at once |
| `wait` | waits until everything that you started with `&` has ended |

One `&` alone is not the `&&` of **Make the Shell Work for You**, which does wait for the first command.

Try it with the front page. Each `curl` writes in its own file, so that the two answers do not mix:

```run
curl -s http://target/ > one & curl -s http://target/ > two & wait
```

The shell adds some lines of its own:

```
[1] 214                        ◄── the first command has started, and its PID is 214
[2] 215
[1]-  Done    curl -s …        ◄── the first command has ended
[2]+  Done    curl -s …
```

[[twice]]

[[why]]

## A range has two ends

The tab **root@target** is open now. This is the part of the method `order`, in `/srv/site/App.java`, that reads the pieces of each product:

```java
int pieces;
try { pieces = Integer.parseInt(request.form.getOrDefault(p.name(), "0")); }
catch (NumberFormatException e) { return Web.page(400, "Write the pieces with a number", BACK); }
total += pieces * p.euros();
```

It asks *is it a number?*, as you did in the last room. It never asks *does this number make sense?*

And a range has two ends. An `int` that is too big goes round and starts again:

```
 429496730 cables × 10 euros  =  4294967300    it does not fit in an int
                              →  4             what Java gives you
```

That is a lot of cable for 4 euros. So the rule is: check **both ends** of each value, in the server, before you use it for anything. To look only at the total is not enough: one station and 187 cables less make 30 euros, and 30 looks like a normal total.

[[range]]

## One step and not two

These are the lines of the voucher. The notes are not in the file:

```java
if (used.contains(code)) {                      // 1. look
    log(user, code, "refused");
    return Web.page(409, "This voucher has already been used", BACK);
}
askTheBank(code);                               // 2. slow
used.add(code);                                 // 3. write
```

`used` is a set that many threads can use at the same time without breaking it. So each line is safe alone. The window is **between** the lines, and no set can close it for you.

If you put 1 and 3 closer together, the window is smaller, and it is still a window. To look and to write have to be **one single step**. Java has several ways, and one of them is enough:

| Piece | What it does in one single step |
|---|---|
| `used.add(code)` | writes the code, and answers `true` if it was new or `false` if it was already there |
| `vouchers.remove(code)` | takes the voucher out of the map, and gives you its euros, or `null` if somebody took it before |
| `flag.compareAndSet(false, true)` | with an `AtomicBoolean`: changes it only if it was `false`, and says if it did |
| `static synchronized …` | a method with a lock: only one thread at a time can be in the methods of the class that have it |

The programmer of the shop knew this. In the same file, `pay` also looks first and acts later, but nobody can come in between:

```java
static synchronized boolean pay(String user, int euros) {
    if (money.get(user) < euros) return false;        // look
    move(user, -euros, "order");                      // act
    return true;
}
```

The button of this question works for about half a minute. It sends the same voucher many times at once, and then it looks for windows that are too small to see.

[[once]]

## When the shop has two servers

`synchronized` and `used` live in the memory of **one** program. A big shop has several servers, each one with its own memory. If A goes to one server and B to another, both of them say *it has not been used*.

Then the decision belongs to what they share, the database. In SQL it can be one single step too:

```sql
UPDATE vouchers SET used = 1 WHERE code = 'GIFT-…' AND used = 0;
```

The database says how many rows have changed. With 1, the voucher is yours. With 0, somebody was faster. A `SELECT` before it would be the same mistake again: to look first, and act later.

## What the shop decided last night

The code of a voucher travels in the body of the request, so `access.log` only has `POST /voucher`. It cannot say which voucher it was. An important program has to write down **its own decisions**, and this one does. Here is your attack:

```
root@target:~# grep mia /var/log/site/vouchers.log
```

The decisions of last night are in `/var/log/site/vouchers-last-night.log`:

```
2027-01-14T18:02:11Z  ada  GIFT-7KQ2M4XB  accepted
└────────1─────────┘  └2┘  └─────3─────┘  └──4───┘
        when          user     voucher     decision
```

| For the same voucher | What has happened |
|---|---|
| one `accepted`, and then `refused` | somebody pressed the button again, and the shop said no. All is well |
| two `accepted`, only one time | it can be an accident: a double click at a bad moment |
| two `accepted` or more, and then the same with another voucher, and another | somebody knows what they are doing |

One more option helps here. `uniq -d` (*duplicated*) keeps only the lines that are repeated, and shows each one once. As with `uniq -c`, the equal lines have to be together, so `sort` goes first.

[[thief]]

[[loss]]

> **The best alarm has no number in it.** In the last room you had to choose how many errors are too many. Here there is a rule that can never be broken: *a voucher is accepted once*. If it happens one single time, somebody has to know.

## Four questions for any program

No tool finds these flaws for you, but four questions find most of them:

| Ask | In this shop |
|---|---|
| Can it be **negative**? Or zero, or enormous? | the pieces of cable |
| Can it happen **twice**? | the voucher |
| Can the steps go in **another order**? | for example, to collect the station before you pay for it |
| **Who pays** if it goes wrong? | the shop, 20 euros each time |

You do not need a computer to ask them. The best moment is before you write the code.

[[four]]

## What you can do now

You can find a flaw in a program that never fails, close a window of time so that nobody fits in it, and tell a double click from a thief.

Write your five lines in the notebook, with the four questions. Next comes **Thinking Before Coding**: to ask them for a whole program, when it is still a drawing.
