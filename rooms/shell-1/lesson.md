## Why a terminal?

Most servers have no screen, no mouse and no windows. You talk to them by typing. That is true when you defend a server, and also when you attack one.

The program that reads what you type is called the **shell**. You write an order, it runs it and shows the result.

**Press Start machine.** When it is ready, a terminal opens on this page. You will see something like this:

```
student@target:~$
   │       │   │└─ the shell is waiting for you
   │       │   └── the folder you are in ("~" is your home)
   │       └────── the machine
   └────────────── the user you are
```

That line is the **prompt**. Type after it.

[[who]]

## Where am I?

Files live in folders, and folders live inside other folders. In Linux everything hangs from one single folder, called `/` (the **root**).

```
/
├── etc          settings
├── var          things that change, such as records
└── home
    └── student  ◄── your home, also written "~"
        ├── welcome.txt
        ├── station.log
        └── notes
            ├── monday
            └── …
```

A **path** is the way to a file: `/home/student/welcome.txt`. Start at the root, go into `home`, go into `student`, and there it is.

| Order | What it does | Name comes from |
|---|---|---|
| `pwd` | says which folder you are in | print working directory |
| `ls` | lists what is here | list |
| `cat welcome.txt` | shows what a file says | concatenate |

Try the three of them.

[[where]]

## Moving around

`cd` (*change directory*) takes you to another folder:

| You type | You go |
|---|---|
| `cd notes` | into `notes`, which must be inside the folder you are in |
| `cd ..` | one folder up |
| `cd` | back home, from anywhere |

A full example. The text after `$` is what you type:

```
student@target:~$ cd notes
student@target:~/notes$ ls
friday  monday  thursday  tuesday  wednesday
student@target:~/notes$ cat monday/report.txt
Nothing to report on monday.
student@target:~/notes$ cd ..
student@target:~$
```

Look at how the prompt changes: it always tells you where you are.

**Two things that save time.** The **Tab** key finishes names for you: type `cat wel` and press Tab. The **up arrow** brings back your last order.

[[walk]]

## Options, and files that hide

Most orders accept **options**. They start with a dash and change what the order does:

| You type | You get |
|---|---|
| `ls -l` | a long list, with the size, the owner and the date |
| `ls -a` | all files, including the hidden ones |
| `ls -la` | both things |

A file is **hidden** when its name starts with a dot, such as `.bashrc`. It is not protected. `ls` just does not mention it, to keep the list short. Attackers like these names for that reason, and defenders look there first.

You will see two odd names: `.` is this same folder and `..` is the one above. The files `.bashrc`, `.profile` and `.bash_logout` are normal: every user has them.

**To learn any order**, type `man ls`. It opens the manual. Move with the arrows and press `q` to leave.

[[hidden]]

## Names with spaces

The shell uses spaces to separate things. So this fails:

```
student@target:~$ cat my file.txt
cat: my: No such file or directory
cat: file.txt: No such file or directory
```

It looked for two files, `my` and `file.txt`. Quotes say *this is all one thing*:

```
student@target:~$ cat "my file.txt"
```

Remember this detail. In a later room, a program that confuses data and orders will let you into a server.

[[spaces]]

## Finding a line among thousands

A **log** is a file where a program writes what happens, one line at a time. Logs can have millions of lines, so nobody reads them from top to bottom.

`grep` shows only the lines that contain a text:

```
grep   rain   station.log
 │      │         └─ where to look
 │      └─────────── what to look for
 └────────────────── the order
```

It cares about capital letters: `error` and `ERROR` are different. `grep -i` ignores that difference.

To look at a file without searching: `head file` shows the first 10 lines, `tail file` the last 10, and `less file` lets you move through it. Press `q` to leave `less`.

[[grep]]

## Joining orders

This is the most powerful idea in the room. Each order does one small thing. The **pipe**, `|`, sends the output of one into the next:

```
 station.log ──► grep rain ──►  only lines   ──► wc -l ──► a number
                                with "rain"
```

`wc -l` counts lines. Here is the full example, with `rain`:

```
grep rain station.log | wc -l
```

Now do the same for `ERROR`.

[[errors]]

[[pipe-why]]

## Counting repeated things

Here is the question behind half of the investigations in security: *which one appears the most?* Which address, which user, which page.

Three more orders:

| Order | What it does |
|---|---|
| `sort` | puts lines in order. `sort -n` by number, and `-r` from high to low |
| `uniq -c` | joins equal lines **that are together** and says how many there were |
| `head -1` | keeps the first line |

Look at what each step does with a short list of fruit:

```
 fruit.txt     sort         uniq -c        sort -nr
 ─────────     ─────        ───────        ────────
 pear          apple        1 apple        3 pear
 apple         kiwi         1 kiwi         1 kiwi
 pear          pear         3 pear         1 apple
 kiwi          pear
 pear          pear
```

Without the first `sort`, the three pears are not together, and `uniq` would not join them.

Build the line for `visitors.txt` one step at a time. Run the first order, look at the result, add the next one.

[[top]]

## Searching the whole machine

`grep` looks **inside** files. `find` looks **for** files:

```
find   /home   -name  report.txt
 │       │        └─ the name you want
 │       └────────── where to start; it also enters every folder below
 └────────────────── the order
```

If you start at `/`, you search the whole machine. You will not have permission to open some folders, and `find` will complain about each one.

Every order has two outputs: number 1 for results and number 2 for errors. `2>` sends the errors somewhere else, and `/dev/null` is a hole where things disappear. So `2>/dev/null` at the end means *do not show me the errors*.

[[find]]

## What you can do now

You can enter a machine you do not know, move around it, and find a file or a line in seconds. Every room from here on uses this.

Write your five lines in the notebook. Next comes **Who Can Do What**: why some of those folders did not let you in.
