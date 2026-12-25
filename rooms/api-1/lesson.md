## My son says

Lola has the app of Lantern Supplies in her telephone. She writes:

> *The app shows me my lamp, and that Dario is bringing it. But my son studies computers, and he says that it tells him more things. He says that the lamp costs you much less than I have paid. And he has the telephone of Dario! I do not know if you want that.*

She is right, and she has not broken anything. An app does not have pages. It asks for **data**, and it draws them:

```
 the app  ── "the order 1042, please" ──►  the shop
          ◄── {"number":"1042", …} ─────   the shop

 ┌────────────────────┐
 │  Ship lamp   35 €  │   it draws what it wants
 │  Dario brings it   │   from what it has received
 └────────────────────┘
```

The part of the shop that answers with data is called an **API**. It has addresses and status codes, like the pages, and it speaks JSON. There is nothing to click, and people forget that anybody can ask.

Press **Start machine**. This API has a small guide:

```run
curl -s http://localhost/api
```

There are three things that you have not used yet:

| | |
|---|---|
| `PATCH` | another verb, as `GET` and `POST`. It means *change a piece of this* |
| `Authorization: Bearer KEY` | a header. The app sends its key in it, and not in a cookie. *Bearer* is *whoever brings it* |
| `/orders/NUMBER` | the number is a piece of the address, without `?` |

With `curl`, `-H` adds a header. The key of Lola is in a file, so you can ask the same as her telephone:

```run
curl -s -H "Authorization: Bearer $(cat /root/files/lola.key)" http://localhost/api/v2/orders/1042
```

[[cost]]

[[draw]]

## Only what it shows

Look at how the shop makes the answer:

```run
grep -A 6 "Web.Reply order(" /srv/site/App.java
```

It does the difficult part well: it looks at who is asking, and if the order is theirs. You learnt it in **Not Your Invoice**. And then it sends **the whole row** of the table.

It is comfortable, and it works. But the row is for the shop, and the answer is for the street.

| The idea | Why it is not enough |
|---|---|
| that the app does not draw it | it has already arrived at the telephone |
| take out `cost` and `phone` | tomorrow somebody adds a column with notes about the customers. Nobody remembers this method |
| **put in, one by one, what the app needs** | what is new does not go out until somebody decides it |

The app needs five things: `number`, `what`, `price`, `status` and `courier`.

An answer is a `Map`, with a name and a value for each thing. `Json.write` turns it into text:

```java
Map<String, String> answer = new LinkedHashMap<>();
answer.put("number", order.get("number"));
```

[[fields]]

## Only what may change

When Lola moves to another city, the app sends only that piece. `-X` chooses the verb:

```run
curl -s -X PATCH -H "Authorization: Bearer $(cat /root/files/lola.key)" -d '{"city":"Lugo"}' http://localhost/api/v2/me
```

Read the answer slowly. There is something in it that nobody has asked about: `discount`.

And this is what the shop does with what arrives:

```run
grep -A 8 "Web.Reply changeMe(" /srv/site/App.java
```

`putAll` puts in the row **everything** that has come. The app sends only the name and the city, because its screen has only two boxes. But the one who is asking does not have to be the app.

It is called **mass assignment**, and it is the last problem looking the other way: there, everything went out, and here, everything comes in. Many tools do it by themselves, because it saves writing.

The shop writes down what the app asks for, and also the names of what it changes:

```run
head -4 /var/log/site/calls.log
```

```
19:03:06  omar   PATCH  /api/v2/me  city,name  200
└──┬───┘  └┬─┘   └─┬─┘  └───┬────┘  └───┬───┘  └┬┘
  when   customer  verb   address    what they  status
                                      changed
```

[[gift]]

[[believe]]

## The door of 2024

In the guide of the API, all the addresses have a `v2`. When something changes in an API, the old telephones go on asking in the old way. So a new version is made, and the old one stays *for a time*.

It is not in the guide. Is it in the shop?

```run
grep -n "v1" /srv/site/App.java
```

```run
grep -A 5 "Web.Reply oldOrder(" /srv/site/App.java
```

Compare it with `order`. In 2025 somebody found that any customer could see the orders of the others. They repaired it, and they did it well. In one of the two doors.

[[walker]]

[[seen]]

## Can we close it?

The easiest thing would be to take that line out. Before that, ask a question that few people ask: *who is using it?*

[[old]]

They are not doing anything wrong. They have an old telephone, or they have never updated the app. If you close the door today, their app stops working and they do not know why.

So, until they change, the old door has **the same rules** as the new one. And how do you make two methods have always the same rules? Making them **one**.

[[door]]

> And write the end in the calendar, and tell them: *from the first of March, this app will ask you to update it*. An API needs a list, with each address, its version, who uses it and until when. What is not in the list does not get repaired.

## A bell for tomorrow

An API is made to be asked by machines, so many requests per minute are normal. A person who opens the app sees one order, or three. Somebody who walks through the numbers sees fifty.

In **The Front Door** you saw what to say to somebody who asks too much: `429`. Here it also works, with the key of the customer and not with the address.

[[alarm]]

## The other side

In the **Web Security Academy**, two that are the drawing of this room:

1. [Finding and exploiting an unused API endpoint](https://portswigger.net/web-security/api-testing/lab-exploiting-unused-api-endpoint)
2. [Exploiting a mass assignment vulnerability](https://portswigger.net/web-security/api-testing/lab-exploiting-mass-assignment-vulnerability)

*Endpoint* is how each address of an API is called. For the two you need Burp, and to look calmly at the answers. Try to change the verb of a request, and read what the shop says when you use one that it does not like.

[[outside]]

## What you can do now

In front of an API, four questions:

1. Does it send more than what is shown?
2. Does it keep more than what may be changed?
3. Is there an older door, and does it have the same rules?
4. Does each address look at **who** is asking and **whose** it is?

And answer Lola: her son is right, he has done very well in telling you, and Dario will have a telephone of the company.

Write your five lines in the notebook. The next room is **Reading Code for Trouble**. You have met many flaws, one by one. Now you will look for them all together, and nothing will be running.
