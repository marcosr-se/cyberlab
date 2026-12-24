## Your first complete room

You are going to do the whole cycle: attack, explain, fix and detect. The flaw is the most common one in real websites: **broken access control** is number 1 in the OWASP Top 10, the best-known list of web flaws.

Press **Start machine** and then **Open the website**. It is an online shop. You have a normal customer account:

| User | Password |
|---|---|
| `mia` | `mia123` |

## Two different questions

A site with accounts has to ask two questions, and they are easy to mix up:

| Question | Name | At the airport |
|---|---|---|
| Who are you? | **Authentication** | They look at your passport |
| May you do this? | **Authorisation** | They look at your ticket: this flight, this seat |

A passport does not let you board any plane you like. You need both checks, and the second one is needed **every time**, for each thing you ask for.

[[predict]]

Now try it in the browser. Change the number in the address by one or two and press Enter. Some numbers do not exist, so try several.

## Doing it forty times

Forty numbers by hand is boring. In the terminal you can do it in one line, but `curl` has to log in first.

**Step 1. Log in and keep the cookie.** `-c jar` saves the cookies in a file called `jar`:

```
curl -c jar -d "user=mia&password=mia123" http://target/login
```

**Step 2. Ask for a page as Mia.** `-b jar` brings those cookies back:

```
curl -b jar http://target/invoices
```

**Step 3. Repeat.** This is the `for` loop of the shell, next to the one you know from Java:

```
for i in $(seq 1 5); do echo "number $i"; done

for (int i = 1; i <= 5; i++) { System.out.println("number " + i); }
```

`seq 1 5` writes the numbers from 1 to 5, and `$i` is the value in each turn. Between `do` and `done` you can put any order, with its pipes too. Add `-s` to `curl` (*silent*), so that it does not draw a progress bar.

[[invoice]]

[[why]]

This flaw has a name of its own: **IDOR**, *insecure direct object reference*. The address points straight at an object (`id=1003`), and nobody checks whose it is.

## Repairing the shop

The tab **root@target** is open now. The shop is one Java file. Open it with `nano`, a simple text editor:

```
nano /srv/site/App.java
```

| Keys | It does |
|---|---|
| Control+W | searches for a text |
| Control+O, then Enter | saves |
| Control+X | leaves |

Search for `Web.Reply invoice(`. This is the method, and the missing question is marked:

```java
static Web.Reply invoice(Web.Request request) {
    String user = currentUser(request);
    if (user == null) return Web.redirect("/");            // who are you?

    int id = Integer.parseInt(request.query.getOrDefault("id", "0"));
    Invoice invoice = invoices.get(id);
    if (invoice == null) return Web.page(404, …);          // does it exist?

                                                           // is it yours?  ◄── missing

    return Web.page("Invoice " + invoice.id(), …);
}
```

An `Invoice` has the methods `id()`, `owner()`, `text()` and `euros()`. The owner is the name of the user, such as `"mia"`.

When you have written your line, save and run:

```
restart-site
```

If your code does not compile, it will show you the error and leave the shop as it was.

[[fix]]

> **Would random numbers have been enough?** If the invoices had long random numbers instead of 1003, 1004, 1005…, guessing them would be very hard. It helps, but it is the same as the hidden port: whoever gets the number goes in. The check is the real fix.

## Was anybody here before you?

You have closed the hole. A good defender now asks: *did somebody use it?*

The shop writes one line for each request. In the tab **root@target**:

```
head -3 /var/log/site/last-night.log
```

```
2026-12-23T18:02:11Z  10.20.0.27  mia  GET  /invoice?id=1003  200
└────────1─────────┘  └───2────┘  └3┘  └4┘  └──────5───────┘  └6┘
        when             address  user        page          result
```

The fields have one space between them. `cut` keeps only the ones you want:

```
cut  -d' '  -f3,5  file
      │       └─ keep fields 3 and 5
      └───────── the fields are separated by a space
```

You already know `sort`, `uniq -c` and `head`. `sort -u` is new: it sorts and removes the repeated lines (*unique*).

[[thief]]

[[alarm]]

Nothing in those lines is an error. Every answer was `200 OK`. The attack is only visible when you compare **what each person does** with what is normal. That is a large part of the job in defence.

## What you can do now

You have done a complete security job: you found a flaw, proved it, explained the cause, repaired it without breaking the shop, and found who had used it before.

This one deserves a good note in your notebook. Write it as if it were for somebody who has never seen the shop: it can be the first page of your portfolio.
