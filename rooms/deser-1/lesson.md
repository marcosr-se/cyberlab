## It is not Monday

It is Friday, ten in the morning. Omar telephones the shop:

> *In your window it says that there are sales in everything. Is it true? I am going there now.*

It is not true yet. The notice is for Monday. Sara wrote it yesterday and kept it in a file, `monday.sav`. And this morning she made a small mistake: she opened that file in the page of the **customers**, where people open the orders that they keep for another day.

> *But the page told me "That is not an order"! So it did not do anything, did it?*

Press **Start machine** and then **Open the website**. Look at what the window says now. Then do the same as Sara:

```run
curl -s -F "file=@/root/files/monday.sav" http://localhost/open
```

And look at the window again.

[[percent]]

## From an object to a file, and back

In Java you have objects in memory: an order with its lamp, its number and its price. When the program stops, they disappear. To keep one in a file, Java can turn it into a row of bytes, and later build the object again. It is called **serialization**:

```
   Order                writeObject                order.sav                 readObject                Order
 what = lamp        ───────────────────►    ¬í..sr..Order…lamp…    ───────────────────►     what = lamp
 number = 2                                                                                 number = 2
```

A class only has to say `implements Serializable`, and it is done. It is very comfortable, and that is why it is in so many old programs.

Look at these files from outside. You know `file`:

```run
file /root/files/mia.sav /root/files/monday.sav
```

And `cat -v` shows any file, also the ones that are not text. What cannot be written, it writes with signs such as `^@` and `M-`:

```run
cat -v /root/files/monday.sav
```

Between the signs there is a word, `Notice`. The name of the class travels **inside of the file**. So who chooses what is going to be built? Not the program: the file. And the file comes from a visitor.

## Too late

This is how the shop opens it:

```run
grep -A 6 "static Order read(" /srv/site/App.java
```

It looks as if it were well done. It asks *is this an order?*, and if it is not, it stops. But look at **when** it asks:

```
 readObject()                                    instanceof Order ?
 ├─ reads the name: "Notice"                     └─ no  ──►  "That is not an order"
 ├─ builds a Notice
 └─ the Notice does what it does when it is born ──►  it goes to the window
```

Some classes do something when they are built again. This one was written by the people of the shop, with a good reason:

```run
grep -B 1 -A 4 "void readObject(" /usr/local/lib/lab/Notice.java
```

`-B 1` shows one line before too.

[[when]]

Here it is a notice in a window. In a big program there are thousands of classes, because each library brings its own, and nobody knows what all of them do when they are born. There are people who look for the ones that, one behind another, end by starting a program. So this flaw, **insecure deserialization**, has opened many big companies.

## Who may come in

First, two ideas that seem good:

| The idea | Why it is not enough |
|---|---|
| ask `instanceof` | it is what there is now. It arrives late |
| look for the word `Notice` in the file | there are other classes. Today you know one, and tomorrow somebody adds another one |

The question has to be asked **before** building, and it has to be *who may come in*, not *who may not*. Java has a guard for that door. You give it a list, and it looks at each name before it builds anything:

```java
in.setObjectInputFilter(ObjectInputFilter.Config.createFilter("Order;!*"));
```

In the list, `;` separates the names. `Order` may come in. `!*` means *and nobody else*. Without that last part, the guard says *I do not know that one*, and lets it go in.

[[old]]

## Better: nothing to build

The door has a guard now. But why do you need that door?

Think of what you really want to keep: *a lamp, four of them*. It is a text:

```
lamp;4
```

A text does not have classes, and it does not do anything when it is born. **Data that arrives from outside should be only data.** In a real program it would be JSON, and it is the same idea.

And what about the price? The shop knows it already. You saw it in **The Obedient Server**: do not ask for what you know. In the file, any visitor could change it.

Another thing. When the order goes out, the shop has looked at it: a thing that exists, and between 1 and 50. When it comes back, a week later, **it is a stranger again**. You have to look at it another time, as if it were the first one. The best way is one method, that both use.

The old files of the customers have to go on opening, so `read` has two halves: if it is one of the new texts, read it; if not, the old way, with its guard. In Java, `split` cuts a text as in Python:

```java
String[] part = "lamp;4".split(";");      // part[0] is "lamp" and part[1] is "4"
```

[[new]]

> With a date for the end. Write in the calendar: *in six months, take out the old half*. Doors that are kept open "for a time" are the ones that nobody remembers.

## What has come in

The shop keeps the files that people open:

```run
cd /srv/received
ls
```

Do the same as the guard: do not look for the bad ones, look for the ones that are **not** what they should be. You know that `grep -l` writes the names of the files that have a word. With a capital `-L`, the names of the ones that **do not** have it:

```run
grep -L Order *
```

There are two. One is only somebody who is lost.

[[customer]]

[[house]]

[[alarm]]

## The other side

In the **Web Security Academy**, two with the same drawing as this room. They are written in PHP, and there the objects are kept in a text that you can almost read: `s:4:"lamp"` is a text of four letters, `i:4` is the number 4, and `b:0` is *false*.

1. [Modifying serialized objects](https://portswigger.net/web-security/deserialization/exploiting/lab-deserialization-modifying-serialized-objects)
2. [Using application functionality to exploit insecure deserialization](https://portswigger.net/web-security/deserialization/exploiting/lab-deserialization-using-application-functionality-to-exploit-insecure-deserialization)

The object is in the cookie, in base64. Burp opens it for you: select it, and look at the *Inspector*, on the right.

If you change a text for a longer one, change its number of letters too.

[[outside]]

## What you can do now

When you see that a program reads an object from outside, you know the two questions: **who chooses what is built?** and **do I need an object here?** In Java, look for `readObject`. In Python it is called `pickle`, and in PHP `unserialize`.

And tell Sara that it was not her fault. A page that says *I have not done anything* should not have done anything.

Write your five lines in the notebook. The next room is **Tokens and Trust**: something else that the shop gives to a visitor, and that comes back a week later.
