## It only says yes or no

After **Trust No Input**, the shop has repaired its search. In the meeting, somebody remembers another page:

> *And* `/stock?item=12`*? It also joins the text of the visitor to the SQL. But that one is not urgent. It never shows any data, and it never shows an error. It only says "yes, we have it" or "not today". What could anybody take out of there?*

It is a very good question. In this room there is no website to repair. You are going to read the records of one night, and you will answer it with proof.

## A game

Play this with somebody, or alone with a piece of paper:

> *Think of a letter from A to Z. I can only ask you questions with the answer yes or no. How many do I need?*

If you ask *is it A? is it B?*, perhaps twenty-six. But nobody plays like that. You ask *is it after M?*, and with one single answer you throw away half of the letters:

```
 64 possible letters
   32 ┤  is it in the second half?      yes
   16 ┤  and in the second half of it?  no
    8 ┤  …
```

[[halves]]

So *yes or no* is not a small thing. It is a letter every few questions. And a page of the internet can answer thousands of questions in one night, and it never gets tired.

This is called **blind** SQL injection. *Blind*, because whoever asks does not see the data. They only see how the page reacts.

## Four ways to talk

When a text of the visitor gets into the SQL, the page can let the data out in four ways. The first two you know already:

| The page | What the visitor sees | How much comes out with each request |
|---|---|---|
| shows a list | the data, in the page | everything at once |
| shows the error of the database | the data, inside of the error | one value |
| only changes, *yes* or *no* | which one of the two pages comes | one half of a letter |
| always says the same | **how long it takes** | one half of a letter, slowly |

The last one looks impossible. But SQL can also say *if this is true, wait three seconds*. Then the page says *thank you*, as always. And the clock has spoken.

## The night

Press **Start machine**:

```run
cd ~/night
head -3 stock.log
```

There are five pieces, separated by `|`:

```
2027-04-27T20:26:26Z | 198.51.100.146 | 22   | no     | 36
└───────when───────┘   └────from────┘   item   answer   milliseconds
```

A customer asks for a number. Nobody needs to write a word there. So:

```run
grep AND stock.log | head -5
```

The real SQL is longer. In this file it has been shortened, so that you can read it well. *Letter 1 of code > 63* asks if the number of that letter is greater than 63. You know those numbers from **Python for Java Developers**: `chr(70)` is `F`.

Look at the first two lines. `1 = 1` is always true, and `1 = 2` is always false. They do not ask for anything. They are to find out **if the page can be asked**. The first one said *yes*, the second one said *no*, and at that moment they knew that they could go on.

In the records, that pair is the first alarm of all, and it comes one minute before the damage.

## What do they know now?

It is the question that everybody will ask you in the morning, and you have the answer. The answers of the page are in the records too. So you can play the same game as they did, and arrive at the same end.

Take only the questions about one letter:

```run
grep "letter 1 of" stock.log | cut -d'|' -f3,4
```

Each *yes* says *it is greater than this number*. Each *no* says *it is this number, or a smaller one*. At the end, only one is left: **the smallest number that received a** *no*.

```
 > 63 yes      > 79 no      > 71 yes      > 75 no      > 73 yes      > 74 yes

 63 ───────────71──────73──74──[75]─────────79────────
                                 └─ the smallest "no": chr(75) = K
```

There are eight letters, with six questions each. By hand it is half an hour. In Python, it is this. The piece that is missing is yours:

```python
smallest = {}                                   # place of the letter -> the smallest number with a "no"

for line in open("stock.log"):
    hour, address, item, answer, ms = line.strip().split("|")
    if "letter" in item and answer == "no":
        words = item.split()                    # 12 AND letter 1 of code > 63
        place = int(words[3])
        number = int(words[7])
        # is this number smaller than the one that you have for this place? then keep it

for place in range(1, 9):
    print(chr(smallest[place]), end="")
print()
```

Write it with `nano decode.py`, and run it with `python3 decode.py`.

[[taken]]

## The page that always says thank you

The page of the newsletter has the same mistake inside. It receives an email, and it always answers *Thank you*, also when something goes wrong. And there is another problem: what people write in a form is **not** in the records. There is only this:

```run
head -3 newsletter.log
```

```
2027-04-27T20:03:11Z | 192.0.2.61 | POST | /newsletter | 200 | 21
                                                               └── milliseconds
```

There is no text to look for. Only the clock, in the piece number six.

A page that has to wait for a *yes* leaves a strange drawing: the **same** person receives some answers at once, and others after three seconds, with nothing in the middle. But be careful. That night there was also:

- somebody on a train, with a very bad line, for whom **everything** was slow
- a course of sixty people who signed up from the same office, all of them quick
- five minutes in which the copy of the night was being made, and everybody had to wait

[[clock]]

From this file you cannot find out what they took. It only says **that** they asked. When you do not know it, you have to act as if they had taken everything that this user of the database can read.

## How it is repaired

[[cure]]

[[alarm]]

## The other side

In the **Web Security Academy**, this one is the page of the *yes* and the *no*:

- [Blind SQL injection with conditional responses](https://portswigger.net/web-security/sql-injection/blind/lab-conditional-responses)

It is the first exercise that you will find long. First look for what changes in the page between a *yes* and a *no*. Then the game is the one that you know. Do not do the hundred questions by hand: with **Between Browser and Server** and what you know of Python, you can let the machine ask. If you are stuck for half an hour, read the solution up to the next step, and go on alone.

[[outside]]

## What you can do now

You can answer the question of the meeting: *what could anybody take out of there?* Everything, one half of a letter each time.

You can recognise it in the records, also when there is only a clock. And you can say **exactly** what has been taken when the records allow it, which is what the owner needs to know in the morning.

Write your five lines in the notebook. The next room, **Juice Shop Safari**, has more than a hundred mistakes, and no title that tells you which ones.
