## Do not touch anything yet

**Digital forensics** answers the question *what happened in this device?*, in a way that another person can check. The second half is what makes it special: a discovery that nobody can check is only an opinion.

So there are three rules before you look at anything:

1. **Start with what disappears first.**
2. **Work on a copy**, never on the original: only opening a file can already change its dates.
3. **Write everything down:** who, when, what, and the hash.

| Lives a very short time | Lives longer | Lives a long time |
|---|---|---|
| memory, network connections | disk | paper, backups |

[[volatile]]

## The chain of custody

An **image** is a complete copy of a disk, byte by byte, in one file: with its empty parts too. `usb.img` is the image of a USB stick.

Press **Start machine**.

```run
cd ~/case
ls -l
```

Before anything else, calculate the hash of the image, with the command of **Hashes, Keys and Certificates**.

[[hash]]

The **chain of custody** is the list of everybody who has had the evidence. Each person checks the hash when they receive it.

[[tampered]]

## Deleting does not delete

A disk is like a book with an index:

```
 INDEX                          PAGES
 notes.txt   → page 3           page 3: Buy batteries for the lamp…
 plan.txt    → page 4           page 4: Meeting point…

 after deleting plan.txt:

 notes.txt   → page 3           page 3: Buy batteries for the lamp…
 ~~plan.txt~~  (free)           page 4: Meeting point…   ◄── still there!
```

Deleting only marks the page as free. The content stays until another file needs that space. That is why, when something important is deleted by mistake, you stop using the disk immediately.

(Modern SSD disks are different: they clean the free pages by themselves after a while, so there it is often too late.)

## Reading the image

The **Sleuth Kit** is a set of tools that read an image without changing it. `fls` lists its files, also the deleted ones:

```run
fls usb.img
```

Each line looks like this:

```
r/r 6:      letter.txt
r/r * 8:    _etter2.txt     ◄── the * means deleted
    └─ the number of the file
```

- `r/r` is a normal file. The lines with a `$`, such as `$MBR`, are parts of the disk itself, and *Volume Label* is the name of the stick: leave them.
- On this kind of disk, deleting usually erases the first letter of the name.

With the number, you can see what is inside a file:

| Command | What it does |
|---|---|
| `icat usb.img 6` | prints the content of file number 6 |
| `icat -r usb.img 8` | the same, for a deleted file (*recover*) |

[[deleted]]

## The name is only a label

The ending of a name (`.jpg`, `.pdf`) is a promise that nobody checks. What a file really is, is written in its first bytes, the **magic number**. A JPEG photo starts with `FF D8 FF` in hexadecimal, and a ZIP starts with the letters `PK`. The command `file`, from **Safe Dissection**, looks at those bytes.

First take **all** the files out of the image. This leaves them in the folder `out`:

```run
tsk_recover -e usb.img out
ls out
```

[[disguise]]

## What the disk knows about a file

A disk also keeps the dates of each file. `istat usb.img 6` shows everything that it knows about file number 6. The numbers are the ones of `fls`.

Be careful with the time. A USB stick like this one keeps the time of the computer that wrote the file, and does not say which clock it was. The `(UTC)` that you will see is only what `istat` supposes.

[[when]]

## What was in the memory

Everything that is open is in the memory: addresses, parts of documents, sometimes passwords. A lot of it has never been written to the disk.

`memory.raw` is a piece of the memory of a laptop. It is binary, so use `strings`, as in **Safe Dissection**.

> This file is small and made for the lesson. A real memory image takes several gigabytes, and people use a tool called **Volatility** to list the programs and connections. The idea is the same.

[[memory]]

## Close the case

Calculate the hash of `usb.img` once more. Is it the same as at the beginning? Then you have done it well.

[[copy]]

## What you can do now

You can receive a device, keep it safe, recover what was deleted, uncover a disguised file, and explain why your work can be trusted.

Before you give or sell an old USB stick, remember this room.

Write your five lines in the notebook. Next comes **The Worst Morning**: an attack that is still happening while you read.
