## Write it once, use it a hundred times

In **First Shell** you gave orders one by one. The shell is also a programming language. A file with orders is a **script**, and it is how people who look after machines avoid doing the same thing twice.

You already know Java, so most of this is a new way of writing ideas that you have.

Press **Start machine**.

## Variables

```
name=Ada              String name = "Ada";
echo "Hi, $name"      System.out.println("Hi, " + name);
```

Two rules that surprise everybody:

- **No spaces around the `=`.** With `name = Ada`, the shell looks for a program called `name`.
- You write `$` to **use** the value, and not to give it one.

There are no types. Everything is text.

`$( )` runs an order and keeps what it prints:

```
today=$(date)
lines=$(wc -l < station.log)
```

## Two kinds of quotes

| You write | The shell | Result |
|---|---|---|
| `"Hi, $name"` | puts the value in its place | `Hi, Ada` |
| `'Hi, $name'` | does not touch anything | `Hi, $name` |

[[quotes]]

## Did it go well?

When an order finishes, it leaves a number: the **exit code**. It is `0` if everything went well, and any other number if something failed. There are many ways to fail, and only one to go well.

You do not see it, but you can use it:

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

(`-q`, *quiet*, tells `grep` not to print: here you only care about its exit code.)

## Repeating: for

```
for i in $(seq 1 5); do echo "turn $i"; done
```

It is the `for (int i = 1; i <= 5; i++)` of Java. `do` and `done` do the job of the braces.

[[door]]

You have just tried 500 keys in a second. That is called **brute force**, and it is why short passwords are not enough.

## Reading a file line by line

A `for` cuts the text at each space. When a line has several words, use `while read`:

```
while read -r line; do
  echo "I have read: $line"
done < people.txt
```

`<` is the opposite of the pipe's exit: it feeds the file into the loop. `-r` tells `read` not to change anything in the text.

## Asking questions

Square brackets check something and leave the answer in the exit code. **The spaces inside are compulsory.**

| Check | True when |
|---|---|
| `[ -f "$x" ]` | the file `x` exists |
| `[ -d "$x" ]` | the folder `x` exists |
| `[ "$a" = "$b" ]` | the two texts are equal |
| `[ "$n" -gt 5 ]` | the number is greater than 5 (`-lt` is less, `-eq` is equal) |

[[missing]]

## Your first script

Create a file with `nano`, a simple editor:

```
nano hello.sh
```

Write this in it:

```
#!/bin/bash
echo "Hello, $1"
```

| Keys | It does |
|---|---|
| Control+O, then Enter | saves |
| Control+X | leaves |

The first line says which program has to read the file. `$1` is the first thing that you write after the name of the script, like `args[0]` in Java. `$2` is the second one.

To run it, give it permission first, as you did in **Who Can Do What**:

```
student@target:~$ chmod u+x hello.sh
student@target:~$ ./hello.sh Ada
Hello, Ada
```

[[count]]

[[why-quotes]]

## One small helper: awk

`awk '{print $2}'` prints the second word of each line. It does not mind how many spaces there are in between:

```
   23 wind   ──►  awk '{print $2}'  ──►  wind
```

Here the `$2` belongs to `awk`, and it is not the one of the script. That is why it goes between single quotes: so that the shell does not touch it.

[[worst]]

## What you can do now

You can turn a chain of orders into a tool with a name. In the next rooms, whenever you type something for the third time, write a script.

Write your five lines in the notebook.
