## Today nobody tells you what to do

Until now, each room had one mistake, and the title told you which one. A real website does not have a title. It has a hundred pages, and perhaps three mistakes, and nobody knows where.

This room is for learning to work like that. There is almost nothing new in it: you have everything that you need.

You are going to a very famous shop. The **OWASP Juice Shop** is made by volunteers from all over the world, and it is broken **on purpose**, in more than a hundred places. Companies and universities use it to practise.

> **The permission.** This copy is yours, it is in your computer, and nobody else can reach it. You can do anything to it. The same things, in any other shop, are a crime. You know it from **Rules of Engagement**.

Press **Start machine**. The first time it takes some minutes, because it has to download the shop. Then press **Open the website**.

## First, be a customer

The most common mistake of a beginner is to begin by attacking. You cannot see what is strange if you do not know what is normal.

Use the browser of **Burp**, as in **Between Browser and Server**, so that everything is written down in its history. For fifteen minutes, only buy: make an account, look for a juice, put it in the basket, write a review, send a complaint, change your password.

While you do it, fill in this table in your notebook. This is what professionals do too:

| Where does the shop receive something? | What does it receive? | Who should be able to? |
|---|---|---|
| the search | a text, and it comes back in the page | anybody |
| the basket | the number of a basket | only its owner |
| the login | … | … |

Each line is a place where somebody has had to remember a rule. Your work is to find out where they forgot it.

## A page without a link

The shop has a list of all its challenges, the **Score Board**. But no menu goes there. Finding it is the first challenge.

You know from **Hidden Doors** that a page without a link is still a page. And this shop has a detail: it is **one** single program, and the browser downloads it whole at the beginning. All the addresses of the shop are inside of it, also the ones that are not in the menu.

In your browser, open the tools for developers: F12, or on a Mac Option+Command+I. In the tab *Sources* (or *Debugger*) are the files. Look for the word `path` in the one that is called `main`. Or think how you would name a page like that.

[[board]]

## Choose well

In the Score Board, choose the difficulty with one and two stars. Each challenge has a category, and you have been in their rooms:

| The category there | Your rooms |
|---|---|
| Broken Access Control | **Not Your Invoice** |
| Injection | **Trust No Input** |
| XSS | **Someone Else's Script** |
| Broken Authentication | **Who Are You?**, **The Front Door** |
| Sensitive Data Exposure | **Hidden Doors**, **What You Leave Behind** |
| Improper Input Validation | what the browser does not let you send, and Burp does |

Some challenges need things that this machine does not have, such as the chat robot, or the ones of *Web3*. Leave those.

And this is how you work when nobody guides you:

```
      ┌──► 1. choose ONE line of your table
      │    2. write what rule should be there
      │    3. try to break only that rule, with one small change
      │    4. write what happened, also if it was nothing
      └────┘
```

Two rules for your time, which are worth a lot in an exam:

- **Twenty minutes without anything new**: write down where you are, and change to another line.
- **You come back, and still nothing**: open the hint of the Score Board. Asking for a hint is not losing. Being stuck for three hours without learning anything is.

[[six]]

> If the machine restarts, do not worry: the shop keeps your progress in your browser.

## Look at the line that failed

You know how to enter. The people who will pay you want to know how to **repair**. In the Score Board, some of the challenges that you have solved have a new button now, with the symbols `<>`. It opens the real code of the shop, with two questions:

1. *Find It*: in which lines is the mistake?
2. *Fix It*: which one of these repairs is the good one?

The second one is the interesting one, because the bad repairs look good.

[[code]]

## Look at yourself

Now go to the other side. The shop keeps a record of each request. Go to **root@target**:

```run
cd /srv/juice/logs
ls
tail -3 access.log*
```

It is the usual format of the web servers: the address, the hour, the request, the status code, the size, from which page it came, and with which browser.

You know exactly what you have done this afternoon. Look for yourself:

[[trace]]

## Write it down

Of everything that you have found, choose the most serious thing. It does not have to be the one with the most stars.

[[finding]]

## What you can do now

You have entered a website that nobody had explained to you, with your own table, and you have known when to change and when to ask.

There are still about a hundred challenges in the shop. Come back when you finish each stage: the ones that today look impossible will have the title of a room.

Write your five lines in the notebook. This time, add one more: **in what did you lose the most time?** The answer to that one is what you should practise. When you are ready, the exam of this stage is **Gate 2: Harbor**.
