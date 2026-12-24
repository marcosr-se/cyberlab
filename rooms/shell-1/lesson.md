## Why a terminal?

Most servers have no screen, no mouse and no windows. You talk to them by typing. That is true when you defend a server, and also when you attack one.

What you type is a **command**. The program that reads it is called the **shell**: it runs the command and shows the result.

**Press Start machine.** When it is ready, a terminal opens beside this page, with a line like this one:

```
student@target:~$
   │       │   │└─ the shell is waiting for you
   │       │   └── the folder you are in ("~" is your home)
   │       └────── the machine
   └────────────── the user you are
```

That line is the **prompt**. Click on the terminal, type after the prompt and press **Enter**.

[[who]]

## Where am I?

Files live in folders, and folders live inside other folders. In Linux everything hangs from one single folder, called `/` (the **root**).

```
/
├── etc          settings
├── var          things that change, such as records
└── home
    └── student  ◄── your home, also written "~"
        ├── notes
        │   ├── monday
        │   └── …
        ├── welcome.txt
        └── …
```

A **path** is the way to a file: `/home/student/welcome.txt`. Start at the root, go into `home`, go into `student`, and there it is.

| Command | What it does | Name comes from |
|---|---|---|
| `pwd` | says which folder you are in | print working directory |
| `ls` | lists what is here, with the folders in blue | list |
| `cat welcome.txt` | shows what a file says | concatenate |

Examples like these two are buttons. One click writes the command in the terminal, and you press Enter:

```run
ls
cat welcome.txt
```

[[where]]

## When the terminal gets stuck

Some commands wait for you to type more. It looks broken, but it is not. Try `cat` without the name of a file:

```run
cat
```

There is no prompt, because `cat` is waiting for text. Press **Control+C**: it stops the command and brings the prompt back. The button **Stop**, below the terminal, does the same.

Remember it: this key gets you out of almost anything. To copy text from the terminal, select it and press Cmd+C. Cmd+V pastes, here too. On Windows and Linux, they are Control+C, with the text selected, and Control+V.

## Moving around

`cd` (*change directory*) takes you to another folder:

| You type | You go |
|---|---|
| `cd notes` | into `notes`, which must be inside the folder you are in |
| `cd ..` | one folder up |
| `cd /etc` | to that folder, from anywhere |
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

## Paths and shortcuts

A path can start in two places:

| Path | It starts |
|---|---|
| `/home/student/notes/monday` | at the root, because of the first `/`. It works from anywhere |
| `notes/monday` | in the folder where you are. This one works from your home |

With a path you can look inside a folder without going into it. And `*` means *anything*: `*.txt` is every name that ends in `.txt`. Go home with `cd`, and try:

```run
ls notes
cat notes/monday/report.txt
ls *.txt
```

**Two keys that save time.** **Tab** finishes names for you: type `cat wel` and press Tab. The **up arrow** brings back your last command.

[[walk]]

## Options, and files that hide

Most commands accept **options**. They start with a dash and change what the command does:

| You type | You get |
|---|---|
| `ls -l` | a long list, with the size, the owner and the date |
| `ls -a` | **a**ll files, including the hidden ones |
| `ls -la` | both things |

Some options are a whole word, with two dashes: `ls --all` is the same as `ls -a`.

A file is **hidden** when its name starts with a dot, such as `.bashrc`. It is not protected. `ls` just does not mention it, to keep the list short. Attackers like these names for that reason, and defenders look there first.

You will see two odd names: `.` is this same folder and `..` is the one above. The files `.bashrc`, `.profile`, `.bash_logout` and `.bash_history` are normal.

Nobody remembers every option. `man` (*manual*) explains almost any command. Move with the arrows and press `q` to leave:

```run
man ls
```

[[hidden]]

## Names with spaces

The shell uses spaces to separate things. So this fails:

```
student@target:~$ cat shopping list.txt
cat: shopping: No such file or directory
cat: list.txt: No such file or directory
```

It looked for two files, `shopping` and `list.txt`. Quotes say *this is all one thing*:

```
student@target:~$ cat "shopping list.txt"
Milk, bread, batteries for the lamp.
```

- `ls` shows these names between quotes. The quotes are not part of the name.
- The Tab key writes `\` before each space. It means the same as the quotes.
- If you forget the second quote, the next line starts with `>`: the shell is waiting for the rest. Press Control+C and start again.

Remember this detail. In a later room, a program that confuses data and commands will let you into a server.

[[spaces]]

## Reading a long file

A **log** is a file where a program writes what happens, one line at a time. Logs can have millions of lines, so nobody reads them from top to bottom.

| You type | You see |
|---|---|
| `head station.log` | the first 10 lines |
| `tail station.log` | the last 10 lines |
| `less station.log` | all of it, page by page. Press `q` to leave |

```run
head station.log
less station.log
```

## Finding a line among thousands

`grep` shows only the lines that contain a text:

```
grep   humidity   station.log
 │        │          └─ where to look
 │        └──────────── what to look for
 └───────────────────── the command
```

It cares about capital letters: `error` and `ERROR` are different. `grep -i` ignores that difference.

`^` means *at the beginning of the line*. Look for what happened at 02:14, in two ways:

```run
grep 02:14 station.log
grep "^02:14" station.log
```

The first one also finds `03:02:14`, which is another moment. The second one only finds the lines that start with that time.

[[grep]]

## Joining commands

This is the most powerful idea in the room. Each command does one small thing. The **pipe**, `|`, sends the output of one into the next:

```
 station.log ──► grep rain ──►  only lines   ──► wc -l ──► a number
                                with "rain"
```

`wc -l` counts lines. How many times does the log talk about the rain?

```run
grep rain station.log | wc -l
```

[[errors]]

[[pipe-why]]

## Counting repeated things

Here is the question behind half of the investigations in security: *which one appears the most?* Which address, which user, which page.

Three more commands:

| Command | What it does |
|---|---|
| `sort` | puts lines in order. `sort -n` goes by number, and `-r` turns the order around |
| `uniq -c` | joins equal lines **that are together** and says how many there were |
| `head -1` | keeps only the first line |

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

Now you, with `visitors.txt` and the pipe. Build the line one step at a time: run the first command, look at the result, press the up arrow and add the next one.

[[top]]

## Making and moving files

| You type | It does |
|---|---|
| `mkdir box` | makes a folder |
| `cp welcome.txt box` | copies a file into that folder |
| `mv old.txt new.txt` | gives a file another name, or moves it to a folder |
| `rm new.txt` | deletes a file. There is no bin: it is gone |

`echo` writes a text on the screen. With `>`, the output of any command goes to a file instead:

| Symbol | What happens to the file |
|---|---|
| `>` | it is made again: **what it had is deleted** |
| `>>` | the new lines go at the end |

Try them in this order, from your home:

```run
mkdir box
cp welcome.txt box
echo "The lamp is on" > box/lamp.txt
echo "The lamp is off" >> box/lamp.txt
cat box/lamp.txt
mv box/lamp.txt box/light.txt
rm box/welcome.txt
ls box
```

[[files]]

## Searching the whole machine

`grep` looks **inside** files. `find` looks **for** files:

```
find   /home/student   -name  report.txt
 │          │             └─ the name you want
 │          └─────────────── where to start; it also enters every folder below
 └────────────────────────── the command
```

```run
find /home/student -name report.txt
```

If you start at `/`, you search the whole machine. You will not have permission to open some folders, and `find` will complain about each one.

Every command has two outputs: number 1 for results and number 2 for errors. `2>` sends the errors somewhere else, and `/dev/null` is a hole where things disappear. So `2>/dev/null` at the end means *do not show me the errors*.

[[find]]

## What you can do now

You can enter a machine you do not know, move around it, and find a file or a line in seconds. Every room from here on uses this.

Write your five lines in the notebook. Next comes **Who Can Do What**: why some of those folders did not let you in.
