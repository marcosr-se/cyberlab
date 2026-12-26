## Somebody has to look at the screen

A **SOC** (*Security Operations Centre*) is the team that watches a company. Programs look at the records all the time, and when something fits a rule, it *sets off* an **alert**: a warning. Then a person has to decide what it means.

That first person is called a **level 1 analyst**, and it is one of the most common first jobs in security. The decision is called **triage**, like in a hospital: *is it serious, can it wait, or is it nothing?*

Press **Start machine**. It is the end of 23 December, and you have the alerts of the whole day:

```run
cd ~/shift
column -s, -t alerts.csv
```

`column -t` draws a table, and `-s,` says that the fields are separated by commas.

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

## Look for the reason

An alert alone says very little. To decide, you need **context**: who is it, which machine is it, is this normal for them?

```
 alert:  an address, or a name  ──grep──►  the other files  ──►  a reason, or no reason
```

[[scanner]]

The next one is about a person. This is a line of `logins.log`:

```
2026-12-23T08:12:44Z login-ok user=ada from=10.30.1.14 country=office
```

The country has two letters: `PT` Portugal, `IE` Ireland, `AT` Austria, `NO` Norway, `CZ` Czechia. `??` means that nobody knows.

[[city]]

You have closed two alerts with *high* severity in a couple of minutes. You did not close them because they looked like nothing. You closed them because you found **a reason and checked it**. Always write that reason in the alert.

Look at the table of the four cases again: these two do not fit well in it. The rules were right, because it did happen. And there was no attack, because somebody had permission. That is called a **benign true positive**. In a **false positive**, what the alert says did not happen.

## The same alert, three stories

Now there are three alerts with the same rule. This is a login that failed:

```
2026-12-23T04:40:03Z login-fail user=ada from=192.0.2.9 country=??
```

- The addresses that start with `10.` are inside the company.
- The `Z` at the end of the time means **UTC**, the time that computers use so that everybody agrees. In Madrid it is one hour more in winter, and two in summer.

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

## From a fear to a rule

If you want the machine to see it next time, do not begin with the rule. Begin with what you are afraid of, and write four lines. That small page is called a **use case**:

| | The question | Example |
|---|---|---|
| **Threat** | what can happen? | somebody guesses a password |
| **Data** | which records would show it? | `logins.log` |
| **Rule** | when does it warn? | twenty failures, and then a `login-ok` from the same address |
| **Answer** | what does the person do who receives it? | close the session, and call the owner of the account |

If the data are missing, the rule is blind. If the answer is missing, the alert is only noise.

[[usecase]]

## Fixing the alarm

A rule that warns for nothing every day is worse than no rule, because it teaches the team to ignore it. Teams review their rules each month. They correct the ones that warn for nothing too often, for example by leaving their own scanner out.

To find them, you count equal lines, as you did in **First Shell**.

[[noisy]]

## Passing it on

When something is real, you **escalate** it: you give it to somebody with more experience. A good ticket saves them the first half hour.

[[ticket]]

## What you can do now

You can take a list of alerts and say which one is nothing, which one is real and which one goes first, with reasons.

Write your five lines in the notebook. Next comes **What Happened Last Night**: one attack, from the first step to the last.
