## Nobody attacked anything

An air conditioner caught fire. There is no attacker, no alarm in the SIEM, and the server of the shop is a black box with a puddle around it. Everybody is well. And now?

Remember the three words of **Rules of Engagement**: confidentiality, integrity and **availability**. This room is about the third one. It is the one that a company notices first, and the one for which an attacker and a cable that breaks look the same.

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
| a battery (**UPS**) and a generator | a power cut | everything else |
| another place ready to work: **hot** (working already), **warm** (with the machines), **cold** (with a roof) | the fire | what was not copied there |

[[mirror]]

## Four people and a fire

There are two plans, and they are often mixed up. The **DRP** (*Disaster Recovery Plan*) brings the computers back. The **BCP** (*Business Continuity Plan*) says how the company goes on working **meanwhile**: orders by telephone, on paper, from the houses. Print both. The day that you need them, they are inside the server that has burned.

And a plan is like a copy: until somebody tries it, it is a hope. From cheap to expensive:

1. **Around a table** (*tabletop*): somebody tells a story, and each one says what they would do. One hour.
2. **A walk**: go through the steps in front of the machines, without touching.
3. **A real recovery, apart**: like yours today, in another machine.
4. **Switch off** the real thing. Only when the other three are boring.

[[drill]]

## What you can do now

You know the two numbers that have to be asked before the fire. You can tell a good copy from one that says OK, bring it back, and make a program that does not lie to you. And you know where the copies have to live so that neither a fire nor a person takes them all.

Do it at home too: one copy of what you would cry for, on a disk that is not always plugged in. And open one file of it, today.

Write your five lines in the notebook. All this began with an air conditioner that nobody had written down as a risk. Who writes those lists, and why they are worth something, is in **The Paper That Works**. (And how the exams call the offices, the copies and the times of today is in **The Words of the Exam**.)
