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

Now try it in the browser: change the number in the address by one and press Enter. If there is no invoice with that number, go one step in the other direction.

## Logging in with curl

To try many numbers you will use the terminal, but `curl` has to log in first. The login gives a cookie with the session, as you saw in **How the Web Talks**. You can keep it in a file:

```run
curl -c jar -d "user=mia&password=mia123" http://target/login
curl -b jar http://target/invoices
```

- `-c jar` saves the cookies in a file called `jar`. This first command shows nothing, and that is normal: its answer has a cookie and a redirect, but no body.
- `-b jar` brings back the cookies of that file. So the second command shows Mia's list.

## Asking forty times

The shop has forty invoices, and their numbers are consecutive. The first one of Mia is almost at the beginning.

Forty numbers by hand is boring. You know the solution from **Make the Shell Work for You**, the `for` loop:

```run
for i in $(seq 1 5); do echo "number $i"; done
```

Now put the `curl` of an invoice inside, with `$i` in the place of the number. Use `-s`, and put the address between double quotes. You can add a pipe before `done`, to keep only the lines that you want.

[[invoice]]

[[why]]

This flaw has a name of its own: **IDOR**, *insecure direct object reference*. The address points straight at an object (`id=1003`), and nobody checks whose it is.

## The missing question

The tab **root@target** is open now, and the shop is yours to repair. It is one Java file, `/srv/site/App.java`. This is the method that shows an invoice. The notes on the right are not in the file:

```java
static Web.Reply invoice(Web.Request request) {
    String user = currentUser(request);
    if (user == null) return Web.redirect("/");            // who are you?

    int id = Integer.parseInt(request.query.getOrDefault("id", "0"));
    Invoice invoice = invoices.get(id);
    if (invoice == null) return Web.page(404, "Invoice not found", "");   // does it exist?

                                                           // is it yours?  ◄── missing

    return Web.page("Invoice " + invoice.id(), …);
}
```

| Piece | What it is |
|---|---|
| `user` | the name of who is asking, such as `"mia"` |
| `invoice.owner()` | the name of the owner of the invoice |
| `Web.page(404, "title", "text")` | a response: status code, title and text of the page |

## Write the line

Open the file in the tab **root@target**:

```
root@target:~# nano /srv/site/App.java
```

You know `nano` from **Make the Shell Work for You**. One more key: **Control+W** searches for a text. On Windows and Linux press **F6** instead, because there Control+W closes the page. Search for `Reply invoice(`, press Enter and move with the arrows, because the mouse does not work there. Write your line, save with Control+O and Enter, and leave with Control+X.

Then compile the shop and start it again:

```
root@target:~# restart-site
```

If your code does not compile, it shows you the error and leaves the shop as it was.

A restart also forgets who had logged in. If you want to repeat your attack, **log in again first**. Without that, you will see nothing, and it does not mean that the hole is closed.

[[fix]]

> **Would random numbers have been enough?** If the invoices had long random numbers instead of 1003, 1004, 1005…, guessing them would be very hard. It helps, but it is the same as the hidden port: whoever gets the number goes in. The check is the real fix.

> **The same question with files.** Some pages take the name of a file from the address, such as `/download?file=bill.pdf`. In a path, `..` means *the folder above*. So `file=../../etc/passwd` can walk out of the folder and bring a file of the system. This is **path traversal**. To delete `../` from the text is not enough: from `....//`, one `../` is left. The good repair is a list: the server knows which files belong to this person, and accepts **only** those names.

## Was anybody here before you?

You have closed the hole. A good defender now asks: *did somebody use it?*

The shop writes one line for each request. Look at the first ones of last night:

```
root@target:~# head -3 /var/log/site/last-night.log
```

This is one of them, in pieces:

```
2026-12-23T18:02:11Z  10.20.0.27  mia  GET  /invoice?id=1003  200
└────────1─────────┘  └───2────┘  └3┘  └4┘  └──────5───────┘  └6┘
        when             address  user        page          result
```

In the file there is only one space between the fields, so `cut` can choose them:

```
cut  -d' '  -f3,5  file
      │       └─ keep fields 3 and 5
      └───────── the fields are separated by a space
```

You know `sort` and `uniq -c`. There is one more option: `sort -u` (*unique*) sorts and removes the repeated lines. It is useful when the same thing, done seventy times, should count only once.

[[thief]]

## An alarm for the next time

Nothing in those lines is an error. Every answer was `200 OK`. The attack is only visible when you compare **what each person does** with what is normal. That is a large part of the job in defence.

[[alarm]]

## What you can do now

You have done a complete security job: you found a flaw, proved it, explained the cause, repaired it without breaking the shop, and found who had used it before.

This one deserves a good note in your notebook. Write your five lines as if they were for somebody who has never seen the shop: they can be the first page of your portfolio.

Now go on with **Python for Java Developers**. The next room of this kind is **Hash Day**, and it uses Python and hashes.
