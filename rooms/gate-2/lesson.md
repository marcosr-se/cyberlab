## The exam of the first attacks

There is no lesson. There is a website that opens on Monday, and you are the last person who looks at it.

**The rules:**

- Your notebook, the list of commands and the earlier rooms are allowed.
- The first hint only says which rooms to look at.
- After 20 minutes without moving forward, open another hint. If you need several solutions, it is not a failure: it tells you which room to repeat.
- It takes about three hours. You can do it in two days. If you stop the machine, copy your `App.java` first in your notebook, because the next one begins from zero.

Press **Start machine** and then **Open the website**. It belongs to the **harbour office**: people look for a boat, read the papers and the board, and the owners of the boats see and cancel their bookings.

| User | Password | Who |
|---|---|---|
| `mia` | `mia123` | the owner of a boat |
| `leo` | `leo-9Tq` | the owner of a boat |
| `sara` | `sara-4Kd` | the owner of a boat. She does not want hers to be found |
| `office` | `office-2Bv` | works in the harbour, and can see and cancel every booking |

## First, a map

Do not open the program yet. Be a visitor, then Mia, and then the office. Make your table, as in **Juice Shop Safari**.

[[map]]

## Then, the program

```run
nano /srv/site/App.java
```

It is about two hundred lines. All of them have been written in a hurry by somebody who knew what they were doing, and who forgot things. **There are seven mistakes**, and you have repaired all of them before, each one in its room.

There are also pages that are well made. Look at them too: sometimes the good way of doing something is twenty lines below the bad one.

After each change, `restart-site`. The checks do not tell you where the mistake is. They tell you how many ways are left.

[[stranger]]

[[owner]]

## On the screen, and at the door

There are two more. They are the shortest ones to repair, and the easiest ones to leave behind.

[[screen]]

[[leave]]

## The week of the tests

For a week, the website has been open for some owners who wanted to try it. **With all its mistakes.** The record is in `/var/log/site/tests.log`:

```run
head -3 /var/log/site/tests.log
```

It has the hour, the address, the user, the method, the page and the status code.

[[curious]]

[[left]]

## Now without the program

In a real test you almost never have the code. In the **Web Security Academy** there is an exercise that hides its own title: the **mystery lab**. It gives you any one of the website, and you have to find out first what kind it is.

- [Mystery lab challenge](https://portswigger.net/web-security/mystery-lab-challenge)

Choose the level *Apprentice*. If it is about something that you have not seen yet, ask for another one: there are many that you know.

[[mystery]]

## Tell somebody

[[report]]

## What you can do now

At the beginning of this stage, somebody saw an invoice that was not theirs, and you did not know how. Now you can read a whole website, find what is missing in it, repair it without breaking it, and say who has been there before.

It is the first half of the work of a web tester, and it is the whole work of a programmer who does things well.

Write your five lines in the notebook. If a room has cost you two hints or more here, repeat it this week. After that, there are two ways. **The Obedient Server** is the same kind of work: a shop, a customer who has seen something strange, and a few lines of Java. **Getting a Foothold** goes to the machine under the website: what a stranger does there after the first command, and how you find them. It also needs **Locking Down Linux**.
