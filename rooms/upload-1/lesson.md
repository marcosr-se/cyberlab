## My compass is a dog

Lantern Supplies has a wall with the photos of its customers. This email is from Ada:

> *On Monday I sent a photo of my compass, and it was on the wall. Today there is a dog in its place. I do not have a dog.*

Press **Start machine** and then **Open the website**. Ada is right, and Omar is very happy with his dog, which is on the wall twice.

Go to the tab **root@target** and look at what the shop has kept. First its list, and then the folder of the photos:

```run
cd /srv/site
cat photos.csv
ls -l uploads
```

There are four customers in the list. Count the files.

[[same]]

## Three things that the visitor chooses

When you send a file with a form, three things arrive at the shop:

```
 Content-Disposition: form-data; name="photo"; filename="photo.png"    ◄── 1. a name
 Content-Type: image/png                                               ◄── 2. a type

 …the bytes of the photo…                                              ◄── 3. what is inside
```

The browser writes the first two, and it is usually honest. But you know from **Between Browser and Server** that anybody can write a request by hand. So the name can be any name, the type can be a lie, and what is inside can be anything.

This is how the shop keeps the photo:

```run
grep -A 8 "Reply addPhoto(" App.java
```

It uses the name of the visitor as the name of the file. Two people chose the same one, and that was all. Nobody attacked anything.

## A file that is a page

What else can come with that name? Send something that is not a photo. In your folder there is a very small page, `hello.html`. The option `-F` of `curl` sends a form with a file, and the `@` means *the file that is called…*:

```run
cat /root/hello.html
curl -F "customer=Tester" -F "photo=@/root/hello.html" http://localhost/photo
```

Now open this address in the browser. Change only the end of the one that you have, after the port:

```
/photo?name=hello.html
```

A visitor has published **a page of their own, in the address of the shop**. If they can write a page, they can put a program in it, and you know from **Someone Else's Script** what it can do there.

And it can be worse. There are servers that work in another way: when somebody asks for a file that ends in `.php`, the server does not send it. PHP is a language for making websites, so the server **runs** the file, and sends what it has written.

[[runs]]

## Repair one: a name of the shop

You saw the best repair in **Reading the Wrong File**: do not accept what you do not need. Does the shop need the name of the visitor for anything? No. It needs *a* name, different for each photo.

You also have seen a way of making one. The reference numbers of the page that fails come from it:

```run
grep -n "UUID" App.java
```

`UUID.randomUUID()` gives a long text that is never repeated, such as `3f2b8c1e-…`. Put an ending after it, and the shop knows from the name what it will give back. This wall is only for PNG, so the ending is always the same.

These ideas seem good and are not:

| The idea | What happens |
|---|---|
| put a number **before** the name of the visitor | the name is still there, with its ending, and with its `../` |
| keep only their ending | `.html` is an ending too |
| a list of forbidden endings | there are hundreds, and each server has its own |

[[names]]

## Repair two: look inside

Now a page of HTML arrives, the shop calls it `3f2b8c1e-….png`, and on the wall there is a broken photo. Nothing runs, but it is still not a photo. How do you know what a file is?

Not by its name. Almost every kind of file **begins** with some fixed bytes. The command `file` knows thousands of them:

```run
cp /root/hello.html /root/holidays.png
file /root/holidays.png /root/pictures/*
```

It has not believed the name. In `App.java`, the eight bytes of a PNG are already written, in `PNG`. In Java, this takes the first eight bytes of something, and compares two lists of bytes:

```java
Arrays.copyOf(data, 8)
Arrays.equals(one, another)
```

There is one more thing to look at: **how much** it weighs. A visitor with a file of 3 GB does not break any rule of names or of kinds, and fills the disk. When it is full, nobody can send photos, and the records cannot be written either.

Say no **before** you keep it.

[[kind]]

> **Is it safe now?** Not completely, with only this. A file can begin with those eight bytes and have other things after them. That is why the name comes first, and why there is a third repair.

## Repair three: do not guess

When the shop gives the photo back, it says what it is: `Content-Type: image/png`. But browsers have wanted to help for many years. If the thing does not look like what the shop says, some of them look inside and **guess**. A file that says that it is a photo, and looks like a page, could become a page again.

There is a header to forbid it. Its value is a joke of programmers, *no sniffing*:

```
X-Content-Type-Options: nosniff
```

You know how to add a header to a reply, from **Someone Else's Script**. This time it goes in the method that gives a photo back.

[[guess]]

## What arrived last night?

Before your repair, 24 files arrived. They are in `/srv/last-night`, and all of them end in `.png`. You do not open files like these to see what they are. You ask `file`, which only reads them:

```run
cd /srv/last-night
file * | head -3
```

A list of 24 lines can be read, but one of 24,000 cannot. It is better to take away what is normal. `grep -v` shows the lines that do **not** have a text.

Not everything that is strange is bad. Think of each one: *what would happen when somebody opens it?*

[[odd]]

[[alarm]]

## The other side

In the **Web Security Academy** there is a shop where you can change the photo of your account. Its server is one of those that run the files that end in `.php`:

- [Remote code execution via web shell upload](https://portswigger.net/web-security/file-upload/lab-file-upload-remote-code-execution-via-web-shell-upload)

They give you a user and a password. The file that you need has only one line, and the solution, at the bottom of the page, has it: you do not have to know PHP. Read it before you use it, and say aloud what it does: it reads one file and writes it in the page.

[[outside]]

## What you can do now

When a website accepts files, you know what to ask about each one:

| The visitor chooses | The shop does |
|---|---|
| the name | gives another one |
| the type | does not read it. It looks at the first bytes |
| how much it weighs | has a limit |
| what is inside | says what it is on the way out, and forbids guessing |

And Ada can send her compass again.

Write your five lines in the notebook. The next room is **Who Are You?**. It needs **Hash Day** too, so do that one first if you have not done it yet.
