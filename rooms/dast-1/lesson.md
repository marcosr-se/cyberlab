## The guard that knocks

In **Security in the Pipeline** you met two guards. The first one reads the code while it sleeps (**SAST**). Today you work with the second one, **DAST**: it does not see the code. It goes to the door of a website that is awake, and it knocks.

```
 SAST    reads  App.java            "line 58: this text is not escaped"
 DAST    asks   http://localhost/   "I wrote a tag in this box, and the page gave me a tag"
```

Lantern has a new website, and it goes out on Monday. Vera wants a guard that says *yes* or *no* before that, alone, each time. Your guard is [ZAP](https://www.zaproxy.org/), the free one that companies use most.

Press **Start machine**, and read whom you may knock on:

```run
cat NOTES.txt
```

This is not a detail. A scanner attacks for real: it sends hundreds of strange requests. Against a website that is not yours, without a written permission, it is a crime. And against your own real shop, you will soon see what happens.

## A plan in a file

ZAP has windows and buttons, but a guard works alone at three in the morning. So you write a **plan**, in YAML, and it lives with the code:

```run
cd /srv/guard
cat plan.yaml
```

| The job | What it does | Does it touch? |
|---|---|---|
| `spider` | begins at `urls`, follows each link, and fills each form | it visits, like a customer |
| `passiveScan-wait` | waits until ZAP has **read** all the answers: headers, cookies, forms | no. It only looks |
| `activeScan` | tries attacks in each box that the spider found | **yes** |
| `report` | writes what it has found | no |

One rule is switched off, `10106`, and the reason is written beside it: this copy has no HTTPS, and the real shop does. Remember how that note looks. You will write another one.

The jobs go in order, from top to bottom. `guard` is a small program of ours that starts ZAP with a plan. It needs about a minute, because ZAP is big:

```run
guard plan.yaml
```

And `alerts`, also ours, puts the report in a table:

```run
alerts report.json
```

You know **Risk** and **Sure** from **Ten Programs, Ten Accents**. `RULE` is the number of the rule. It does not change, so it is what you write in a ticket. Give it to `alerts`, and it tells you what it saw and where:

```run
alerts report.json 40012
```

`param` is the box, `attack` is what ZAP wrote in it, and `evidence` is what came back.

[[where]]

Is it true? Do not believe it yet. Write something with a tag yourself, in the three boxes, and look at how each one comes back:

```run
curl -s -G --data-urlencode "colour=<b>red</b>" --data-urlencode "size=<b>big</b>" --data-urlencode "room=<b>hall</b>" http://localhost/lamps
```

Two of them are only text. The third one is a piece of the page. You know its name from **Someone Else's Script**: reflected XSS.

## What it left behind

Before you go on, look at the questions that customers have sent to the shop:

```run
wc -l /var/log/site/questions.txt
tail -3 /var/log/site/questions.txt
```

There were two. The guard has filled the form again and again, because that is its work. In the real shop, somebody would have to answer them. With a form that buys lamps, it would have bought lamps.

So the active scan goes against a **test copy**, with invented data. If you must look at the real one, only the first two jobs, and on a day that you have agreed.

## A guard that shouts too much

Not everything on the list is a problem. Read this one:

```run
alerts report.json 10202
```

The rule is good. A form without a token can be sent from another website, and you know it from **Clicks You Never Made**. But what happens if somebody makes you send **this** form? The website has two forms with `method="post"`. Look at what each one does, in `/srv/site/App.java`: `calculator`, and `receive`.

[[token]]

You could switch the whole rule off, and that is the most common mistake. The day that somebody forgets the token in a form that matters, nobody will say anything. Silence **one rule in one place**, and write it where everybody can read it. It is one more job, `alertFilter`:

```yaml
  - type: alertFilter
    alertFilters:
      - ruleId: 10202
        newRisk: "False Positive"
        url: "http://localhost/calculator"
```

It goes the first one, just below `jobs:`. The spider already raises alerts, so a filter that comes after it is late. In YAML the spaces at the beginning of a line are part of the language: copy them as they are.

You will put it in the plan in a moment.

## What it has not seen

A clean report says one of two things: *there is nothing*, or *I did not go there*. The report does not tell you which.

Leo's team wrote `pages.txt`, a list of **all** the pages. And the website writes down each visit. In its record, the fifth piece is the address:

```run
cut -d' ' -f5 /var/log/site/access.log | cut -d'?' -f1 | sort -u > visited.txt
grep -v -x -F -f visited.txt pages.txt
```

The second line says: *from `pages.txt`, take away (`-v`) the lines that are, whole (`-x`) and as they are written (`-F`), in the file `visited.txt` (`-f`)*. What remains is what nobody has visited.

[[unseen]]

How could it? No page has a link to it: the link goes in an email. The same happens with everything that is behind a login, because this guard has no account. In a real plan you give it a **test user**, and you compare each time what it visited with what exists.

Read the page in `App.java`. A guard would not have been happy.

## Repair the website

Two pages give back a text without escaping it. The guard found one, and you found the other. In `/srv/site/App.java`, escape each one at the exit, with `Web.escape(…)`, and then:

```run
restart-site
```

[[page]]

The other alerts of `Medium` are about headers. You know them from **Who May Read the Answer?**, where one rule of the CSP was missing because `default-src` does not fill it. There are two more of those:

| The rule | It says | Does `default-src` fill it? |
|---|---|---|
| `script-src`, `style-src`, `img-src`… | where the pieces of the page come from | yes |
| `frame-ancestors` | who can put me in a frame | **no** |
| `form-action` | where my forms can be sent | **no** |
| `base-uri` | if a tag, `<base>`, can change where the short addresses of my page begin | **no** |

Without `form-action`, somebody who manages to write in your page can put a form there that sends the password to their house. Without `base-uri`, one tag is enough to make `/style.css` come from their website.

The rules go one after the other, with a `;` between them:

```
default-src 'self'; frame-ancestors 'none'; form-action 'self'; base-uri 'none'
```

All the pages go through one place in `App.java`, `safely`. A reply accepts more than one `.header("Name", "value")`, one behind the other.

[[headers]]

## Yes or no

The guard sees, but it still does not stop anybody. A pipeline only looks at the **exit code**, and you know that 0 is yes and the rest is no. This job decides it:

```yaml
  - type: exitStatus
    parameters:
      errorLevel: Medium
```

It says: *if there is one alert of `Medium` or more, the answer is no*. It goes the last one, because it has to wait for the others.

Why not `Low`? Because of the small alerts that nobody will repair today. A guard that always says no is a guard that people switch off. Begin where you can say yes, and go up later.

Now put the three things in `plan.yaml`, with `nano plan.yaml`:

1. The filter, the first of the jobs.
2. The page that it had not seen: one more line in `urls`, with something in its box, such as `?name=Ada`.
3. The `exitStatus`, the last of the jobs.

Start the guard, and ask the shell for the exit code:

```
guard plan.yaml
echo $?
```

If it is not `0`, `alerts report.json` tells you why.

[[gate]]

In the pipeline of **Security in the Pipeline**, it is one more step: start the test copy, start the guard, and keep the report. Many teams put the quick look (`spider` and `passiveScan-wait`) on each change, and the active one every night.

## What it will never tell you

A guard that knocks compares what comes back with what it knows. It does not know what your shop **is**. These four problems are on four websites:

- **A.** *One page of the ten goes out without `nosniff`.*
- **B.** *What you write in the search box comes back as a piece of the page.*
- **C.** *Leo changes the number of his invoice in the address, and he reads the one of Nina. The page is perfect, and it has all its headers.*
- **D.** *A link of the page ends in an error 500, and the page shows the insides of the program.*

[[never]]

## A rule for the team

[[note]]

## What you can do now

You can give a scanner a plan, prove what it says, silence one false alarm without silencing the rule, and find out where it did not go. And your guard says yes or no with one number, so any pipeline can use it.

For your portfolio: put ZAP against a website of your own on your computer, with a plan like this one, and keep the plan with the code.

Write your five lines in the notebook. Next comes **Gate 5: The Audit**: a whole program, and nobody tells you where to look.
