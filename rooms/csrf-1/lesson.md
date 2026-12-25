## An order that nobody cancelled

Mia again. She is having a difficult month:

> *I bought a compass, and it says "cancelled". I have not cancelled anything. I have not even opened your email.*

She is telling the truth. This is the email that she received. In the tab **root@target**:

```run
grep "To: mia" /var/log/site/emails.log
```

At the end of each line there is a link, *if you change your mind*. Mia did not press it. But many companies have a program that opens **all the links of the emails** before the person, to see if they are dangerous. It is a good program, and it did its work.

Do what it did. Copy the link of one of the orders of Mia, and open it in the terminal, between quotes:

```
curl "http://localhost/cancel?order=…&key=…"
```

Now press **Open the website**, and log in as `mia`, with `mia123`. Look at her orders.

## To look is not to do

You know from **How the Web Talks** that there are two methods:

```
 GET     give me this page       ──►  to look. You can repeat it a hundred times
 POST    I send you this form    ──►  to do
```

It is a promise, and the whole web counts on it. Browsers open some links before you press them, to be faster. Search engines visit all the links that they find. The programs of the email look at them. All of them only use `GET`, because **a `GET` never changes anything**.

This shop has broken the promise.

[[asks]]

The repair is the one that you see in the good shops. The link opens a page that **asks**, and the button does it:

```
 GET  /cancel?order=1042&key=…   ──►   "Cancel the order 1042?   [ Yes, cancel it ]"
                                                                          │
 POST /cancel      order=1042&key=…    ◄──────────────────────────────────┘
```

A form can carry things that the visitor does not need to see. It is a `hidden` field:

```html
<input type="hidden" name="order" value="1042">
```

*Hidden* means that it is not drawn. It is not secret: whoever looks at the page can see it, and change it. That is why the shop looks for the order and the key again when the `POST` arrives.

[[cancel]]

## A form in another house

So everything important goes in a `POST` now. Is that enough? Think of this page, in **another** website:

```
 ┌─ https://free-things.example ─────────┐
 │                                       │        POST https://lantern.example/address
 │     You have won a lamp!              │  ──►   Cookie: session=5ecb845c…
 │     [ I want it ]                     │        address=Dark alley 1
 │                                       │
 └───────────────────────────────────────┘
```

The button is a form, and its `action` is the address of **your** shop. A form can send to any website: this is how shops send you to the page of the bank.

Now read the line of the cookie. Who has put it there?

[[travels]]

This is **CSRF**, *cross-site request forgery*. Somebody else makes your browser ask for something, and the shop believes that it was you, because the cookie is yours. The attacker does not see the answer, and does not need it. The change is done.

Compare it with **Someone Else's Script**. There, a program was inside the shop. Here nobody has entered anywhere. The request comes from the street, with your key in its pocket.

## What only your page knows

What does the shop have that the other website cannot write? The cookie travels alone, so it proves nothing. You need something that **does not travel alone**: a long number, which the shop writes in its own form, and which comes back with it.

```
 the page of the shop                             the form of somebody else

 <input type="hidden"                             address=Dark alley 1
        name="token" value="81d0…">               token=?     ◄── they cannot read your page

        the shop compares it with the one of this session
```

It is called a **CSRF token**. In this program each session has one already. It is in `session.token()`, and nobody uses it:

```run
grep -n "token" /srv/site/App.java
```

You need two things: to write it in the form of `account`, and to compare it in `changeAddress`. Without the second one, the first one is only decoration.

[[token]]

> The tools that people use to make big websites, such as Spring in Java, do this alone. When you read a program that uses them, look for the line that **switches it off**. It is usually there because one day something did not work.

## The cookie can also stay at home

There is a second wall, and it is only one word. When the shop gives the cookie, it can say when it may travel:

| | With a link of another website | With a form of another website |
|---|---|---|
| `SameSite=None` | travels | travels |
| `SameSite=Lax` | travels | **stays at home** |
| `SameSite=Strict` | stays at home | stays at home |

With `Strict`, if somebody sends you a link of the shop, you arrive without your session, and it is strange for the customer. So almost everybody uses `Lax`.

Look at the third column again. With `Lax`, a **link** still travels with the cookie. If the shop did important things with a `GET`, this wall would not stop them. The promise of the beginning holds everything else.

[[cookie]]

If a browser is told nothing, some of them already do almost the same as `Lax`, and others do not. Do not leave it to them.

## Where did the form come from?

With each `POST`, the browser says in a header where the form was: it is called `Origin`. The page cannot change it. The shop wrote it down last night, before your repair:

```run
head -3 /var/log/site/changes.log
```

```
2027-03-16T18:00:11Z  198.51.100.131  vera  POST /login  https://lantern.example  302
                                                         └──────────┬──────────┘
                                                           where the form was
```

The shop has its own website, another one for telephones, and it works with `quaypay`, which brings back the people who have paid. Look for somebody else.

[[website]]

[[alarm]]

## The other side

In the **Web Security Academy**, this time you have to write a page of your own:

- [CSRF vulnerability with no defenses](https://portswigger.net/web-security/csrf/lab-no-defenses)

They give you an account, and also **a second website**, the *exploit server*, where you can write your page. The page is a form like the one of the drawing, with its fields already filled in, that sends itself. The solution at the bottom of the exercise has the piece that sends it. Try it first with your own account.

[[outside]]

## What you can do now

You know three questions for anything that a website *does*:

1. Does it happen with a `GET`? Then somebody will do it without wanting to.
2. Does the form bring something that only **our** page knows?
3. Does the cookie stay at home when the form is of somebody else?

And Mia will receive her compass.

Write your five lines in the notebook. The next room is **Hidden Doors**. There is no form in it, no session and no program. Only a folder.
