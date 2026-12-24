## Do not touch anything yet

**Digital forensics** answers the question *what happened in this device?*, in a way that another person can check. The second half is what makes it special: a discovery that nobody can check is only an opinion.

So there are three rules before you look at anything:

1. **Start with what disappears first.**
2. **Work on a copy**, never on the original.
3. **Write everything down:** who, when, what, and the hash.

Press **Start machine**.

```
cd ~/case
ls -l
```

| Lives a very short time | Lives longer | Lives a long time |
|---|---|---|
| memory, network connections | disk | paper, backups |

[[volatile]]

## The chain of custody

An **image** is a complete copy of a disk, byte by byte, in one file: with its empty parts too. `usb.img` is the image of a USB stick.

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

The **Sleuth Kit** tools read an image without changing it:

| Order | What it does |
|---|---|
| `fls usb.img` | lists the files, including the deleted ones |
| `icat usb.img 6` | prints the content of the file number 6 |
| `icat -r usb.img 6` | the same, for a deleted file |
| `istat usb.img 6` | shows everything that is known about it: size, dates |
| `tsk_recover -e usb.img out` | takes **all** the files out and leaves them in the folder `out` |

The lines of `fls` look like this:

```
r/r 6:      notes.txt
r/r * 8:    _LAN.TXT        ◄── the * means deleted
    └─ the number that the other orders need
```

[[deleted]]

## The name is only a label

The ending of a name (`.jpg`, `.pdf`) is a promise that nobody checks. What a file really is, is written in its first bytes, the **magic number**: a JPEG photo starts with `FF D8 FF`, and a ZIP starts with `PK`.

```
file something.jpg
```

[[disguise]]

[[when]]

## What was in the memory

Everything that is open is in the memory: addresses, parts of documents, sometimes passwords. A lot of it has never been written to the disk.

`strings` takes out the texts that it finds inside any file:

```
strings memory.raw | less
```

> This file is small and made for the lesson. A real memory image takes several gigabytes, and people use a tool called **Volatility** to list the programs and connections. The idea is the same.

[[memory]]

[[copy]]

At the end, calculate the hash of `usb.img` once more. Is it the same as at the beginning? Then you have done it well.

## What you can do now

You can receive a device, keep it safe, recover what was deleted, uncover a disguised file, and explain why your work can be trusted.

Before you give or sell an old USB stick, remember this room. Write your five lines in the notebook.
