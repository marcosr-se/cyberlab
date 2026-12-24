## Write it once, use it a hundred times

In **First Shell** you gave commands one by one. The shell is also a programming language. A file with commands is a **script**, and it is how people who look after machines avoid doing the same thing twice.

You already know Java, so most of this is a new way of writing ideas that you have.

Press **Start machine**.

## Variables

| Shell | Java |
|---|---|
| `name=Ada` | `String name = "Ada";` |
| `echo "Hi, $name"` | `System.out.println("Hi, " + name);` |

Two rules that surprise everybody:

- **No spaces around the `=`.** With `name = Ada`, the shell looks for a program called `name`.
- You write `$` to **use** the value, and not to give it one.

There are no types. Everything is text.

`$( )` runs a command and keeps what it prints:

```run
times=$(grep wind station.log | wc -l)
echo "The log talks about the wind $times times"
```

## Two kinds of quotes

| You write | The shell | Result |
|---|---|---|
| `"Hi, $name"` | puts the value in its place | `Hi, Ada` |
| `'Hi, $name'` | does not touch anything | `Hi, $name` |

And with no quotes at all? The shell puts the value in its place **and then cuts it at the spaces**. If the value is `day two.txt`, a command receives two names, `day` and `two.txt`. So write `"$name"`, with double quotes, whenever the value is the name of a file.

[[quotes]]

## Did it go well?

When a command finishes, it leaves a number: the **exit code**. It is `0` if everything went well, and any other number if something failed. There are many ways to fail, and only one to go well.

You do not see it, but `$?` keeps the last one. (`-q`, *quiet*, tells `grep` not to print: here you only care about its exit code.)

```
student@target:~$ grep -q wind station.log
student@target:~$ echo $?
0
student@target:~$ grep -q snow station.log
student@target:~$ echo $?
1
```

## Deciding with && and ||

The exit code of one command can decide if the next one runs. As in Java, the second part runs only when it is needed:

```
A && B      do B only if A went well
A || B      do B only if A went wrong
```

```
student@target:~$ grep -q wind station.log && echo "there is wind"
there is wind
student@target:~$ grep -q snow station.log || echo "no snow"
no snow
```

## Repeating: for

```run
for i in $(seq 1 5); do echo "turn $i"; done
```

It is the `for (int i = 1; i <= 5; i++)` of Java, in pieces:

| Piece | What it does |
|---|---|
| `seq 1 5` | prints the numbers from 1 to 5 |
| `for i in …` | takes them one by one, and calls each one `i` |
| `do` and `done` | do the job of the braces |
| `;` | separates two commands on the same line |

[[door]]

You have just tried 500 keys in a few seconds. That is called **brute force**, and it is why short passwords are not enough.

## Reading a file line by line

A `for` cuts the text at each space. When a line has several words, use `while read`:

```
while read -r line; do
  echo "I have read: $line"
done < people.txt
```

`<` gives the file to the loop as its input, as `|` would give it the output of a command. `-r` leaves the symbol `\` as it is: always write it.

In the terminal it is easier on one line:

```run
while read -r line; do echo "I have read: $line"; done < people.txt
```

## Asking questions

Square brackets check something and leave the answer in the exit code. **The spaces inside are compulsory.**

| Check | True when |
|---|---|
| `[ -f "$x" ]` | there is a file with that name |
| `[ -d "$x" ]` | there is a folder with that name |
| `[ "$a" = "$b" ]` | the two texts are equal |
| `[ "$n" -gt 5 ]` | the number is greater than 5 (`-lt` is less, `-eq` is equal) |

They go well with `&&` and `||`:

```run
[ -f station.log ] && echo "the file is there"
[ -d station.log ] || echo "it is not a folder"
```

[[missing]]

## If, then, else

When there is more to do, `if` is easier to read. It looks at the exit code of what you write after it:

```
if [ "$n" -gt 5 ]; then
  echo "many"
else
  echo "few"
fi
```

`then`, `else` and `fi` do the job of the braces, and `fi` is `if` written backwards. On one line, with a `;` where a line ends:

```run
n=7
if [ "$n" -gt 5 ]; then echo "many"; else echo "few"; fi
```

## Your first script

Create a file with `nano`, a simple editor:

```run
nano hello.sh
```

Write this in it:

```
#!/bin/bash
echo "Hello, $1"
```

| Keys (on a Mac too, Control and not Cmd) | It does |
|---|---|
| Control+O, then Enter | saves |
| Control+X | leaves. If it asks *Save modified buffer?*, press Y and Enter |

The first line says which program has to read the file. `$1` is the first thing that you write after the name of the script, like `args[0]` in Java. `$2` is the second one.

To run it, give it permission first, as you did in **Who Can Do What**:

```
student@target:~$ chmod u+x hello.sh
student@target:~$ ./hello.sh Ada
Hello, Ada
```

[[count]]

[[why-quotes]]

## Taking one word from a line

`awk '{print $2}'` prints the second word of each line, `$3` the third, and so on. It does not mind how many spaces there are in between:

```
     23 wind   ──►  awk '{print $2}'  ──►  wind
```

This `$2` belongs to `awk`, and it is not the one of the script. That is why it goes between single quotes: so that the shell does not touch it.

When something else separates the pieces, use `cut`. `-d` says what separates them and `-f` which piece you want. The file `/etc/passwd` has one line for each user of the machine, with `:` between its pieces:

```run
head -1 station.log | awk '{print $2}'
head /etc/passwd
head /etc/passwd | cut -d':' -f1
```

## Leaving early: exit

`exit 1` ends the script at that point and leaves the exit code 1. This one stops at once if the folder does not exist:

```
#!/bin/bash
[ -d "$1" ] || exit 1
ls "$1"
```

Without `exit`, the exit code of a script is the one of its last command. To see it, run the script and then type `echo $?`.

It is only for scripts. Typed in the terminal, `exit` closes it.

[[worst]]

## What you can do now

You can turn a chain of commands into a tool with a name. In the next rooms, whenever you type something for the third time, write a script.

Write your five lines in the notebook. Next comes **Talking to Machines**: leaving this computer and finding others.

Your scripts live inside this machine: they are lost when you press **Reset** or **Turn off**, or start another room. Copy the ones that you want to keep into your notebook.
