## What is this program?

Somebody finds a strange file on a computer. Before deciding anything, you need answers: does it talk to somebody? Does it hide? Is it on other computers?

There are two ways to study it:

| | Static | Dynamic |
|---|---|---|
| What you do | read it **without running it** | run it in a closed machine and watch |
| Good | it cannot hurt you | you see what it really does |
| Bad | the author can hide things | if you make a mistake, it escapes |

You always start with the first one, and that is the one in this room.

> **The samples are harmless.** They are texts written for this lesson, and the dangerous parts do not exist. Even so, treat them as if they were real: look at them, and do not run them. It is a habit, and habits are made when it is easy.

Press **Start machine**.

```
cd ~/samples
ls -l
file *
```

[[static]]

## First trick: another way of writing

Many programs hide their important texts, so that a simple search does not find them. The cheapest way is one that you already know.

[[server]]

What you have found, the name of a server, is an **indicator of compromise** (IOC): something that you can look for in the other computers.

## Second trick: XOR

**XOR** is an operation with bits, written `^` in Java and in Python. It has a curious property: if you do it twice with the same key, you return to the beginning:

```
 72 ^ 33 = 105            72 is the letter H
105 ^ 33 = 72             and here is the H again
```

So a program can keep its texts as strange numbers, and recover them at the last moment with the same operation. It is **not** serious encryption: the key travels with the program. It is only a curtain.

You do not need to run the program to move the curtain. Take the two pieces of data, and write the operation yourself.

Three pieces of Python that you will need:

```python
chr(72)                               # "H"
[n ^ 33 for n in [105, 72]]           # a new list, doing something to each element
"".join(["H", "i"])                   # "Hi": joins the pieces with nothing in between
```

[[config]]

## Binary programs

A compiled program cannot be read with `cat`, but its texts are still there: messages, addresses, names of files. You know the tool for that.

[[mutex]]

## Give the family a name

Authors change small things in each copy, so the hash is different every time. But they do not write everything again. What stays the same is what identifies the **family**.

**YARA** is a tool for writing those marks. It is to files what Sigma is to records:

```
rule NameThatYouChoose
{
    strings:
        $a = "a text that is in the file"
        $b = "another one"
    condition:
        all of them
}
```

| Condition | It is true when |
|---|---|
| `$a and $b` | both are there |
| `any of them` | there is at least one |
| `2 of them` | there are at least two |

You run it against a folder, and it prints the files that match:

```
yara boat.yar family
yara boat.yar clean
```

You already know what you want from **Rules That Catch**: all of the bad ones, and none of the good ones.

[[yara]]

## And when reading is not enough?

[[run]]

## What you can do now

You can take a suspicious file, find out who it talks to, undo simple tricks, and write a rule that finds its brothers on all the computers.

Reading compiled programs in depth, with tools such as **Ghidra**, is a profession in itself. This room is its first step. Write your five lines in the notebook.
