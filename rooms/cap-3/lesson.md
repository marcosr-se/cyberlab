## No more invented workshops

Until now the programs were ours, and we had put the flaws in them. In this room there are two real ones: **one of yours**, and **one that thousands of people use**. In the first one you repair. In the second one you help.

It takes about six hours, and you can spread them over a week. When you finish, you have two links that anybody can open. In an interview they are worth more than any sentence of a CV.

## Part one: your own code

Choose a program of yours with a login, with files, or with data of people. The practice of a subject at university is perfect. If the code belongs to a group, ask the group first.

(You have none? Take the one that you like most of your first years, or write in one evening a small one that keeps notes with a user. It does not have to be good. It has to be yours.)

## One hour: think

You know the four questions from **Thinking Before Coding**: a drawing, its borders, what can go wrong, and what you will do.

[[think]]

## Two hours: look

There are three ways of looking, and each one sees what the others do not:

| | With what | It sees | It does not see |
|---|---|---|---|
| **Your eyes** | the questions of **Reading Code for Trouble** | who may do what, and strange orders of steps | what tires you |
| **A rule** | Semgrep, as in **Security in the Pipeline** | the same dangerous form, in every file | who the owner of an invoice is |
| **The list** | the libraries, as in **Code You Did Not Write** | versions with known flaws | if your program uses that part |

And before that, look in the history: is there any password in an old commit? If there is one, you know the order: first you change the password, and then you think about the history.

[[found]]

## One hour: repair one

Only one, the most serious. With a test that fails before and passes afterwards:

```
 1. a test that does what the stranger would do     ──►  RED     the flaw exists
 2. the repair                                      ──►  GREEN   it is closed
 3. the tests that were there before                ──►  GREEN   you have not broken anything
```

Two commits: first the test, then the repair. Whoever reads the history will see the whole story.

[[repair]]

## So that it does not come back

Half an hour more. A file in `.github/workflows` that runs your tests and Semgrep on each change. You read one in **Security in the Pipeline**. Remember its two rules: the permissions, only the necessary ones, and the actions of others, with their complete number and not with a name that can move.

[[guard]]

## Part two: the code of somebody else

The programs that everybody uses are looked after by a few people, on their free evenings. They need help, and they also need **nobody to waste their time**. In the last two years they have received thousands of false warnings written by a chat in ten seconds. In January 2026 the people of `curl`, which you have used in almost every room, closed their programme of rewards because of that.

So here are the rules, and they are the ones of a guest:

1. **You read before you write**: `README`, `CONTRIBUTING` and `SECURITY.md`. Some say *no* to certain changes, or to changes made with AI. If they say so, it is so.
2. **You only test in your own computer**, with your own copy. Never against the servers of anybody.
3. **One change, small.** Ten lines that somebody can read in five minutes.
4. **You understand every line.** If they ask you, you answer, and not the machine.
5. **You accept a no.** It is their house.

And what do you propose, if you are beginning? You do not have to find a terrible flaw. All of these are real security work, and they are welcome in many projects:

| Proposal | You learned it in |
|---|---|
| a `SECURITY.md`, if there is none: to whom one writes, and what happens next | the one of this lab. Open it: it is a page |
| the actions of the pipeline, fixed to their complete number | **Security in the Pipeline** |
| a library with a known flaw, updated, with the tests passing | **Code You Did Not Write** |
| a test for a case that nobody had thought of: a negative number, an empty name | **Twice at the Same Time** |
| a paragraph of the documentation that makes people configure it badly | your eyes |

There is a tool of the OpenSSF, [Scorecard](https://github.com/ossf/scorecard), that looks at a project and says which of these things are missing. Use it to have ideas, and not to send its output to anybody.

[[choose]]

## And if you find a real one?

It can happen. You are reading, and you see that a customer can ask for the invoice of another. Your hands tremble. Now, slowly:

[[tell]]

GitHub has a button for this in many projects: *Security*, and then *Report a vulnerability*. Only the people who look after the project see it. Its [help page](https://docs.github.com/en/code-security/security-advisories/guidance-on-reporting-and-writing-information-about-vulnerabilities/privately-reporting-a-security-vulnerability) explains how.

## Send it

[[proposal]]

If they accept it: congratulations, there is a piece of yours in the computers of other people. If they say no with a reason, you have learned for free from somebody who knows more. And if nobody answers in a month, which is normal, the link is still there, and what counts is how it is written.

## What you can do now

You have audited a real program, repaired it with a test, left a guard at its door, and proposed something to people you do not know, with good manners.

Write your five lines in the notebook. What is left is to tell it: **Show Your Work**.
