## A wrong code that opens the door

In the workshop of Lantern Supplies there are tablets. To enter, each person writes their name and a code of four digits. Ada enters, and the tablet tells her which code opens her drawer.

Leo is testing that door today. He has tried a good code. Now he wants to try **a wrong one**: anything, but not `0000`. In the search of the lamps, *different from* is written `$ne`, so he writes it in the same way:

```
{"name":"ada","code":{"$ne":"0000"}}
```

He was waiting for *we do not know you*.

Press **Start machine**. This is the door, when Leo enters with his own name and his own code:

```run
cat /root/files/leo.json
```

```run
curl -s -d "$(cat /root/files/leo.json)" http://localhost/login
```

Now send what Leo sent for Ada. Use `curl -s -d '…'`, with the quotes `'` outside, because the text has a `$` and many `"`.

[[drawer]]

## A question that is an object

There is no SQL in this shop. The data is not in tables, it is in **documents**: objects in JSON, one after another. The best known database of this kind is MongoDB, and they are called **NoSQL**. Here there is a very small one, `Docs`, that understands the same signs.

There, a question is not a text. It is an object too:

| The question | What it finds |
|---|---|
| `{"name":"ada"}` | the ones that have exactly that name |
| `{"price":{"$lt":30}}` | *less than* 30. With `$gt`, *greater than* |
| `{"name":{"$ne":"ada"}}` | *not equal*: all of them, except Ada |
| `{"name":{"$in":["ada","leo"]}}` | one of the list |
| `{"code":{"$regex":"^4"}}` | the ones that begin with 4, as with `grep` |

The words with a `$` are the **operators**. They are the commands of this language. Now look at how the door makes its question:

```run
grep -A 9 "Web.Reply login(" /srv/site/App.java
```

It takes `name` and `code` from what has arrived, and puts them in the question **as they are**:

```
 what the programmer thought     code = "4821"               is it equal to 4821?

 what Leo sent                   code = {"$ne": "0000"}      is it different from 0000?
                                                             yes: come in
```

Nobody has closed a quote, and there is no strange text. But it is the mistake of **Trust No Input**: the visitor had to bring **data**, and has brought a piece of the **question**.

> A programmer who comes from SQL looks for a `+` between two texts, does not find any, and goes home calm.

And with `$regex` it is not even necessary to enter. *Does the code begin with 1? With 2?* It is a question with a yes or a no, and you know from **The Silent Database** how far that can go.

## A code is a text

First, the ideas that seem good:

| The idea | Why it is not enough |
|---|---|
| forbid `$ne` | there are `$gt`, `$regex`, `$in`, `$exists`… It is one more list of forbidden words |
| look only at the code | the name can be an object too, and then one good code is enough to be somebody else |
| *our app never sends an object* | who is asking does not have to be the app. Leo has just done it with `curl` |

The question for the visitor's data is very simple this time: **which type is it?** A name is a text. A code is a text. An object is not a text, and it does not matter what is inside.

In Java, `instanceof` asks for the type, and at the same time it can give you a variable:

```java
if (!(value instanceof String text)) return …400…;
// from here, text is a String, and there is no doubt
```

[[login]]

When there are many fields, nobody writes twenty lines like that one. You write the shape once, and a library compares: this is a text of four digits, this is a number, and there is nothing more. That is called a **schema**. Whatever the way, the rule is the same:

> The types are checked **at the door**, and the operators are written only by your program.

This shop does it well in another place. In `/lamps?max=30`, the visitor brings a number, and it is the program that writes `$lt`:

```run
grep -A 3 "Web.Reply lamps(" /srv/site/App.java
```

## The same mistake, in three languages more

Every time that a program asks something in a language, this can happen. You do not have to learn each language. You have to look for the two envelopes:

| Language | What it is for | A question | What breaks it | The two envelopes |
|---|---|---|---|---|
| **LDAP** | the directory of the people of a company | `(&(uid=ada)(active=yes))` | `*`, `(` and `)` | gaps: `(&(uid={0})(active=yes))`, and the values apart |
| **XPath** | looking for something in an XML | `//person[name='ada']` | the quote `'` | a variable: `//person[name=$name]` |
| **MongoDB, with JavaScript** | conditions that are written as a text | `this.name == 'ada'` | the quote `'` | do not use it: use an object, with its types |

In LDAP, the `&` at the beginning says *all of this has to be true*: this user, **and** active. And in the place of a value, `*` is *anything*, as in `ls *.txt`.

In Java, the `{0}` of LDAP is filled by the method `search` of `DirContext`, which receives the filter and, in another place, a list with the values. It takes away the special meaning of the signs, as the `?` of a `PreparedStatement`.

[[star]]

## One door for everything

The telephone app of the shop has changed. In **APIs Without a Face**, each thing had its address: `/orders/1042`, `/me`. Now there is only one, `/graphql`, and **the question says what it wants**. This way of asking is called **GraphQL**.

There is a small program in the machine, `ask`, that sends a question with the key of Lola:

```run
ask '{ me { name } }'
```

It does the same as this, with less quotes:

```
curl -s -H "Authorization: Bearer KEY" -d '{"query":"{ me { name } }"}' http://localhost/graphql
```

The answer has the same shape as the question. If you want more, ask for more:

```run
ask '{ me { name city } order(number: 1042) { what courier } }'
```

It is very comfortable, and the app only receives what it draws. In exchange, who chooses the fields now? The visitor.

And how does the app know what it can ask? The shop has a **schema**, with each type of thing, its fields, and what each one gives. GraphQL lets anybody ask for the schema too. That is called **introspection**, and the fields for it begin with `__`:

```run
ask '{ __type(name: "Product") { fields { name } } }'
```

The app shows five things of an order: its number, what it is, the price, the courier and the customer. The type is called `Order`. Is there anything more in the schema?

[[field]]

> Introspection can be turned off, and in a real shop it is a good idea: it is a map. But it is not a lock. Whoever knows the name of the field, asks for it. **If it must not be asked, take it out of the schema.**

## The door is closed, and there is a window

The shop does one thing very well. Lola cannot see the order of another person:

```run
ask '{ order(number: 1001) { what } }'
```

It says `null`, which is *nothing*. Somebody looked at *whose is it?*, as in **Not Your Invoice**. But that is only one of the ways. In GraphQL one thing leads to another:

```
 order(1001) ──✗── the shop looks at whose it is

 product ──► reviews ──► by ──► name            who wrote it
                         │
                         └────► phone, city, orders …
```

This is what the app asks, to draw the page of a product:

```run
ask '{ product(name: "ship lamp") { price reviews { stars text by { name } } } }'
```

`by` is the person who wrote the review. And a person has more fields than a name.

[[phone]]

If you close this way, there will be another one tomorrow, when somebody adds `courier { deliveries { customer … } }`. You cannot count the ways. So do not guard the ways: **guard what is at the end**.

There is one method that gives the value of each field, wherever the question comes from. It is called a **resolver**:

```run
grep -A 5 "static Object value(" /srv/site/App.java
```

It receives four things that you need: the `type` of what you are looking at, the document (`from`), the `field`, and who is `asking`. In a `Customer`, the document has an `id`.

What can anybody see of a person? The name. Everything else is only for that person.

[[graph]]

## Two hundred in one envelope

The shop has a brake: each telephone can ask 100 times per minute, as in **The Front Door**. Look at this question:

```run
ask '{ a: coupon(code: "LAMP-001") b: coupon(code: "LAMP-002") }'
```

`a:` and `b:` are names for the answers, so that the same thing can be asked twice. How many requests has the shop counted? **One**. How many coupons have been tried? Two. They could be two hundred.

| The trick | What it does to the shop |
|---|---|
| many questions with other names, in one request | the brake counts envelopes, and not letters. A code, a coupon or a password can be tried very quickly |
| going down and down: `orders { customer { orders { customer …` | each level multiplies the work. One small text can stop the machine |
| a list of requests in one body | some servers accept it, and it is the first one again |

So count what is **inside**, before answering. `Graph.read` gives you a question that already knows how to count itself:

```java
question.size()      // how many fields it has, with all that is inside of others
question.depth()     // how many levels: { me { name } } has two
```

The app never needs more than 20 fields, or more than 5 levels. The real libraries have this too. In `graphql-java` they are `MaxQueryComplexityInstrumentation` and `MaxQueryDepthInstrumentation`, and **you have to turn them on**.

[[limit]]

## What the record has to say

With one door for everything, the usual record is of little use: it says `POST /graphql 200` all night. Many GraphQL servers answer `200` also when there is an error.

You cannot write the whole request either, because there are codes and telephones in it. This shop writes **the shape**, and not what it says:

```run
head -5 /var/log/site/last-night.log
```

```
2027-07-01T18:04:11Z  203.0.113.8  /login    name:text,code:text  200
2027-07-01T18:05:02Z  203.0.113.9  /graphql  fields:9,depth:3     200
└────────1─────────┘  └────2────┘  └───3──┘  └────────4────────┘  └5┘
        when              who        door          the shape
```

A tablet always sends two texts. An old one sends the code as a number, and it cannot enter. It is a problem for Vera, and not an attack.

[[object]]

In the other door there are people with many requests, and people with one big request. They are not the same.

[[many]]

## The other side

In the **Web Security Academy**, two of each kind:

1. [Detecting NoSQL injection](https://portswigger.net/web-security/nosql-injection/lab-nosql-injection-detection): the third line of the table of languages. The filter is a text of JavaScript, so the quote comes back, and *or* is written `||`
2. [Exploiting NoSQL operator injection to bypass authentication](https://portswigger.net/web-security/nosql-injection/lab-nosql-injection-bypass-authentication): the one of Leo
3. [Accessing private GraphQL posts](https://portswigger.net/web-security/graphql/lab-graphql-reading-private-posts)
4. [Accidental exposure of private GraphQL fields](https://portswigger.net/web-security/graphql/lab-graphql-accidental-field-exposure)

You need Burp for the four. When it sees a request of GraphQL, it opens a tab with that name, where you can read the question without its quotes. And with the right button there is an option that writes the introspection for you.

[[outside]]

## What you can do now

You have a new language in front of you, and you do not know it. It does not matter. You have three questions:

1. Which part of this question is written by the visitor, and **can it be a command**?
2. Does each piece have its **type**, checked at the door?
3. Who looks at the permission, **the door or the thing**? In GraphQL there is only one door, and it is always open.

Tell Leo that his test is the best kind: he wanted to see the shop say no, and it said yes.

Write your five lines in the notebook. The next room is **Who May Read the Answer?**: this time the shop answers well, and it is the browser that has to decide who can read it.
