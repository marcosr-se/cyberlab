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

[[static]]

## Three samples

Press **Start machine**, and look at what you have. `file` says what each thing really is: it looks at the content, and not at the name.

```run
cd ~/samples
file *
```

- `update.sh` is a script for the shell, and `invoice.py` is Python. You can read both with `cat`.
- `viewer.bin` is a compiled program: `PE32+` is the format of the programs for Windows.
- `family` and `clean` are folders, for the end of the room.

## First trick: another way of writing

Many programs hide their important texts, so that a simple search does not find them. The cheapest way is one that you already know: **Base64**, from **Hashes, Keys and Certificates**. For a text that you have copied, you used `echo "TEXT" | base64 -d`.

[[server]]

What you have found, the name of a server, is an **indicator of compromise** (IOC): something that you can look for in the other computers.

## Second trick: XOR

**XOR** is an operation with bits, written `^` in Java and in Python. It has a curious property: if you do it twice with the same key, you return to the beginning:

```
 72 ^ 33 = 105            72 is the letter H
105 ^ 33 = 72             and here is the H again
```

So a program can keep its texts as strange numbers, and recover them at the last moment with the same operation. It is **not** serious encryption: the key travels with the program. It is only a curtain.

## Move the curtain

You do not need to run the program. Take its two pieces of data, `key` and `settings`, to a file of yours, and write the operation yourself.

Three pieces of Python that you will need:

```python
chr(72)                               # "H"
[n ^ 33 for n in [105, 72]]           # a new list, doing something to each element
"".join(["H", "i"])                   # "Hi": joins the pieces with nothing in between
```

[[config]]

## Binary programs

A compiled program cannot be read with `cat`, but its texts are still there: messages, addresses, names of files. `strings` takes them out of any file:

```run
strings viewer.bin | less
```

There is noise too: bytes that look like letters by chance. With `-n 14`, `strings` only shows the texts of 14 characters or more.

[[mutex]]

## Papers that do things

Not everything that is dangerous is a program. *It is only a document* is what people say just before.

**A PDF** can carry more than pages. Inside, each thing has a word that starts with `/`:

| Word | What it is |
|---|---|
| `/URI` | a link. Something happens only if you press it |
| `/EmbeddedFile` | another file, inside this one |
| `/JavaScript` | a small program |
| `/OpenAction` | something that is done **when the document opens** |

**RTF** (*Rich Text Format*) is an old kind of document that Word opens. It cannot have **macros**, the small programs of Word that ask you before they run, and so people trust it. But it can carry an **object**: a piece of another program, that Word loads to show the page. If that piece has a flaw, opening the document is enough, and nobody asks you anything. In the text of the file you see it as `\object` and `\objdata`.

How do you look at one of these safely?

1. `file` first. An RTF often comes with the name `.doc`, and `file` says *Rich Text Format*.
2. `strings`, and look for the words of the table. If they are not there, it is not a proof: a PDF can have pieces that are compressed, and `strings` does not see inside.
3. If you have to read it, open it in a separate machine with no way out.

For everybody else: the office programs up to date, and the **Protected View** of Word, which opens what comes from outside only for reading. Do not press *Enable Editing* to see it better. And if nobody in the company uses RTF, the mail can stop it at the door.

This is what `strings` has found in five documents of this morning:

| | File | Words inside |
|---|---|---|
| **A** | `catalogue.pdf` | `/URI` |
| **B** | `offer.pdf` | `/OpenAction` `/JavaScript` |
| **C** | `order.doc`, and `file` says *Rich Text Format* | `\object` `\objdata` |
| **D** | `minutes.pdf` | none of them |
| **E** | `contract.pdf` | `/EmbeddedFile` |

[[paper]]

## A mark for the family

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

`yara RULE FOLDER` prints the files of the folder that match. You already know what you want from **Rules That Catch**: all of the bad ones, and none of the good ones.

[[yara]]

## And when reading is not enough?

Sometimes you have to see the program moving. Think about the table at the beginning before you answer.

[[run]]

That closed machine is a **sandbox**. It is a box where a program can do what it wants, and nothing outside notices. You use one in two ways:

| | Example | What it gives you |
|---|---|---|
| **to study** a stranger | a virtual machine only for this. The email filter also has one: it opens each attachment there before you receive it | a list of what it did: files, programs, addresses |
| **to live with** a program every day | each tab of the browser, each app of a phone | if that program is attacked, the rest is still closed |

A box to study in has rules:

1. It has nothing of value, and no road to the office. If the program needs to *see* an internet, you give it a false one.
2. You take a **snapshot** (a photo of the whole machine) before, and you go back to it after.
3. A public website that runs files for you may show them to everybody. An invoice with names does not go there. Look for its **hash** first: that tells nobody anything.

And a quiet box is not a proof. Some programs notice that nobody moves the mouse, or wait for an hour, and do nothing. Then you go back to reading.

## What you can do now

You can take a suspicious file, find out who it talks to, undo simple tricks, look inside a document without opening it, and write a rule that finds its brothers on all the computers.

Reading compiled programs in depth, with tools such as **Ghidra**, is a profession in itself. This room is its first step.

Write your five lines in the notebook. Next comes **What the Disk Knows**: how to recover what somebody deleted.
