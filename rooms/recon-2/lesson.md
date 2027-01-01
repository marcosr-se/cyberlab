## Who gave them the list?

Last week somebody tried one password, `summer2027`, with the user names of **all** the team of Lantern Supplies. Not with a list of thousands of names. With six, and the six were good.

The director is angry:

> *Who has given them our list?*

Nobody has given it. It is published. In this room you will read your own company as a stranger does, before tonight's update of the website goes out.

You do not touch any machine here, and nobody can notice that you are reading. This is why it is called **passive reconnaissance**: *to look without knocking*. To open the website of the company, even one public file, is already **active**: the visit stays in its records.

Press **Start machine**. You have a folder with everything:

```run
cd ~/company
ls . website
```

| | |
|---|---|
| `website/` | what will be published tonight |
| `certificates.txt` | what a public list on the internet says about the company |
| `inventory.txt` | the machines that the company believes that it has |
| `advert.txt` | an advertisement for a job, also for tonight |

> **One rule, before you start.** Lantern Supplies does not exist, and you can look at everything. In real life, do this only with yourself, or with a company that has asked you in writing, as you learnt in **Rules of Engagement**. To collect the life of a person because it is public is not a game, and in Europe it is against the law.

## A document remembers who made it

A file is more than what you see. Inside there is a small label with other data: who made it, with which program, when. They are the **metadata**, *data about the data*.

A very well-known program reads them all, `exiftool`:

```run
exiftool website/prices.pdf
```

Look at `Author`. It is not the name of a person: it is the name with which that person **logs in**. And `Creator` says the program and its version.

You can ask only for one thing, and for several files:

```run
exiftool -Author website/*.pdf
```

Now open the page of the team:

```run
cat website/team.html
```

There are six names, and what each one does. You know the user name of the one who makes the prices. So you know **how this company makes its user names**, and you have all six.

[[boss]]

## A photo remembers where

A telephone writes even more: the model, the hour, the name of the owner. And if nobody has told it not to, the exact place, with an error of a few metres.

```run
cd website
exiftool compass.jpg
```

For the place, ask for `GPSPosition`. Of the photos that do not have it, you only see the name:

```run
exiftool -GPSPosition *.jpg
```

Read the numbers as an address: the degrees (`deg`) are the country, the minutes (`'`) are the neighbourhood, and the seconds (`"`) are the door. The photos of the shop are at the same door, more or less. In this lab, the two places are in the middle of the sea.

[[home]]

The big social networks take these data out when you upload a photo. Your own website does not, and neither does an email.

## Take it out before it goes out

To write a value, `exiftool` uses `=`. With `-all=` and nothing after it, all the values become empty:

```
exiftool -all= compass.jpg
```

Do it with the six photos. Then look at the folder with `ls`, and remember **Hidden Doors**.

[[photos]]

> **And the two PDF?** Here `exiftool` is not enough: in a PDF it only writes on top, and the old data can be recovered. The right way is to make the PDF again from the original document, with the option that does not save the personal data. Here you do not have the original, so tonight you can only write it down for the person who has it.

## Notes for the people of the house

In HTML, everything between `<!--` and `-->` is a note. The browser does not show it. But it sends it: anybody can press *View page source* and read it.

```run
grep -n -e '<!--' *.html
```

`-e` says *what comes now is the text to look for*. It is useful when the text is strange.

[[pages]]

A sentence such as *call this extension and say that you are from the web company* is worth more than a password. With it, somebody can **ask** for the password.

## What other people say about you

There are things that you do not publish, and that are public too.

Each time that a website asks for a certificate, the one who gives it has to write it down in a **public list** that nobody can delete. It is a good idea: if somebody gets a certificate with your name, you can find out. But the list also has the name of all your machines, also the ones that nobody was going to know.

```run
cd ~/company
head -3 certificates.txt
```

Certificates expire, and a machine that is alive asks for a new one every two months. That is why each name appears several times.

Compare that list with what the company believes that it has. You did the same with files and pages in **Hidden Doors**: a `for`, and a `grep -q … || echo`.

[[unknown]]

You can look at this list for any real website in [crt.sh](https://crt.sh). To read it is not to touch the machine.

Two warnings. A name such as `*.lantern.example` is a **wildcard**: one certificate for all the names of that level. Then the list does not say which machines exist, and you have to look in other places. And a name that you find is a clue, and not a permission. Before you touch it, the owner says if it is theirs and if it is in the scope.

Two more public books, for the exams and for the day when you do it with permission:

- **WHOIS** (and **RDAP**, the modern one): who registered a name, when, and until when. Today the person is almost always hidden, but the dates say a lot. A bank with a name of last Tuesday is not a bank. You can also ask for an **address**: the answer is the organisation that has that block. It is a good check before a test. The name that the DNS gives for an address proves less, because whoever has the block writes what they want.
- **Virtual hosts.** One machine can serve twenty websites, and it chooses by the name that the browser says. So a name that you find in the certificates may be a different website at the same address, even if you only see one by going to its number.

## The job advertisement

```run
cat advert.txt
```

It is a sincere advertisement. Now read it again, as if you were not looking for a job.

[[advert]]

What you read there is a clue about what to look for, and not proof of a flaw: nobody has seen the version or the patches. And the company can still look for people. It asks for general skills in public, and tells the products and versions in the interview.

## What you cannot take back

Tonight's update will go out clean. But `prices.pdf` was already there last year, and there are copies of the web in many places. The six user names are out, and they will be out for ever.

[[names]]

So there are two kinds of things, and it is important not to confuse them:

| It has to be a secret | It is only better not to give it away |
|---|---|
| a password, a key, the code of the alarm | the names of the users, the programs that you use, the names of the machines |
| if it goes out, **change it today** | if it goes out, the locks have to be good without it |

If the safety of something depends on the second column, it was not safe.

## And you?

You have a website too, or you will have one. You have photos in the network, a CV in PDF, a repository in which each commit has your name and your email.

[[outside]]

## What you can do now

You can read a document, a photo, a page and a list of certificates as a stranger does, and you can take out what is not for them.

Do it one time each year with your company, and always just before you publish something. It takes one hour, and it needs no permission from any machine. Only from the owner.

Write your five lines in the notebook. And do not forget the machine that nobody remembers: in **Mapping a Target** you go to see it.
