## The alarm that never rings

In **One Place for Every Log** and **Same Question, Other Words** the records were already in order, and you asked the questions. Somebody had put them in order before you. Today that person is you.

A rule does not say *I cannot read this record*. It says nothing, and nothing looks exactly like a quiet night. So the work begins here:

```
 a machine  ──►  it arrives?  ──►  it is divided  ──►  the right time,  ──►  a rule can
 writes                            into fields         the right types       see it
                 └ silent source   └ parsing           └ clock, mapping
```

Press **Start machine**. It needs some seconds, because there is an **OpenSearch** inside. It is a free search engine, a brother of **Elasticsearch**, and many SIEM have one of the two under their screens.

```run
cat NOTES.txt
```

## Two ways to speak to it

You speak to OpenSearch with HTTP and JSON. You can do everything with `curl`, and `siem` is a `curl` that already knows the address:

```run
cat /usr/local/bin/siem
siem GET /_cat/indices?v
```

An **index** is like a drawer: records of one kind, together. `docs.count` says how many there are. A `*` opens many drawers at the same time, so `logs-*` is all the ones that begin like that.

The other command, `lookup`, is for the questions of each day:

```run
lookup logs-print
lookup 'logs-*' 'user.name:nina AND event.action:order'
```

| You write | It means |
|---|---|
| `user.name:nina` | in this field, this value. `nina*` is *begins with nina* |
| `AND`, `OR`, `NOT` | in capitals |
| `source.ip:"10.20.0.0/16"` | an address of this network. It only works if the field is an address |

The five columns are the time (always in UTC), the machine, what happened, who, and from where. They are the same for the web, for the mail and for the printer, and that is not luck. Each program calls things in its own way (`user`, `username`, `acct`…), and somebody has given them **one** name. It is called **normalising**, and these names, `user.name` and `source.ip`, are the ones of a list that many people share, **ECS** (*Elastic Common Schema*).

## Who has gone quiet?

The first question of the day is not *who attacks us?* It is *is everybody still talking?* In `last.json` there is a question that says: *for each machine, the time of its last record*.

```run
cat last.json
siem GET '/logs-*/_search?filter_path=**.key,**.value_as_string' last.json
```

`terms` makes one group for each value, like `stats … by host`. `max` takes the biggest one, and the biggest time is the last. (`filter_path` only cuts the answer, so that it fits on the screen.)

The night ends at 06:00. A machine that says little is not the same as a machine that has stopped.

[[silent]]

That should be an alarm too: *no records from a machine for one hour*. The reason can be a full disk, an expired certificate, or somebody who does not want to be seen.

## A record that is only a text

Now the gate of Vienna. Look at two of its records, just as they are:

```run
siem GET '/door/_search?size=2&filter_path=**._source'
```

Everything is inside `message`. For OpenSearch, that is a text with words. There is no user and no address, so no rule of Lantern sees them.

There are two times, too. `received` was written by the SIEM when the record arrived, in UTC. The other one was written by the gate. The trip needs one second.

[[clock]]

One hour is a lot. In a line of time, the thief comes out before coming in.

## A machine that divides texts

A **pipeline** is a list of steps that each record goes through before it is kept. It has a file, half written:

```run
cat door-pipeline.json
```

The first step, `grok`, says what shape the text has. Each `%{…}` is a piece:

```
 2027-02-23 23:14:05      gate  login-failed              user=kira  from=198.51.100.23  port=50122
 └────────┬────────┘            └────┬─────┘                   └┬─┘       └─────┬─────┘
 %{TIMESTAMP_ISO8601:when} gate %{NOTSPACE:event.action}   what comes next, you write it
   └──────┬────────┘ └┬─┘
     its shape     the name of the field
```

| The shape | It accepts |
|---|---|
| `NOTSPACE` | anything until the next space |
| `IP` | an address, of IPv4 or of IPv6 |
| `NUMBER` | a number |
| `TIMESTAMP_ISO8601` | a date and a time, from the biggest thing to the smallest |

What is outside of the `%{…}`, such as ` gate `, has to be there with the same letters and the same spaces.

The second step, `date`, turns `when` into `@timestamp`, the time that all the questions use. It has to know **where** that clock is. Write the name of the place, `Europe/Vienna`, and never `+01:00`: in summer it would be wrong.

And if a line has another shape? By itself, OpenSearch would refuse the record, and you would lose it. So after the list of `processors` comes a second list, `on_failure`:

```
  "on_failure": [
    { "set": { "field": "tags", "value": "not-understood" } },
    { "set": { "field": "@timestamp", "value": "{{received}}" } }
  ]
```

It says: *keep it, mark it, and use the time when it arrived*. It goes inside the last `}` of the file, and between the two lists there is a comma.

Finish it with `nano door-pipeline.json`, and give it to OpenSearch:

```
siem PUT /_ingest/pipeline/door door-pipeline.json
```

If the answer is `"acknowledged": true`, it has accepted it. If not, `reason` says where the JSON is wrong. You can send it again as many times as you need.

[[pipeline]]

## A field has a type

The last thing before copying them. Each index has a **mapping**: what kind of thing each field is.

| Type | How it is kept | Good for |
|---|---|---|
| `text` | cut into words, in small letters | looking for a word in a long message |
| `keyword` | whole, as it is | names, actions, counting groups |
| `date` | a moment | before, after, the last one |
| `ip` | an address | a whole network, such as `198.51.100.0/24` |

If you say nothing, OpenSearch looks at the first record and guesses. For an address it guesses *text*. Everything seems to work, until the day when you ask for a network and the answer is zero.

```run
cat door-index.json
```

One type is wrong in that file. Correct it **before**, because the type of a field cannot change later. When somebody makes a mistake, they make another index and copy everything again. That copy is called **reindex**, and it is also what you need now, to take the old records of `door` through your pipeline:

```
siem PUT /logs-door door-index.json
siem POST '/_reindex?refresh=true' reindex.json
```

Did something go wrong? `siem DELETE /logs-door`, and again. The old index, `door`, stays as it was: that is why you copy, and do not move.

[[index]]

## What did it not understand?

```
lookup logs-door 'tags:"not-understood"'
```

[[odd]]

Read them. They are not an attack. But the day that the gate receives an update and writes its lines in another way, this number will jump. Put an alarm on it too.

## Now, the night

The name of the new index begins with `logs-`. So every question about `logs-*` has the gate inside, and nobody has to change one rule.

In `NOTES.txt` there is a warning about a network. They used a different address for each try, so if you count by address, each one has only one. But now you can ask for the whole network, and only for the ones who came in:

```
lookup logs-door 'source.ip:"198.51.100.0/24"'
lookup logs-door 'source.ip:"198.51.100.0/24" AND event.action:login-ok'
```

[[thief]]

And what did they do inside? `logs-dc` is the domain controller. Ask it for that account, and compare its times with the time of the gate.

[[did]]

With the clock of Vienna without repairing, you would have written in the report the other one, the one of an hour later. And you would have said that the first one was not theirs.

## So that it does not happen again

[[note]]

## What you can do now

You can find a machine that has gone quiet, divide a text into fields, repair a clock, choose the type of a field, copy an index, and count what was not understood. It is the part of a SIEM that nobody sees, and without it the rules only decorate.

If you want to see the screens that people put on top, OpenSearch and Elastic have a free trial on their pages. The questions that you typed here are the same there.

Write your five lines in the notebook. Next comes **The Laptop in the Taxi**.
