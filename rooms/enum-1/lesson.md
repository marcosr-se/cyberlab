## Is this on purpose?

A customer telephones Lantern Supplies:

> *I was looking at the photo of a lamp. I wanted to see more, so I took away the end of the address, and I only left* `/photos`*. I have a list of all your files. Is this on purpose?*

Press **Start machine** and then **Open the website**. It is a small website, with four pages. Walk around it for a minute. Then do what the customer did: write `/photos` at the end of the address.

Now try with `/staff`, and then with `/staff/orders.html`.

No page of the shop has a link to that. You have just read the orders of real people.

When a server shows the list of a folder, it is called **directory listing**. Many servers write *Index of* as the title of that page, so a search engine can find it.

## A link is not a door

This website has no program behind. It gives the files of a folder, and nothing else:

```
 the folder, in the machine              the address, in the street

 public/index.html                       /
 public/lamps.html                       /lamps.html
 public/photos/lamp.png                  /photos/lamp.png
 public/staff/orders.html                /staff/orders.html      ◄── nobody links to it
 public/index.html.old                   /index.html.old         ◄── and here either
```

People think: *I have not put any link, so nobody can see it*. But a link only says where a door **is**. It does not close anything. Everything that is in that folder has an address, and whoever writes the address goes in.

And how do things arrive there? Nobody does it with a bad intention:

| What | How it happens |
|---|---|
| `index.html.old`, `lamps.html~` | somebody makes a copy before a change, or the editor makes it alone |
| `notes.txt`, `customers.csv` | *I will leave it here for five minutes* |
| `test.html` | it was for one afternoon, in 2024 |
| `.git` | the folder where programmers keep all the history of a project. It is hidden, so nobody sees it when they copy the website |

## Look for them before somebody else does

You have an advantage over any stranger: you are inside. You can ask for **all** the files, and then look for the ones that no page uses.

Go to the tab **root@target**. This gives you all of them, also the hidden ones:

```run
cd /srv/site/public
find . -type f | cut -d/ -f2-
```

`-type f` means *only files, not folders*. All the names began with `./`, and `cut` has kept from the second piece to the end: that is the `2-`.

Now, is a file used? If a page uses it, its address is written in some page, between quotes. `grep -r` looks in all the files of a folder, and with `-q` it does not write anything: it only says yes or no.

```run
grep -rq '"/lamps.html"' . && echo "somebody uses it"
grep -rq '"/index.html.old"' . || echo "nobody uses it"
```

You know `for` from **Make the Shell Work for You**. Join the two pieces, and the machine will do it for each file.

Two names in your list are not a mistake. `index.html` is the front page, and its address is only `/`. The other one is `robots.txt`, and now you will see what it is.

[[orphans]]

## The list of what nobody should look at

Read it, from the website or from here:

```run
cat robots.txt
```

It is a message for the **search engines**: *please, do not visit these places*. Every website can have one, always with this name and always in this place. The good search engines obey it.

[[lock]]

## Take out what is not public

Now clean. Make a folder outside of `public`, for example `/srv/not-public`, and move there everything that no page uses. Do not delete anything: perhaps somebody needs it, and you do not know yet.

```
mkdir /srv/not-public
mv index.html.old /srv/not-public
```

When you finish, look again at `robots.txt`. If there is no `staff`, there is no reason to talk about it.

[[clean]]

> In a real shop there is one more step. The orders, the customers and the address of the `.git`, which has a password inside, have been in the street for months. You have to act **as if somebody had read them**: change the password, and tell the person who decides about the data of the customers.

## Tomorrow it will happen again

You have cleaned the folder today. On Friday somebody will make a copy of a page, in a hurry. So the program also has to know what it may give. Look at it:

```run
grep -A 11 "Reply file(" ../App.java
```

It gives any file that exists, and if you ask for a folder, it shows what is inside.

You already know how to think about this, from **Trust No Input**. There are two lists that you could write:

| | |
|---|---|
| what is forbidden | `.old`, `.bak`, `~`, `.sql`, `.zip`, `.csv`… and the next one, that you have not thought of |
| what is allowed | pages, photos in PNG and texts: `.html`, `.png`, `.txt` |

There are two more things to close: the list of the folders, and any name that begins with a dot, in any part of the address, such as `/.git/config`.

[[door]]

## What the street does

A stranger cannot use `find` in your machine. But they can knock on doors. People always choose the same names, so there are lists with thousands of them, and programs that try them all in some minutes, such as `gobuster` or `ffuf`. For each name they look only at the number of the answer:

```run
curl -s -o /dev/null -w "%{http_code}\n" http://localhost/lamps.html
curl -s -o /dev/null -w "%{http_code}\n" http://localhost/backup.zip
```

`-o /dev/null` throws the page away, and `-w` writes what you ask for, here the status code.

| Code | What it tells a stranger |
|---|---|
| `200` | it is there, and you can read it. Look at these first, and at `.git` before any other |
| `301`, `302` | go to another address |
| `403` | the server understood, and says no. Probably there is something |
| `404` | nothing here, or the server does not want to say |

You can do it too, against your own website, before somebody else does.

In the records it has a very clear shape. A person asks for things that exist, and almost everything is `200`. Somebody with a list asks for things that **do not** exist. But be careful with a number alone: many `404` can also be the same broken photo, asked again and again.

```run
grep ' 404$' /var/log/site/last-night.log | cut -d' ' -f2 | sort | uniq -c | sort -nr | head -3
```

This was last night, before you cleaned. Find the person with the list, and then look at the only thing that matters: which doors were open.

[[found]]

[[alarm]]

## The other side

In the **Web Security Academy**, these two begin in the same place, in the file that you now know:

1. [Unprotected admin functionality](https://portswigger.net/web-security/access-control/lab-unprotected-admin-functionality)
2. [Source code disclosure via backup files](https://portswigger.net/web-security/information-disclosure/exploiting/lab-infoleak-via-backup-files)

You do not need any program for them: only the browser, and the idea of this room.

[[outside]]

## What you can do now

You can make the list of everything that a website shows without knowing it, and you can close it in two ways: take out what is not public, and give only what is allowed.

And you know the sentence that is worth more than all the rest: **a secret address is not a lock**.

Write your five lines in the notebook. The next room is **The Front Door**. After so many windows, somebody tries the simplest thing: to guess the key.
