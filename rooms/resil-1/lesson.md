## Nobody attacked anything

An air conditioner caught fire. There is no attacker, no alarm in the SIEM, and the server of the shop is a black box with a puddle around it. Everybody is well. And now?

Remember the three words of **Rules of Engagement**: confidentiality, integrity and **availability**. This room is about the third one. It is the one that a company notices first, and the one for which an attacker and a cable that breaks look the same.

It has two sisters. *Available*: it works now. **Resilience**: something breaks, and it **goes on working**. *Recovery*: it fell, and it **comes back**. You pay for resilience before the blow, and for recovery after it. Today you need the second one, because nobody bought the first.

Two questions are answered **before** the fire, with somebody from the business, and never by the technician alone:

```
      last good copy          the fire            it works again
            │───────────────────│───────────────────────│
             RPO: how much may    RTO: how long may we
             we lose?             be without it?
```

- **RPO** (*Recovery Point Objective*): *we can lose the orders of one day at most.*
- **RTO** (*Recovery Time Objective*): *the shop has to be back in four hours.*

They are a goal, and they cost money. Zero and zero is possible, and very expensive. What nobody forgives is to discover today that nobody had asked.

Press **Start machine**:

```run
cd ~/fire
cat fire.txt
ls -l copies
cat copies/backup.log
```

Seven copies, and seven times *OK*. It looks good.

## A copy that nobody has opened

Ada has a sentence on the wall: *nobody wants copies. People want to recover.* A copy that nobody has tried is a hope.

These are `.tgz`: many files put into one (`tar`) and squeezed (`gz`). There are three commands:

| Command | What it does |
|---|---|
| `tar tzf FILE.tgz` | tells what is inside, without taking it out |
| `tar xzOf FILE.tgz NAME` | shows one of the files on the screen (the `O` is a letter) |
| `tar xzf FILE.tgz -C FOLDER` | takes everything out, into that folder |

Begin with the oldest one, to see what a good one looks like:

```run
tar tzf copies/2027-09-04.tgz
tar xzOf copies/2027-09-04.tgz orders.csv | tail -2
```

(`tail -1` shows only the last line.)

Three files. And the program of the shop is well made: when it finishes writing the orders, it puts a last line, `END`, with how many there are. If that line is missing, the file is cut.

So a good copy passes three questions: *does it open without an error?*, *is everything there?*, and *does it reach the end?* Ask the three of each one. If `tar` complains, it is broken, even if it shows you something.

[[good]]

[[lost]]

## Bring it back

Now do what a copy is for. `~/fire/shop` is the folder of the new server, and it is empty. When you have finished, count: the number of the line `END` has to be the number of orders.

[[restore]]

How long has it taken you, from *which one is good?* to here? That is a piece of your real RTO, and it was with three files, sitting down, and with a guide.

## Why did it say OK?

```run
cat backup.sh
```

`$(date +%F)` is the date of today, written like `2027-09-04`. Read the last two lines slowly. `2>/dev/null` throws the errors away. And `echo … OK` is written always, whatever happened. That program has never checked anything. It has a good opinion of itself.

You know from **Make the Shell Work for You** that every command leaves an exit code, and that `if` looks at it. With that, a copy can say the truth:

```bash
if COMMAND && ANOTHER_COMMAND; then
  echo "good" >> file
else
  echo "bad" >> file
  exit 1
fi
```

What do you put after the `&&`? Do what you did by hand: open the copy that you have just made, and look for the end.

[[script]]

The best thing that it does now is the `exit 1`. The clock of the system, or your SIEM, can see it, and somebody finds out on Tuesday morning, and not on the day of the fire.

## Where do they live?

A good copy that burns with the original is not a copy. There is an old rule, easy to remember, **3-2-1**:

- **3** copies of the data: the one that you use, and two more.
- in **2** different kinds of place (a disk and a tape, a disk and the cloud).
- **1** outside the building.

Ransomware added one more. The first thing that whoever comes in looks for is the copies, to delete them, because without them you pay. So one of them has to be **where nobody can change it**: unplugged, or locked for some days, even for an administrator. This is called **immutable**, or **offline**.

```run
column -s, -t places.csv
```

The server room, the cellar and the cupboard of Ada are in the building that has burned. Porto is another office, on the same network.

[[burnt]]

[[locked]]

## How much, and until when?

Ada does not copy everything every night. It would take until lunch. She chooses the **scope** of each copy, which is what goes into it:

| The copy | What goes in | To bring everything back you need |
|---|---|---|
| **full** | everything | that one |
| **incremental** | what has changed since the **last copy**, of any kind | the last full one, and **every** one after it, in order |
| **differential** | what has changed since the last **full** one | the last full one, and the **last** differential |

Incremental is quick every night and slow on the day of the fire. If one link of the chain is broken, what comes after it is of no use.

And how long do they live? If you keep only seven days, a mistake of last month is in all of them. If you keep everything, the disk and the law complain. That is the **retention**, and it is usually a ladder:

| Copies of… | Each one lives |
|---|---|
| each night | 7 days |
| each Sunday | 5 weeks |
| the first of each month | 12 months |

[[chain]]

## What do you switch on first?

Everybody calls at the same time, and everybody is the most urgent. The answer is on a paper that was made with calm, the **BIA** (*Business Impact Analysis*): what each thing needs, and how long the company can live without it.

```run
column -s, -t systems.csv
```

[[order]]

## Not to fall is something else

Many things are bought so that a breakdown is not noticed. They are good, and they are not copies:

| | It saves you from | It does not save you from |
|---|---|---|
| two disks that say the same (**RAID**) | one disk that dies | a file deleted by mistake: it is deleted on both |
| a second server that takes over (**high availability**) | a server that dies | the same mistake, copied in one second |
| a battery (**UPS**) for some minutes, and a generator for hours, or for as long as somebody brings diesel | a power cut | everything else |
| another place ready to work: **hot** (working already), **warm** (with the machines), **cold** (with a roof) | the fire | what was not copied there |

And **where** is that other place? Look at a map before you look at the price: another river, another power station, and far enough so that one storm does not reach the two. But not so far that nobody can go. Inside, sensors for heat, water and smoke. An air conditioner began all this.

[[mirror]]

## What if this piece dies?

Ada takes a pencil and goes through the room piece by piece. For each one she asks *and if this dies today?*

| What dies | What she can buy | Be careful |
|---|---|---|
| the box inside a server that feeds it | a **redundant power supply** (RPS): two in the same server | plug each one into a different line. With the street dark, both are off: that is the work of the UPS |
| the disks, because of lightning | a **surge protector**: it stops a jump in the voltage | it does not give power when there is none |
| one whole server | a **cluster**: several machines that work as one. *Active-active*, all of them work; *active-passive*, one waits | the change to the other one is called **failover** |
| nothing: too many customers come | **autoscaling**, in the cloud: machines are added, and taken away afterwards | put a maximum, or the invoice has none |
| the cloud provider | **multicloud**: two providers | twice the work, and people who know both |
| a model of server that is not sold any more | **virtualization**: a virtual machine is a computer made of files, and it starts on almost any hardware | its **snapshot**, a photo to go back to, lives on the same disk. It is not a copy |

One danger is left: that **the same thing** kills all of them. Ten disks from the same box can fail in the same month. One flaw stops every server with the same system. So you mix: **hardware** from different batches, **platforms** (Linux and Windows, for example), and **vendors**. It costs more, and somebody has to know both.

[[spare]]

## Four people and a fire

There are two plans, and they are often mixed up. The **DRP** (*Disaster Recovery Plan*) brings the computers back. The **BCP** (*Business Continuity Plan*) says how the company goes on working **meanwhile**: orders by telephone, on paper, from the houses. Print both. The day that you need them, they are inside the server that has burned.

And a plan is like a copy: until somebody tries it, it is a hope. From cheap to expensive:

| The test | What you do | What stops |
|---|---|---|
| around a table (**tabletop exercise**) | somebody tells a story, and each one **says** what they would do | nothing |
| **simulation** | each one **does** it, with a false alarm: they call, they look for the copy, they open the plan | nothing real |
| a recovery apart | like yours today, in another machine | nothing |
| **parallel processing** | the second place works with the real orders **at the same time** as the first one, and the results are compared | nothing, but you pay for two |
| **failover** | you switch off the first one. The second one takes over, and afterwards you **go back**, which is another test | perhaps everything |

And the second place has to be enough for the bad day. This is **capacity planning**, and it has three parts. **People**: is there anybody besides Ada who can do it? **Technology**: two servers at 80 % each are not a spare, because one cannot carry 160 %. **Infrastructure**: are there desks, electricity and a line for sixty people?

[[drill]]

## How long does it really take?

The RTO is what you promised. What you **do** is measured in the notebook of breakdowns:

| It broke | Somebody began | It worked again |
|---|---|---|
| 3 March, 09:00 | 09:20 | 10:00 |
| 14 May, 22:00 | 23:00 | 04:00 of the next day |
| 2 August, 11:00 | 11:10 | 13:00 |

The **MTTR** (*mean time to repair*) is the average, from *it broke* to *it worked again*. The column in the middle gives another average, the **MTTA** (*mean time to acknowledge*), which ends when somebody begins: here it is (20 + 60 + 10) / 3 = 30 minutes. And in a defence team the same letters, MTTR, often mean *mean time to **respond***: from the alarm until the attack is stopped. The time that passes between one breakdown and the next, on average, is the **MTBF** (*mean time between failures*).

[[mean]]

## What you can do now

You know the two numbers that have to be asked before the fire. You can tell a good copy from one that says OK, bring it back, and make a program that does not lie to you. You know where the copies have to live so that neither a fire nor a person takes them all, and what to buy so that one dead piece is not noticed.

Do it at home too: one copy of what you would cry for, on a disk that is not always plugged in. And open one file of it, today.

Write your five lines in the notebook. All this began with an air conditioner that nobody had written down as a risk. Who writes those lists, and why they are worth something, is in **The Paper That Works**. (And how the exams call the offices, the copies and the times of today is in **The Words of the Exam**.)
