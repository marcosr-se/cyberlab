## A machine that you rent

Until now, each server of this lab had a place: a room, a cable, somebody with a key to the door. Lantern still has some of those. For the new ones, it does not buy a box any more. It **rents**:

```
 before    buy a server ─► wait two weeks ─► a room, a cable, a key to the door
 today     one command  ─► one minute     ─► a machine in a building that you will never see
```

That is the **cloud**: the computers of somebody else, by the hour. The three largest are AWS (of Amazon), Azure (of Microsoft) and Google Cloud.

They need an account and a bank card, and a mistake can cost money. So in this room there is an invented one, **Nube**. It lives inside your machine and has one command, `cloud`. Its words, and the permissions that you will write, are the ones of AWS.

Press **Start machine**. You are inside a computer that Lantern rents:

```run
cat README.txt
```

## Who looks after what

There is no door to close any more. So who does what?

```
 ┌───────────────────────────────────────────────┐
 │ your files, and who can read them             │
 │ your accounts and their keys                  │   LANTERN
 │ your programs                                 │   what you put IN the cloud
 │ the Linux of a machine that you rent          │
 ├───────────────────────────────────────────────┤
 │ the computers, the disks, the network         │   NUBE
 │ the building, the electricity, the door       │   the cloud itself
 └───────────────────────────────────────────────┘
```

This is called **shared responsibility**, and all the clouds have a page about it. The line moves a little: if you rent only a place for files, and not a whole machine, its Linux is the work of the cloud. The top box never moves. **Who can read your files is always your work.**

[[whose]]

How far the line moves has three names. They are the three **service models**:

| | You rent | The cloud also looks after | Example |
|---|---|---|---|
| **IaaS** (*infrastructure as a service*) | a machine | the building, the disks, the network | a Linux where Leo installs what he wants |
| **PaaS** (*platform*) | a place for your program | also the Linux and its updates | Leo sends only his code |
| **SaaS** (*software*) | a program that is ready | also the program | the email of Lantern |

In the three of them, your data, your accounts and who may enter are still yours.

## Is it really a cloud?

A cousin of Tom also rents computers. You telephone him, he comes on Tuesday, and you pay for the year. That is not a cloud. A cloud has five marks:

| Mark | At Lantern | And not |
|---|---|---|
| **on-demand self-service** | Ada creates a machine alone, at night | an email to the provider, and waiting |
| **broad network access** | she reaches it through the network, from her laptop or her phone | a visit to the building |
| **resource pooling** | the same real computer has machines of Lantern and of a dentist, kept apart. To share like this is *multi-tenant* | a computer with your name on it |
| **rapid elasticity** | in the sales there are twenty machines, and on Sunday two again | buying for the worst day |
| **measured service** | each hour and each gigabyte is counted, and that is the bill | the same price if you use it or not |

Two words that look the same: **scalability** is that a system **can** grow. **Elasticity** is that it grows **and shrinks** quickly, with the visits.

[[marks]]

## Whose building is it?

There are four **deployment models**. What separates them is who shares the machines:

| Model | Who uses it | Good | Bad |
|---|---|---|---|
| **public** | anybody who pays: AWS, Azure | nothing to buy, grows in a minute | you have neighbours, and you decide less |
| **private** | one organisation only, in its building or in that of another company | you decide everything | expensive, and it grows slowly |
| **community** | a few with the same need, such as five hospitals | they share the cost and the same strict rules | they must agree who governs, pays and answers |
| **hybrid** | two of these, joined. In many companies, and in the exam, also your own building and a cloud | each thing in its place | the **join**: a stolen account or a tunnel goes from one side to the other |

And two words that are not in the four:

- **On-premises**: your own computers, in your own building. You control everything, you pay before you use it, and both boxes of the drawing are yours, with the door and the electricity. It is only a private cloud if it has the five marks.
- **Multicloud**: two or more providers, such as AWS **and** Azure. You depend less on one, but there are two kinds of policy to learn and two records to watch. Hybrid joins **kinds** of cloud. Multicloud adds **providers**.

[[where]]

## Everything is a call

In the cloud you never touch anything. You send a **call**: *do this, with that*. The website of the cloud, a program and this command all send the same calls:

```
cloud   s3   ls   s3://lantern-orders
 │      │    │    └─ with what
 │      │    └────── do what: list
 │      └─────────── which service
 └────────────────── the command
```

| Service | What it is |
|---|---|
| `s3` | files. A **bucket** is a place for files, with a name |
| `ec2` | machines for rent |
| `iam` | who is who, and who can do what |
| `sts` | gives keys that last a few hours. It also knows who you are |

```run
cloud s3 ls
cloud s3 ls s3://lantern-orders
cloud s3 ls s3://lantern-orders/new/
```

A bucket has no real folders. `new/10412.json` is one long name, and `ls` cuts it at each `/` to help you. That will matter soon.

This is how you read one file. The `-` at the end means *on the screen*:

```run
cloud s3 cp s3://lantern-reports/2026-12.csv -
```

With the name of a file in place of the `-`, it brings a copy.

## Who is asking?

Each call says who sends it. That is an **identity**, and there are two kinds:

| Kind | What it is |
|---|---|
| **user** | a person or a program, with a key that lasts for years |
| **role** | a hat. You put it on for a few hours, and then its key stops working |

Which one are you?

```run
cloud sts get-caller-identity
```

The last line is your full name. Everything in the cloud has a name like that one, and it is called an **ARN**:

```
arn:aws:sts::111122223333:assumed-role/technician/student
         │        │        └─ who: the role technician, worn by student
         │        └─────────── the account of Lantern
         └──────────────────── the service

arn:aws:s3:::lantern-orders              a bucket
arn:aws:s3:::lantern-orders/new/7.json   a file in it
```

The names of buckets do not say any account. In the real AWS, no two companies can have a bucket with the same name.

These are all the users and roles of Lantern:

```run
cloud iam list-users
cloud iam list-roles
```

## A policy, line by line

A **policy** is a text that says what an identity can do. You ask for it with two names, the one of the identity and the one of the policy. At Lantern both are the same:

```run
cloud iam get-role-policy --role-name web-editor --policy-name web-editor
```

It is written in **JSON**. You know its shape from **Python for Java Developers**: `{ }` is a dictionary and `[ ]` is a list. Texts go between double quotes, and there is a comma between two things, but not after the last one.

```
{
  "Version": "2012-10-17",            ◄── the version of the language. Always this one
  "Statement": [                      ◄── a list of rules
    {
      "Effect": "Allow",              ◄── yes. The other one is "Deny"
      "Action": "s3:GetObject",       ◄── to do what
      "Resource": "arn:aws:s3:::lantern-reports/2026-12.csv"     ◄── with what
    }
  ]
}
```

These are the actions of this room. Look at the right column, because everybody makes a mistake there:

| Action | What it does | Its resource is |
|---|---|---|
| `s3:GetObject` | reads a file | the files: `arn:aws:s3:::BUCKET/…` |
| `s3:PutObject` | writes a file | the files |
| `s3:DeleteObject` | deletes a file | the files |
| `s3:ListBucket` | lists the names of the files | the **bucket**: `arn:aws:s3:::BUCKET`, and nothing after it |

And `*` means *anything*, of any length: `s3:*` is all the actions of `s3`, and `…/new/*` is all the files that start with `new/`.

Your turn. The policy of Leo is asked for in the same way, but Leo is a user:

```run
cloud iam get-user-policy --user-name leo --policy-name leo
```

[[folder]]

## A star too early

The `*` does not know about names of buckets or folders. It only looks at letters:

```
arn:aws:s3:::lantern-reports/*     matches   lantern-reports/2026-12.csv

arn:aws:s3:::lantern-re*           matches   lantern-reports/2026-12.csv
                                   and also  lantern-returns/anything
                                   and       every bucket with a name like that, next year
```

So the place of the star is a decision about security. Before a `*`, look for the `/`.

Read the policy of Sara. Whoever wrote it wanted to give her one bucket.

```run
cloud iam get-user-policy --user-name sara --policy-name sara
```

[[star]]

## Yes, no, and nothing

A policy can have many statements, and two of them can say opposite things. The cloud decides in this order, always:

```
 is there a "Deny" that matches?   ── yes ──►  NO, and it is final
        │ no
 is there an "Allow" that matches? ── yes ──►  YES
        │ no
        └─────────────────────────────────►  NO: nobody has said anything
```

Three things come out of this drawing:

- **The order of the statements does not matter.** In many firewalls the first rule that fits wins. Here it does not.
- **A `Deny` always wins.** An `Allow` that is more exact, or that comes later, does not open it again.
- **Silence is no.** The name for this is *deny by default*.

Now read a policy with three statements, and the bucket that it talks about. `--recursive` lists the files of all the folders:

```run
cloud iam get-user-policy --user-name omar --policy-name omar
cloud s3 ls s3://lantern-office --recursive
```

[[count]]

You do not have to do this in your head at work. You can ask the cloud what it would answer, and nothing happens for real:

```run
cloud iam simulate-principal-policy --policy-source-arn arn:aws:iam::111122223333:user/omar --action-names s3:GetObject --resource-arns arn:aws:s3:::lantern-office/contracts/omar.txt
```

| It says | It means |
|---|---|
| `allowed` | yes |
| `explicitDeny` | no, because a `Deny` matches |
| `implicitDeny` | no, because nothing matches |

## The bucket has something to say too

So far, the policies belonged to somebody: *Sara can read this*. A bucket can have its own policy, and then it needs one more line, **who**:

```
"Principal": {"AWS": "arn:aws:iam::111122223333:role/web-editor"}      this role
"Principal": "*"                                                       anybody in the world
```

Inside one account, the two policies are put together, and then the drawing of before decides. One `Allow` in either of them is enough. In the real AWS there are two important exceptions: a key of KMS, the service that keeps the keys of encryption, and the policy that says who may put on a role. Those two have to say yes themselves.

*Anybody in the world* is really anybody: somebody without a key, without an account, with a browser. `--no-sign-request` sends the call like that, without saying who you are:

```run
cloud --no-sign-request s3 ls s3://lantern-orders
```

```
An error occurred (AccessDenied) when calling the ListObjects operation: …
```

Good. That is what you want to see.

A `"Principal": "*"` is not always an open door. Read the whole statement before you run to tell somebody:

| It also says | So |
|---|---|
| `"Effect": "Deny"` | it closes something for everybody |
| a `"Condition"` | it is only true when that is true too. `"aws:SourceIp": "192.0.2.0/24"` is *only from the addresses 192.0.2.…* |
| nothing else | anybody, from anywhere |

This shows the policy of one bucket. Some buckets have none, and then the answer is `NoSuchBucketPolicy`:

```run
cloud s3api get-bucket-policy --bucket lantern-orders
```

[[open]]

## Close it, and break nothing

A bucket that everybody can read is one of the oldest mistakes of the cloud. It is so common that AWS has closed all the new buckets since April 2023: to open one, you have to turn off a lock by hand. It is called *Block Public Access*. The buckets from before stay as they were, and Nube has no such lock.

The quick repair is to delete the policy. But then there is no website, and somebody will put the old policy back in ten minutes. Remember the golden rule from **Locking Down Linux**: change one thing, and test that the work goes on.

This is how you change a policy: bring it to a file, repair the file, send it back.

```
cloud s3api get-bucket-policy --bucket BUCKET > site.json
nano site.json
cloud s3api put-bucket-policy --bucket BUCKET --policy file://site.json
                                                       └─ "it is in this file"
```

`README.txt` says who needs what. The people of the web team have their own policy, and you have already read it: they do not need this one.

To test, be a stranger again: ask for a page and for a draft with `--no-sign-request`.

[[close]]

Do not feel safe yet. The bucket had been open for a long time. **Did anybody come in?**

## The record of calls

Each call leaves a line. In AWS the service is **CloudTrail**, and it writes them in JSON. Here they are shorter, but they have the same pieces:

```run
cloud s3 cp s3://lantern-trail/calls.log calls.log
head -3 calls.log
```

```
2026-12-01T06:00:09Z  198.51.100.37  user/labels  s3:PutObject  arn:aws:s3:::lantern-orders/labels/10180.txt  ok
└─ when               └─ from where  └─ who       └─ did what   └─ with what                               result ─┘
```

`nobody` is a call without a key, such as the ones of the visitors of the website.

One warning about the real one. CloudTrail always writes who changes a bucket or a permission. **It does not write who reads each file, unless somebody has turned that on before**, and it costs money. Azure and Google Cloud do the same. Lantern had it on. Many companies find out on the worst day that they did not.

Three calls that you will see in real cases:

| Call | What it does | How bad |
|---|---|---|
| `GetCallerIdentity` | *who am I?* | a thief asks it first, and so do many honest programs |
| `ListBuckets` | the names of the buckets, not what is in them | it is looking around |
| `StopLogging` | the trail stops writing | **very**: somebody does not want to be seen |

After a `StopLogging`, AWS still keeps its own event history: 90 days of changes to the account, without the reading of files.

Look for the secret file that you found. Who has read it? And what happened with the key that was in it? `grep` is all that you need.

[[stranger]]

Keep looking at the lines of that address for a minute. It listed the buckets, it tried to make a new user, and it read the data of customers. All with a good key and with no flaw in any program.

## A key that nobody has to keep

Why was there a key to copy? Look at the settings of the program:

```run
cat labels/settings.ini
```

A key like this one works from any place in the world, until somebody remembers to turn it off. It has been copied to a bucket, and perhaps to a laptop, a message and a repository.

Compare it with yours, which came from your login of this morning:

```run
cat .cloud/credentials
```

| | A long key | A role |
|---|---|---|
| How long it works | years | a few hours |
| Where it is | in a file, and in each copy of the file | the cloud gives a new one when it is needed |
| Somebody copies it | they have it until you find out | tomorrow it opens nothing |

A **rented machine** can wear a role too. Then the program needs no key at all: it asks, and the cloud already knows which machine is asking.

```
 before    labels.py ── key from settings.ini ──────────────►  Nube     "I am user/labels"
 after     labels.py ── "who am I?" ──► the machine labels-1
                                         wears the role labels ─► Nube   "I am assumed-role/labels/…"
```

Not everybody can put on a role. It has its own list of who can, and for this one it is the machines (`ec2`):

```run
cloud iam get-role --role-name labels
cloud ec2 describe-instances
```

`associate-iam-instance-profile` puts a role on a machine. It is a long name, because in AWS the role goes inside a small box called *instance profile*. The box usually has the name of the role:

```
cloud ec2 associate-iam-instance-profile --instance-id ID --iam-instance-profile Name=ROLE
```

Then the order, as with the keys of SSH in **Locking Down Linux**. First the new door, then a test, and the old door last:

```
 1. put the role on the machine
 2. take the key out of settings.ini      without a key there, the program uses the role
 3. python3 labels/labels.py              does it print the labels? who does it say it is?
 4. make the old key Inactive             the copy of the stranger is a copy of THIS key
```

For the last step you need the name of the key, and not the secret. `Inactive` can be undone, if something else was using it. In a week, `delete-access-key`.

```
cloud iam list-access-keys --user-name labels
cloud iam update-access-key --user-name labels --access-key-id KEY --status Inactive
```

[[key]]

## Exactly what it needs

The key is closed. But look at what the role of the program can do:

```run
cloud iam get-role-policy --role-name labels --policy-name labels
```

All the actions, in all the buckets. A program that prints labels. This is what happens when it does not work at the first try and somebody is in a hurry.

You know the idea from **Locking Down Linux**: **least privilege**. But how do you know what a program needs? You can read its code, or ask whoever wrote it. Or you can look at **what it has really done**.

This makes a summary of the calls of another identity, the web team:

```run
grep role/web-editor calls.log | awk '{print $4, $5}' | cut -d'/' -f1,2 | sort | uniq -c
```

```
grep …               only the lines of that identity
awk '{print $4, $5}' only two words of each line: did what, with what
cut -d'/' -f1,2      cuts at each / and leaves pieces 1 and 2: the bucket and its folder
sort | uniq -c       joins the equal ones, and counts them
```

To go from the summary to a policy, take three decisions for each line:

1. **Was it the program?** The same name was used from two addresses. The address of this machine is in `README.txt`.
2. **What changes tomorrow?** Tomorrow there are other orders. Say the folder and a `*`, and not the name of each file.
3. **Was there only one?** One call in a month may be a mistake. Or it may be the work of the first day of the month. If you leave it out, the program breaks when nobody remembers this change.

And be careful with lists. In one statement, **each** action goes with **each** resource:

```
"Action":   ["read", "write"]            read  A    write A
"Resource": ["A", "B"]            ──►    read  B    write B       four permissions, and not two
```

If you want *read A* and *write B*, you need two statements.

```
cloud iam get-role-policy --role-name labels --policy-name labels > labels.json
nano labels.json
cloud iam put-role-policy --role-name labels --policy-name labels --policy-document file://labels.json
```

With `python3 labels/labels.py --month` you test the work of each day and also the one of the first day of the month.

[[exact]]

AWS can write a first version of a policy like this one from CloudTrail. It is called **IAM Access Analyzer**. It does not see which files were read or written, so the part that you have just done is still for a person.

## A program without a machine

Lantern has a small piece of code that makes a photo smaller. It works for three seconds, five times a day. Why rent a machine for that? You give only the code (a *function*). The cloud starts it when a photo arrives, and stops it after. It is called **serverless**. There are servers, of course. You do not see them.

| | A machine that you rent | Serverless |
|---|---|---|
| Who updates the Linux | **you** | the cloud |
| Who updates the libraries of your code | you | **you**, still |
| What it may do | its role | its role: a small one for each function |
| Its passwords | not in the code | not in the code: it asks a store of secrets |
| Its life | months | short: what it does not send to a record outside is lost |

## Somebody who looks every night

You have found an open bucket, an old key and a role with too much, by hand, in one account. Tomorrow somebody will open something again, and it will be a Friday.

A **CSPM** (*cloud security posture management*) is a program that reads the **settings** of all your cloud accounts, all the time, and compares them with a list of good rules. Do not mix it up:

- the record of calls says **what somebody did**. The CSPM says **how things are**;
- a scanner of flaws looks for old programs **inside** a machine. The CSPM looks at the settings **around** it.

It also finds what somebody changed **by hand**. Many companies write their cloud in files, and a program builds it from them. If somebody opens a door in the console, the files still look perfect, and the cloud is different. That distance is called **drift**. A program that reads the files cannot see it. One that reads the account can.

It knows the rules, and it does not know your shop. This is its report of another account of Lantern, the one of the fairs:

```
   LEVEL   WHAT                                                     OPEN FOR
A  HIGH    bucket fairs-web: anybody can read public/*              412 nights
B  HIGH    bucket fairs-visitors: anybody can list and read all     1 night
C  MEDIUM  user fairs-printer: key of 900 days, last used 700 ago   412 nights
D  MEDIUM  role fairs-photos: s3:* in all the buckets               30 nights
E  LOW     bucket fairs-tests: nobody is written as its owner       95 nights
```

> Ada knows more. `fairs-web` is the website of the fairs. `fairs-visitors` has names and telephones of people. `fairs-photos` makes photos smaller, and works every day. Nobody remembers the printer.

What is right on purpose becomes an **exception**, with a reason and a date to look again. If not, it shouts every night, and in a month nobody reads the report.

[[posture]]

You do not need to buy anything to begin. These two are free, they need an account that can only **read**, and they change nothing:

| Program | What it gives you |
|---|---|
| **Prowler** | hundreds of checks for AWS, Azure, Google Cloud and more. Each line is `PASS` or `FAIL`, with how severe it is, the resource and the region. It can follow a guide such as CIS |
| **ScoutSuite** | it takes a photo of the whole account, and makes a web page that you can read without internet, with what is dangerous in each service |

Read them as any other report: a `FAIL` on the bucket of the public website is an exception, and a `PASS` only talks about what it checked. If the account of the scan cannot read one region, that region is not in the list at all.

And why would anybody want your cloud, if there is no data in it? For the machines. With a stolen key, a thief starts forty big computers in a region that you never look at, and digs for digital coins with them. It is a **resource compromise**, and the first alarm is often the bill. So put an alert on the money, too.

## The same things, with other names

What you have learnt works in the three clouds. The names change:

| Here and in AWS | Azure | Google Cloud |
|---|---|---|
| bucket (S3) | container (Blob Storage) | bucket (Cloud Storage) |
| a role for a machine | managed identity | service account of the machine |
| policy | role assignment | policy, with bindings |
| `"Principal": "*"` | anonymous access | `allUsers` |
| Block Public Access | *Allow Blob anonymous access*, off | public access prevention |
| CloudTrail | activity log and resource logs | Cloud Audit Logs |
| `aws` | `az` | `gcloud` |

Careful with one word. In AWS, a **role** is somebody: an identity that you put on. In Azure and Google Cloud, a role is **a list of permissions** that you give to somebody.

And three things in which Nube is simpler than AWS:

- `aws s3api get-bucket-policy` gives the policy wrapped inside another text. With `--query Policy --output text` you get it alone.
- Between two different accounts, both sides have to say yes.
- There are more kinds of policies, for whole companies (**SCP**). A `Deny` in any of them wins, as always. But they also have to **allow** it: if the policy of the company does not mention something, nobody in the account can do it, whatever their own policy says. And alone they give nothing.

[[enough]]

## What you can do now

You can say what makes a cloud a cloud, and which kind a company needs. You can read a policy and say what it opens. You can close a bucket without closing the website, take a key out of a file, leave a program with exactly what it uses, and read the report of a CSPM without running to the wrong line.

The machine belonged to somebody else, but every flaw of this room was in the top box of the drawing. No program was broken. Somebody had written a permission in a hurry.

Write your five lines in the notebook. If you have not done it yet, go to **A Day in the SOC**: somebody has to look at a record like this one every day, and decide which line matters. Much later, after **Reading Code for Trouble**, you will come back to the cloud in **Who Else Fits Here?**, with permissions that look closed and are not.
