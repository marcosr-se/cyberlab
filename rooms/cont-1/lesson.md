## It works on my computer

You finish a program, and it works. Then somebody else starts it: another Java, another folder, a library that is missing. The answer of the last ten years is to send the program **with everything around it**:

```
 ┌─ an image ──────────────────────────┐
 │ your program                        │
 │ its libraries                       │      docker run       ┌─ a container ─┐
 │ Java                                │   ───────────────►    │ it is running │
 │ the folders and tools of a Linux    │   (as many as you     └───────────────┘
 └─────────────────────────────────────┘       want)
```

You already know the two words, with other names:

| Docker | Java |
|---|---|
| an **image** | a class: it is written once, and it does not change |
| a **container** | an object: `docker run` is the `new`, and each one has its own life |

It is comfortable, and that is why it is everywhere. It is also easy to believe that a container is a small computer with walls of stone. This room is about what it really is.

## You are inside one

Press **Start machine**. In all these rooms, your machines have been containers. Look around:

```run
head -2 /etc/os-release
ps aux
```

The folders are the ones of Debian. And the processes start at number 1, and there are very few. On a whole Linux, number 1 is `systemd`, and there are hundreds.

Now ask for the **kernel**. It is the centre of Linux: the only part that touches the disk, the memory and the network. All the other programs have to ask it:

```run
uname -r
```

That is not from Debian. It is the kernel of the computer that is outside, and **all its containers share it**. On a Mac or on Windows, that computer is a small Linux that Docker starts for you.

```
     virtual machines                     containers
 ┌────────┐  ┌────────┐             ┌────────┐  ┌────────┐
 │program │  │program │             │program │  │program │
 │folders │  │folders │             │folders │  │folders │
 │KERNEL  │  │KERNEL  │             └───┬────┘  └───┬────┘
 └───┬────┘  └───┬────┘             ┌───┴───────────┴────┐
 ┌───┴───────────┴────┐             │   ONE KERNEL       │
 │   the computer     │             │   the computer     │
 └────────────────────┘             └────────────────────┘
```

So a container is **a normal process**. From outside it is one more line of `ps aux`. The kernel only gives it another view of things.

[[kernel]]

## The boxes that are not boxes

Look again at the left side of the drawing. The program that shares one computer among several **virtual machines** is the **hypervisor**. With it, the disk, the network card and the switch (the box that joins the cables) stop being things that you can touch. They are **virtualized devices**, and each one is a door:

| Virtual thing | What goes wrong | What you do |
|---|---|---|
| the panel of the hypervisor | whoever gets in has **all** the machines at once: switch off, copy, delete | a network only for IT, and a second factor |
| the **virtual switch** | two machines talk inside the computer, and the firewall outside never sees it | separate networks and rules inside too |
| a machine that nobody remembers (**VM sprawl**) | it was *for a test*, in 2022. It has no updates and no owner | a list, with a name and a last day |
| the wall between machines | through a flaw, somebody goes from one of them to the computer that holds them all (**VM escape**) | update the hypervisor first |

The wall of a virtual machine is thicker than the one of a container, because each machine has its own kernel. But it is a program too.

## What the walls are made of

If it is only a process, what stops it? Three things, and all of them are work of the kernel:

| Wall | It decides | Its name in Linux |
|---|---|---|
| **The view** | what you can see: your own processes, files, network | *namespaces* |
| **The powers** | what root can do | *capabilities* |
| **The limits** | how much you can use: memory, processor, processes | *cgroups* |

**The view.** Each line of this list is one thing that you see in your own way: `mnt` is the files, `net` the network, `pid` the processes. `/proc/self` means *the process that is asking*:

```run
ls -l /proc/self/ns
```

**The powers.** Root can do everything, so Linux has cut *everything* into 41 pieces. Docker gives 14 of them to a container. The clock is not one of those, because there is only one clock for everybody. Try it as root:

```
root@target:~# id
root@target:~# date -s 12:00
date: cannot set date: Operation not permitted
```

You are root, and the answer is no. The powers of a process are in one line, `CapEff`. Each piece is one bit. You do not have to read the number: look at who has only zeros.

```
root@target:~# grep CapEff /proc/self/status
student@target:~$ grep CapEff /proc/self/status
```

**The limits.** How many bytes of memory does this machine have for itself? The second half is for computers with an older Linux:

```run
cat /sys/fs/cgroup/memory.max || cat /sys/fs/cgroup/memory/memory.limit_in_bytes
```

[[walls]]

## Why they are not walls

Three walls, and one kernel behind all of them. That has two consequences:

- **A flaw in the kernel, or in the program that puts up the walls, is a flaw in all the containers.** That program is called `runc`, and almost everybody uses it. In November 2025 it had three flaws of this kind. The repair was an update, for whoever made it.
- **The root of a container is the same number 0 as the root of the computer.** Docker can change that, but it does not do it by itself. If one day a wall falls, it matters a lot who was behind it.

So a container keeps things in order, and it stops a lot. But nobody should give it more than it needs. The rest of the room is that: **what goes in, and what you give to it**.

## A recipe, line by line

An image is made from a text file, the `Dockerfile`. This one is of another program of Lantern:

```
FROM registry.lantern.example/java:21-jdk      start from this image, which already has Java
WORKDIR /news                                  from here on, work in this folder
COPY src src                                   from your folder into the image
RUN javac -d classes src/News.java             run this now, while the image is made
CMD ["java", "-cp", "classes", "News"]         and this later, when a container starts
```

`docker build` follows it from top to bottom. Each line that changes a file leaves a **layer**: only what that line has changed.

```
   RUN javac …        + classes/News.class
   COPY src src       + src/News.java
   WORKDIR /news      + the folder
   FROM …             + Debian and Java            (these are layers too)
```

They are like transparent sheets, one on top of another. You look from above and see one single drawing. And one rule explains everything that comes next: **when a sheet is finished, nobody touches it again.**

This is a piece of another recipe:

```
COPY price.key .
RUN ./get-prices.sh price.key > prices.csv
RUN rm price.key
```

[[predict]]

Do not believe the answer. Open an image and look.

## Open an image

`docker save` writes an image to a file, to take it to another computer. A colleague has done it with the shop of Lantern:

```run
ls -l shop-image.tar
```

A **tar** is many files put together in one. Two options are enough:

| Command | It does |
|---|---|
| `tar -tf FILE` | lists what is inside |
| `tar -xf FILE -C FOLDER` | takes everything out, into that folder |

```run
mkdir image
tar -xf shop-image.tar -C image
ls image image/blobs/sha256
```

What are those names? Compare them with this:

```run
sha256sum image/blobs/sha256/* | head -3
```

Each piece has its own hash as its name. If somebody changes one letter, the name is not true any more. You will use this in a moment.

The list is in `manifest.json`: first `Config`, and then the layers, from the bottom to the top:

```run
python3 -m json.tool image/manifest.json
```

**`Config`** has the notes of the image. One of them is its history, with the line that made each layer. Write its name in place of CONFIG. With the first three letters and the Tab key, the terminal writes the rest:

```
python3 -m json.tool image/blobs/sha256/CONFIG | grep created_by
```

`ENV`, `EXPOSE` and `CMD` are only notes: they leave no layer.

**Each layer** is another tar, with the files of that line. `tar -tf` and `tar -xf` work with them too. In this image, the files of Debian and Java are empty, to make it small. The rest is as Docker writes it.

## Deleted is not gone

If nobody can touch a sheet, how does a line delete a file? It puts a mark on top. The mark is an empty file with the name of the other one and `.wh.` before it, from *whiteout*, the white paint for mistakes:

```
 layer 9     app/.wh.old.txt        "from here up, do not show old.txt"
 layer 4     app/old.txt            ◄── and here it still is
```

Whoever starts the container does not see the file. **Whoever opens the image does**, and an image travels: to a store, to the computers of the company, sometimes to the whole internet.

[[secret]]

Two things have to be done now, and in this order:

1. **Change the key.** You have just seen why: nobody knows how many copies of the image there are.
2. **Never put it in a layer again.** A build can receive a file only for one line, and leave nothing behind:

```
docker build --secret id=news,src=news.key .            the computer that makes the image gives it

RUN --mount=type=secret,id=news  ./read-news.sh /run/secrets/news > news.txt
    └─ for this line only, the file is there ──────► /run/secrets/ and the id
```

Many people try with `ARG` or `ENV`, a variable. It does not work: the variables stay written in the notes of the image, and you know how to read them.

## Which Java is it today?

`FROM` says which image you start from. After the `:` comes the **tag**. It looks like a version, but it is only a label, and the owner can put it on another image tomorrow:

```
 March       java:latest ──► Java 21
 today       java:latest ──► Java 25        the same Dockerfile, another program
 tomorrow    java:latest ──► ?              also if somebody steals the account of the store
```

If you write no tag, you get `latest`. What does not move is the **digest**, the hash of the image. You can write both. The tag is for people, and Docker obeys the digest:

```
FROM registry.lantern.example/java:21-jdk@sha256:9f2c…          (64 letters and numbers, without a space)
```

These are the images of the company, this morning. Look at which two have the same digest:

```run
cat shop/images.txt
```

Something that does not move does not get repairs either. So a machine proposes the new digest every week and a person says yes, as with the libraries in **Code You Did Not Write**.

## Who are you in there?

If a Dockerfile says nothing, the program runs as **root**. You know what to do with that since **Who Can Do What**:

```
RUN useradd --system news        create a user. The option makes it one for programs, not for people
USER news                        from this line on, everything is done by that user
```

*Everything* is also the next lines of the Dockerfile. The folder of `WORKDIR` belongs to root, so the new user cannot compile in it. **First the work, and then `USER`.**

Instead of a name you can write a number that is not 0, such as `USER 10001`. Then you do not have to create anybody.

## What nobody needs

Somebody put an editor and an SSH server in the image of the shop, *to repair things quickly*. And there is something bigger that the program does not use when it runs: the compiler.

Every tool that you leave is a tool for whoever gets in. A program that nobody needs also has flaws, and you will have to update it.

The good way has two **stages**: a workshop, and what you send. The second `FROM` starts again from zero, and takes only what it asks for:

```
FROM registry.lantern.example/java:21-jdk@sha256:… AS build      ◄── the workshop, with its name
WORKDIR /news
COPY src src
RUN javac -d classes src/News.java

FROM registry.lantern.example/java:21-jre@sha256:…               ◄── only this one is the image
WORKDIR /news
COPY --from=build /news/classes classes                          ◄── from the workshop to here
CMD ["java", "-cp", "classes", "News"]
```

The layers of the workshop stay on the computer that makes the image.

One more detail. `COPY . .` copies the whole folder: the notes, the old copies, the keys. If you use it, write in a file called `.dockerignore` what must not go in, one name on each line.

Now you have everything. This is the recipe of the shop, and what the shop needs:

```run
cat shop/README.txt
cat -n shop/Dockerfile
```

There is no Docker in this machine. The button reads your file and follows it line by line, as Docker would do.

[[dockerfile]]

## What you give away

A good image can still be started badly. **Docker Compose** starts several containers from one file, `compose.yaml`. For each one, it says what you give to it:

```run
cat shop/compose.yaml
```

`ports` opens a port of the computer, and `"8080:8080"` is *outside:inside*. `volumes` puts a folder or a file of the computer inside the container.

These lines exist for good reasons, and almost nobody needs them. Look at what each one gives:

| The line | What you give away |
|---|---|
| `privileged: true` | almost all the walls at the same time: the 41 powers, and the devices of the computer |
| `/var/run/docker.sock` | the telephone of Docker, and Docker is root. Whoever has it can start any container, with anything inside. With `:ro` it is the same: you can still talk |
| `- /:/server` | the whole disk of the computer: all its keys, and the files of everybody |
| `network_mode: host` | the network of the computer, also the services that only wait at `127.0.0.1` |
| `"5432:5432"` | a door for everybody who can reach the computer. The other containers of the file do not need it: they call the database by its name, `db` |

Whoever controls a program with one of the first three controls the computer. No flaw is needed for that. **You gave them the key.**

It almost always starts in the same way: something did not work, somebody found a line on a forum, and it worked.

## And what you can take away

The other half costs nothing. These are the walls that Docker can still put up, in a container of another program:

```
  news:
    build: .
    read_only: true              nobody can write a file in it, not even whoever gets in
    tmpfs:
      - /tmp                     except here, in memory
    cap_drop:
      - ALL                      not even the 14 powers
    security_opt:
      - no-new-privileges:true   and no way to win them later, with sudo or a similar program
    mem_limit: 200m              memory
    pids_limit: 40               and processes, as much as it needs
    volumes:
      - ./letters:/letters:ro    this folder, only to read
```

A program that opens a port above 1024 needs no powers at all.

It is **least privilege** again, from **Locking Down Linux**. There it was a person, and here it is a program.

[[compose]]

## One shop, or forty small ones

A compose file with two services is easy to look after. Some companies cut the shop into forty: one only knows the prices, another one only sends letters. They are **microservices**, small programs with one job that talk through the network. The opposite, all in one program, is a **monolith**.

| | Monolith | Microservices |
|---|---|---|
| A change | the whole shop goes out again | only that piece |
| Somebody gets in | they have everything | they have one piece, **if** the others do not trust it |
| Doors | a few | each piece has its own: forty to close, and forty to update |
| How the pieces talk | inside the memory | through the network, where somebody may listen or pretend |

So *who are you?* is not only a question for people. *Letters* asks *prices* for something: is it really *letters*, and may it ask for that? Each service needs its own **identity**, usually a certificate that each side shows to the other, and their talk is encrypted.

*It comes from inside, so it is ours* is how one weak piece gives away the other thirty-nine.

## What did they do last night?

A container has one more sheet, on top of the ones of the image. Only this one can be written:

```
 container 1        container 2
 ┌───────────┐     ┌───────────┐
 │ its sheet │     │ its sheet │       ◄── what each one writes. When the container is deleted, it is gone
 ├───────────┴─────┴───────────┤
 │ the layers of the image     │       ◄── the same for all, and nobody changes them
 └─────────────────────────────┘
```

This gives a defender something that a normal server does not have. **You know which programs a container has, because you know its image.** If it starts another one, somebody has brought it.

Your repairs are not at work yet. This is the record of last night, with the old image. Each line is a program that has started:

```run
cd ~/night
head -4 last-night.log
```

```
2026-12-23T22:00:00Z  db-1        db      postgres  /usr/bin/pg_isready -q
└─ when               └─ container └─ image └─ user  └─ the program, and its options
```

And this file says which programs come in each image:

```run
head programs.txt
```

There are too many lines to read. As always, make a summary: how many times has each image started each program?

```run
awk '{print $3, $5}' last-night.log | sort | uniq -c
```

`awk` prints two words of each line here, the third and the fifth: the image and the program.

Do not look for the strangest name. A container that makes copies at three in the morning is doing its job. One that starts ten times in a row has a fault, and somebody has to repair it, but nobody has got in. The question is always the same: **does its image explain it?**

[[odd]]

Read the lines just before it with `grep`: there you have how it arrived.

On real computers, a program such as **Falco** watches this live, and one of its rules is exactly this one: a program that was not in the image.

## Is it clean now?

Your colleague wants to go home. What does each command do with the top sheet?

| Command | What happens |
|---|---|
| `docker restart shop-1` | the same container, with the same sheet |
| `docker rm`, and then `docker run` | a new container from the image, with an empty sheet. The old one is lost |
| `docker diff shop-1` | nothing changes. It lists what is in the sheet: what has been added, changed and deleted |

[[restart]]

## And this lab?

You have been in containers of Cyberlab for weeks, and you have attacked some of them. Who protects your computer from them? Now you can read the answer.

Cyberlab is an open project. On your own computer, open its folder and the file `lab.js`, or find it at `github.com/marcosr-se/cyberlab`. Look for two functions, `networkArgs` and `runArgs`: they are the words that come after `docker`.

| What you will see | Why |
|---|---|
| no `--privileged`, and no `-v` for the volumes | the machines see no file of yours |
| `--internal`, in the network | they cannot go out: not to the internet, and not to the other computers of your house |
| `gateway_mode_ipv4=isolated` | they cannot reach your own computer either |
| `--memory` and `--pids-limit` | a loop without end fills a container, and not your computer |

And also what is **not** there. There is no `--read-only` and no `--cap-drop`, and in some rooms you are root. The rooms need it: you write files, you use `sudo` and SSH. It is a decision, and the other walls are there because of it.

There is even a test, *machines are isolated by construction*, in `tools/lab.test.js`. If somebody writes `--privileged` in a hurry one day, it fails. **That is how a good decision lasts.**

[[cyberlab]]

## What you can do now

You can say what a container is, and what it is not. You can open an image and find what somebody believed that they had deleted. You can write a Dockerfile that takes little inside, and start it with only what it needs. And you know how to ask a container if it is still itself.

For your portfolio, take one Dockerfile of your own and do the same four repairs. Two lines before and two lines after say more than a certificate.

Write your five lines in the notebook. If you have not done it yet, go to **Someone Else's Computer**: the computer under all these containers is almost always rented. And how all this is written when there are hundreds of containers is in **Buildings Written in a File**.
