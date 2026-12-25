## The permission that nobody reads twice

In **Someone Else's Computer** you closed a bucket that was open to the world. It was easy to see: `"Principal": "*"`, and nothing else.

Real ones are rarely like that. Somebody writes `"Principal": "*"`, gets nervous, and adds a **condition** under it. From that moment it looks closed, and nobody reads it again.

In this room you learn to read those conditions. You repair three, look for one more among six, and see who has come in through one of them. Then you go out to practise in two games of **Wiz**, a company that works in cloud security. They run in the browser. In the first one the command of AWS is already in the page, so you do not need an account of AWS, or a card.

Press **Start machine**, and read who needs what:

```run
cat README.txt
```

## Not only the buckets

A bucket can have its own policy, with a `Principal`. So can many other things of the cloud. These are the ones that you will meet:

| Service | What it is | What somebody would want |
|---|---|---|
| `sqs` | a **queue**: a program leaves messages, and another one takes them | to read the messages |
| `sns` | a **topic**: one message goes out to everybody who has *subscribed*, by email or to a website | to subscribe |
| `lambda` | a small program that runs when something happens | to run it, or to read its settings |
| `cognito-identity` | gives keys for a few hours to the visitors of a website or an app | those keys |
| `sts` | gives the keys of a role | to put on the role |

It is always the same text, with other verbs. If you can read one, you can read all of them.

## From a permission to a command

The command of AWS is `aws`, and it has thousands of verbs. Nobody knows them by heart, because the name of the permission already tells you the command:

```
 sqs:ReceiveMessage            the action, in a policy
  │   └─ Receive Message ──►   receive-message
  ▼
 aws sqs receive-message       the command
```

The capital letters become small ones, with a `-` before each new word. For what comes after it, ask the command itself: `aws sqs receive-message help`.

[[verb]]

So a policy that is too open is also a list of what a stranger can type. It is the way of reading that you need in the first game.

## A condition, line by line

```
"Condition": {
  "ArnLike": {                                                    ◄── how to compare
    "aws:PrincipalArn": "arn:aws:iam::111122223333:role/labels"   ◄── what comes with the call : what it has to be
  }
}
```

The names on the left are **keys**: things that the cloud knows about each call.

| Key | What it is | Who writes it |
|---|---|---|
| `aws:PrincipalArn` | the full name of who is asking | the cloud |
| `aws:PrincipalAccount` | the number of their account. For a stranger without a key it is the word `anonymous` | the cloud |
| `aws:SourceIp` | the address that they come from | the cloud |
| `aws:Referer` | the page that they say they come from | **the visitor** |

And these are the ways to compare:

| Test | It is true when |
|---|---|
| `StringEquals` | it is exactly that |
| `StringLike`, `ArnLike` | it is like that, and `*` is anything |
| `IpAddress` | the address is in that network. `0.0.0.0/0` is all the addresses of the world |
| `StringNotEquals`, `ArnNotLike` | it is **not** that |

Several keys: all of them have to be true. Several values in one key: one is enough.

Now read the first policy, and ask it the questions that Lantern cares about:

```run
cat policies/queue.json
try-policy policies/queue.json
```

`try-policy` is a small command of this lab. Each line is somebody who asks for something. The last two words are what the policy answers and what Lantern wants. In the real AWS you have `aws iam simulate-custom-policy` for this.

There is one line that is different. There are billions of roles in the world, and the names of the roles are free.

[[queue]]

## Who wrote that?

Look again at the table of the keys, at its last column. In `aws:Referer`, the browser says *I come from this page*. And you know since **Hello, HTTP** that whoever sends a request writes the headers that they like: with `curl -H`, it is one word more.

AWS says it too: that key is to stop other websites from using your photos, and not to protect them.

```run
cat policies/photos.json
try-policy policies/photos.json
```

Before you repair a condition, ask who writes that value. If the answer is *the visitor*, there is nothing to repair: that condition is not a door. Look for another way to separate the two kinds of photo.

[[photos]]

## When nothing comes

This is the part that almost nobody knows. A stranger without a key has no name, so their call has no `aws:PrincipalArn` at all. What does a condition about it answer?

| Test | When the key does **not** come |
|---|---|
| `StringEquals`, `StringLike`, `ArnLike`, `IpAddress`… | **false**. Good |
| `StringNotEquals`, `ArnNotLike`… everything with *Not* | **true**. It is not that name: it is nobody |
| `ForAnyValue:…` | **false**. Good |
| `ForAllValues:…` | **true**. *All* the values are right, because there are none |

`ForAnyValue` and `ForAllValues` are for the keys that can bring several values at once: *is any of them in my list?*, *are all of them in my list?* The second one sounds like the strict one. In an `Allow`, it is the one that opens the door.

When you find it, there are two repairs: a normal `StringEquals`, if the key brings only one value, or one more test that asks for the key to come: `"Null": {"aws:PrincipalArn": "false"}`. It is read *is it empty? No*.

In `old/` there are six queues that nobody remembers. Here `try-policy` does not help you: read them.

```run
cat old/*.json
```

[[open]]

## When another one says who you are

The last policy is not about a thing. It is about a role: **who can put it on**.

```run
cat policies/deploy.json
```

It is the way to publish without a key in the repository. You know the pieces from **Tokens and Trust**:

```
 GitHub Actions                                   AWS
      │  "this is the repository lantern/shop,     │
      │   its branch main"  + the signature        │
      ├───────────────────────────────────────────►│  is the signature of GitHub good?
      │                                            │  is the Condition true?
      │◄───────────────────────────────────────────┤
      │        keys of the role, for one hour      │
```

What GitHub signs is a JWT. In the policy, two of its fields are keys:

| Key | What it says |
|---|---|
| `…:aud` | who the token is for. When it is for AWS, it is always `sts.amazonaws.com` |
| `…:sub` | who it is about: `repo:lantern/shop:ref:refs/heads/main` |

The signature only says *this is from GitHub*. And GitHub signs for everybody who has a repository, and it is free.

```run
try-policy policies/deploy.json
```

AWS does not let you write a new policy like this one any more: for GitHub it asks for a condition about who it is. But **it does not look at the roles that already existed**, and this one is from 2024.

[[deploy]]

## Did anybody come in?

The record has the same shape as the one of the first room. For a role of GitHub, *who* is the `sub`:

```run
head -3 calls.log
```

Look for everybody who has put on the role `deploy` during the month, and count them.

[[outsider]]

[[took]]

There is something good in what you have just read. The others were `AccessDenied`, because somebody had given that role only what it needs. The first door was open, and the second one was not.

## Outside: The Big IAM Challenge

You have the words now. Go to the game:

- [The Big IAM Challenge](https://bigiamchallenge.com/challenge/1)

It has six steps. Each one shows you a policy, and there is a terminal in the page with the command `aws`. You look for a flag. The registration is for the list of winners and the certificate.

**The rules are the usual ones**: only what the game gives you, and nothing else of that company.

For each step, before you type anything:

1. **Who** can ask? Read the `Principal`, and then the condition that comes under it.
2. **What** can they ask for? Convert each action into its command.
3. **What comes** with my call, and what does not? Who writes it?

The first ones are at your level. The last ones are hard: they are about `cognito-identity` and about putting on a role with a token, like `deploy`. If you are 40 minutes in one without moving forward, take the clue of the page, and then leave it for another day. Three steps are a good first visit.

[[six]]

## Outside: The Cloud Hunting Games

The second one is the other side. A company has received an email with a threat, and you have to find how they came in:

- [The Cloud Hunting Games](https://www.cloudhuntinggames.com/)

It is the work of **The Worst Morning** and of the record that you have just read, with other tools. Keep a timeline from the first minute: when, who, from where, what.

[[hunt]]

## What you can do now

You can read a permission with its conditions, and answer the only question that matters: *who else fits here?* That question works in the three clouds, in the rules of a firewall and in the code that you read in **Reading Code for Trouble**.

Keep this list next to you when you read a policy:

| When you see | Ask |
|---|---|
| `"Principal": "*"` with a condition | who writes that value? |
| a `*` where the number of the account goes | who can make a role with that name? |
| `Not…`, or `ForAllValues` | what if it does not come? |
| `Federated`, and only `aud` | whose repository, whose app? |

Write your five lines in the notebook, with the policy that would have fooled you.
