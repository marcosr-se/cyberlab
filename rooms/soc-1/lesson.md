## Somebody has to look at the screen

A **SOC** (*Security Operations Centre*) is the team that watches a company. Programs look at the records all the time, and when something fits a rule, they raise an **alert**. Then a person has to decide what it means.

That first person is called a **level 1 analyst**, and it is one of the most common first jobs in security. The decision is called **triage**, like in a hospital: *is it serious, can it wait, or is it nothing?*

Press **Start machine**. It is the end of 23 December, and you have the alerts of the whole day:

```
cd ~/shift
column -s, -t alerts.csv
```

(`column -s, -t` draws a table. `-s,` says that the fields are separated by commas.)

| File | What it has |
|---|---|
| `alerts.csv` | the alerts of today |
| `assets.csv` | the machines, what they are for, and how important they are |
| `people.csv` | who works here, and notes about them |
| `logins.log` | every login, good and bad |
| `last-month.csv` | how the alerts of last month ended |

## The four cases

|  | There was an alert | There was no alert |
|---|---|---|
| **There was an attack** | true positive: good! | **false negative**: nobody knows |
| **There was no attack** | **false positive**: wasted time | true negative: a normal day |

False positives cost time, and people who receive too many stop reading them. False negatives cost much more, and nobody warns you about them.

An alert alone says very little. To decide, you need **context**: who is it, which machine is it, is this normal for them? That is why you have the other files.

[[scanner]]

[[city]]

You have closed two alerts with *high* severity in a couple of minutes. You did not close them because they looked like nothing. You closed them because you found **a reason and checked it**. Always write that reason in the alert.

## The same alert, three stories

Now there are three alerts with the same rule. The lines of `logins.log` look like this:

```
2026-12-23T08:12:44Z  login-ok    user=mia  from=10.30.1.14   country=office
2026-12-23T04:40:03Z  login-fail  user=leo  from=203.0.113.9  country=??
```

The addresses that start with `10.` are inside the company. The `Z` at the end of the time means **UTC**, the time that computers use so that everybody agrees. In Madrid it is one hour more in winter, and two in summer.

[[victim]]

## What goes first?

**Severity** is what the rule says. **Priority** is what you decide, and it depends on what you can lose:

```
priority  =  how bad it is   ×   how important the machine is   ×   is it still happening?
```

[[first]]

## What nobody told you

The rules only find what somebody thought of before. From time to time you have to read with your own eyes and ask: *does this make sense?*

[[missed]]

## Fixing the alarm

A rule that cries every day is worse than no rule, because it teaches the team to ignore it. Teams review their rules each month: they correct the ones that are wrong too often, for example by leaving their own scanner out.

[[noisy]]

## Passing it on

When something is real, you **escalate** it: you give it to somebody with more experience. A good ticket saves them the first half hour.

[[ticket]]

## What you can do now

You can take a list of alerts and say which one is nothing, which one is real and which one goes first, with reasons. The next room follows one attack from the first step to the last.

Write your five lines in the notebook.
