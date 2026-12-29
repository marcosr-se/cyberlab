## Somebody has read the salaries

Thursday morning. In the kitchen, somebody knows how much Leo earns. Vera is furious: only she works with that file. She asks you one thing: **who opened it last night?**

`ls -l` says who *may* open it. The history of the shell can be deleted by its owner. You need something that writes down what happened, and that nobody can turn off from their own account.

This room gives Linux that memory. Then it closes four small doors that nobody was looking at:

```
  it takes notes       auditd              who did what
  it puts limits       AppArmor            what a program may touch
  it asks at the door  PAM                 how you log in
  it keeps old things  updates, libraries, groups
```

Press **Start machine**. You are the administrator of the machine `files`:

```run
cat NOTES.txt
ls -l /srv/people
```

## A notebook inside the kernel

Every program asks the **kernel** for everything: to open a file, to start another program, to use the network. You saw these requests in **One Command Too Many**, every time that a program started another one. They are called **system calls**.

So the kernel is the best place for a notebook. It is called **audit**, and it has three parts:

| Part | What it does |
|---|---|
| rules | say what is written down |
| `auditd` | a service that saves the lines in `/var/log/audit/audit.log` |
| `ausearch`, `aureport` | search in it, and count |

*(A container does not have its own kernel, so the notebook cannot be alive here. We have written the log with the format of a real one. The case is invented, and the two programs that read it are the real ones.)*

You never work on the original. This is a copy, and these are the first two lines:

```run
head -2 audit.log
```

One thing that happens is an **event**, and it has several lines: `SYSCALL` (who and what), `CWD` (in which folder), `PATH` (which file) and `PROCTITLE` (the command, in hexadecimal). The number after the `:` is the same in all of them.

In the first line, these are the words that matter:

| Word | What it means |
|---|---|
| `success=yes` | the kernel said yes. With `no`, somebody tried |
| `uid=` | whose permissions the program uses **now** |
| `auid=` | who **logged in**, at the beginning |
| `tty=` | the terminal. `(none)`: nobody was in front |
| `comm=` | the program |
| `key=` | the label that the rule puts, to find it later |

The jewel is `auid`, the *audit user id*. You log in as Leo and it says Leo. Then you use `sudo`, or `su` with the password of a friend, and `uid` changes. **`auid` does not change.**

And if nobody logged in? A service that starts with the machine has the strange number `4294967295`. It means **unset**.

## Ask the notebook

`aureport` counts. `ausearch` searches. With `-if` you tell them which file to read, and `-i` (*interpret*) changes numbers into names:

```run
aureport -if audit.log -k --summary
ausearch -if audit.log -k sudoers -i
```

There is one event with the key `sudoers`. Read it from below: Ada (`auid=ada`), as root (`uid=root`), from the terminal `pts1`, wrote a file. That is her work, so all is well.

With the key `people` there are many more. Keep only what you need: the file (`-f`), and then the line that says who:

```
root@target:~# ausearch -if audit.log -f salaries.csv -i | grep 'type=SYSCALL'
```

Take away what has an explanation. `NOTES.txt` says who works with that file, and `grep -v` removes lines.

[[who]]

[[through]]

Notice what would have happened without `auid`. You would have only the `uid`, and you would have accused somebody else.

And what do you do with the answer? First you tell Vera, and nobody else. The log says that somebody **opened** the file from that session. It does not say why, or who was on the chair.

## What do you write down?

Look at the rule that Tom wrote. It writes down **every** file that is opened on the machine, by anybody:

```run
cat /etc/audit/rules.d/lantern.rules
```

That is thousands of lines each minute. A rule has to be thin. This is one, in pieces:

```
-a always,exit  -F path=/srv/shop/orders.csv  -F perm=r  -F auid>=1000  -F auid!=unset  -k orders
      │                 │                        │              │                │          │
  write it, when     this file               when it is     only people     not services    its key
  the call ends                               read
```

| Piece | What it means |
|---|---|
| `-F path=` | one file. For a folder and what is inside: `-F dir=` |
| `-F perm=` | `r` read, `w` write, `x` execute, `a` change its permissions or its owner |
| `-F auid>=1000` | in Debian, the accounts of people begin at 1000 |
| `-F auid!=unset` | that strange number is bigger than 1000, too. Without this piece, all the services come in |
| `-F euid=0` | with the permissions of root |
| `-F arch=b64 -S execve` | the call that starts a program. First you say that it is a call of 64 bits |

All the `-F` of a rule have to be true at the same time. So a rule for *people who run something as root* takes the last two pieces, and the two of `auid`.

There is a short way, for files: `-w /etc/passwd -p wa -k accounts`. It writes down who writes in it, but it cannot say *only people*.

On a real machine, `augenrules --load` gives the rules to the kernel. Here you have `audit-try`, a tool of this lab. It takes your file and says what would be written:

```run
audit-try
```

[[rules]]

## A fence around each program

The notebook tells you later. A fence stops it now. The permissions that you know ask *who are you?* **AppArmor** asks another thing: *which program are you, and is this your work?*

It limits even a program that runs as root. If somebody breaks into the program that prints labels, they can touch what the labels need, and nothing else. The list is called a **profile**:

```run
cat /etc/apparmor.d/labels
```

| Line | What it means |
|---|---|
| `include <abstractions/base>` | what almost every program needs |
| `/srv/orders/*.csv r,` | it may read those files. The `*` does not enter in folders |
| `/srv/labels/out/** rw,` | read and write, there and in the folders inside |
| what is not written | **denied** |

Each line ends with a comma. And a profile has two modes:

| Mode | What it does | When |
|---|---|---|
| **complain** | it lets everything pass, and writes it down | the first weeks, to learn what the program needs |
| **enforce** | it stops it, and writes it down | always, after that |

On a real machine, `aa-status` says which profiles there are and in which mode. In Debian it comes turned on. In Red Hat and its family you have another one, **SELinux**:

| | AppArmor | SELinux |
|---|---|---|
| Where | Debian, Ubuntu | Red Hat, Fedora, Rocky |
| It looks at | the path of the file | a label that each file and each program has |
| Only writes it down | `complain` | `permissive` |
| Stops it | `enforce` | `enforcing` |
| Which mode? | `aa-status` | `getenforce` |

When the fence stops something, it leaves a line. Look for them:

```run
grep 'apparmor="DENIED"' audit.log
```

`profile` is the program, `name` is the file, and `denied_mask` is what it wanted to do. Now you have to think. Some of these lines are a program that has changed, and its fence is now too small. Another one is something that a program of labels **never** needs.

[[denied]]

And now, the fence. Your change needs one line, and `profile-try` (another tool of this lab) says what the program could do with it:

```run
profile-try
```

[[profile]]

## The other fence: SELinux

The website of Lantern lives on a Red Hat, with **SELinux** (*Security-Enhanced Linux*). Tom wrote a page in his home and moved it with `mv` to the folder of the website. The permissions are `rw-r--r--`: everybody can read it. And the website says *forbidden*.

SELinux does not look at the folder. It looks at the **label** (or *context*) of the program and of the file. `ls -Z` shows the ones of the files, and the piece that matters ends in `_t`, the **type**:

```
$ ls -Z /var/www/html
system_u:object_r:httpd_sys_content_t:s0   index.html      ◄── a page of the website
unconfined_u:object_r:user_home_t:s0       prices.html     ◄── something from a home
```

With `mv` a file keeps the label that it had. So this one still says *I am from a home*. The denial is one line of the audit log, and it begins with `AVC`:

```
type=AVC … avc:  denied  { read } for  pid=2210 comm="nginx" name="prices.html"
   scontext=system_u:system_r:httpd_t:s0           ◄── who asks: a program with the type httpd_t
   tcontext=unconfined_u:object_r:user_home_t:s0   ◄── for what: a file with the type user_home_t
   tclass=file  permissive=0                       ◄── 0: it was stopped.  1: it was only written down
```

Read it as a sentence: *a web server wanted to **read** a **file of a home**, and it was stopped*. Is it a good "no"? Yes: a website has no business in the homes. The file is the one that has the wrong label:

| What people do | What happens |
|---|---|
| `chmod 777 prices.html` | nothing. The permissions were never the problem |
| `setenforce 0` | the page works, because the **whole machine** is now in permissive mode: the fence only takes notes. A restart ends it, unless somebody also writes it in `/etc/selinux/config`. Then it stays like that for years |
| `restorecon -v prices.html` | it gives the file the label that belongs to the place where it is now. **This is the repair** |

Two lines more, from two other machines of Lantern:

```
WEB-2   denied { read } comm="nginx" name="offers.html"   scontext=…:httpd_t:s0 tcontext=…:user_home_t:s0 permissive=0
WEB-3   denied { read } comm="nginx" name="salaries.csv"  scontext=…:httpd_t:s0 tcontext=…:user_home_t:s0 permissive=1
```

`offers.html` is in the folder of the website. `salaries.csv` is in the home of Vera, and she left it with permissions that let everybody read it.

[[labels]]

## Who asks for the password?

`ssh`, `sudo` and `passwd` do not check passwords. They all ask the same helper: **PAM** (*Pluggable Authentication Modules*). Each program has a file in `/etc/pam.d`, and there are four kinds of line:

| Kind | Its question |
|---|---|
| `auth` | are you who you say? |
| `account` | may this account come in today? |
| `password` | how is a password **changed**? |
| `session` | what do I prepare when you come in, and when you leave? |

```run
grep -v -e '^#' -e '^$' /etc/pam.d/sshd
cat /etc/pam.d/common-password
```

`@include` means *put that other file here*. The second word of a line says what happens if the module says no:

| Word | If it says no |
|---|---|
| `requisite` | stop here: no |
| `required` | it will be no, but the others are asked too |
| `sufficient` | nothing happens. But if it says **yes**, you may stop here |
| `optional` | nobody listens |
| `[success=1 default=ignore]` | with a yes, jump over 1 line. With anything else, go on |

So the **order** of the lines matters. In `common-password`, `pam_unix` saves the password. If it works, it jumps over `pam_deny`, the one that always says no.

The filter for bad passwords is `pam_pwquality`, and its settings are in `/etc/security/pwquality.conf`. It goes **before** `pam_unix`. And `pam_unix` needs one more word at the end, `use_authtok`: *take the password that has passed the filter, and do not ask for another one*.

`pwscore` tries a password against those settings, without changing anything:

```run
cat /etc/security/pwquality.conf
echo "seven green lamps on the stairs" | pwscore
```

You get a number up to 100, or the reason why not. **Attention**: with an error in these files nobody can log in, and you cannot either. When you change them on a real machine, keep another terminal open as root until you have tried.

[[pam]]

One more module, for your vocabulary: `pam_faillock`. After some mistakes (`deny = 5`), it locks the account for some seconds (`unlock_time = 900`). It is good against somebody who guesses. But then anybody who writes *ada* and five bad passwords leaves Ada in the street.

That is why it always has an end, and it is not used for ever (`unlock_time = 0`). `faillock --user ada --reset` opens the account again. And for SSH there is something better, which you know: keys, and no passwords.

## Installed is not running

In the last room you repaired a website, and the old one was still in the memory. Now think of what has **never** stopped: the kernel. A flaw here is of the system itself, and not of one program that you installed: the exam calls it an **OS-based** vulnerability. Three programs of Linux have had flaws that made any user root, and all three were used by real attackers:

| What | Flaw | After the update |
|---|---|---|
| `sudo` | `CVE-2021-3156` | nothing: each `sudo` starts new |
| `pkexec`, of polkit | `CVE-2021-4034` | the same: each one starts new |
| the kernel | `CVE-2022-0847` | **restart the machine** |

The new kernel is on the disk, and the old one is working. `uname -r` says which one is working (here, the one of your own computer: a container borrows it):

```run
uname -r
```

It is the same with a library. If `libssl` is repaired, each service that was using it goes on with the old copy until it starts again. `needrestart` looks for both things. This is what it said on five machines:

```run
cat machines/README
head -20 machines/*.txt
```

| Line | What it means |
|---|---|
| `KCUR` | the kernel that is working now (*current*) |
| `KEXP` | the newest one on the disk (*expected*) |
| `SVC` | a service that has to be started again |

[[old]]

Be careful with the good news, too. *KCUR and KEXP are the same* does not mean *repaired*. Perhaps nobody has installed anything.

## Whose code is inside?

Almost no program is complete. When it starts, it looks for its **libraries**: pieces of code of other people, in files `.so`. Whoever can put a file in that place puts code **inside** the program. An auditor looks at four places:

| Place | What it is | What you want to see |
|---|---|---|
| `/etc/ld.so.conf.d/` | the list of folders with libraries | folders where only root writes |
| `LD_PRELOAD` | a variable: *load this one first* | not allowed to pass through `sudo` |
| `/etc/ld.so.preload` | the same, for all the programs | almost always, the file does not exist |
| `RPATH` | a folder written inside the program itself | a folder of the system, never `/tmp` or a home |

`LD_PRELOAD` is useful to look for errors, and any user may use it with their **own** programs. With a `sudo` program Linux ignores it, unless somebody has written `env_keep += "LD_PRELOAD"` in the rules of `sudo`. If you see that line, delete it.

Look at the first place, and at who can write in each folder:

```run
cat /etc/ld.so.conf.d/*.conf
ls -l -d /opt/*/lib
```

The first line of `ls` tells you two things: the letters, and the **owner**. The owner of a folder can always write in it, or give himself the permission.

[[library]]

## Root, with another name

In **Climbing to Root I** you looked at `sudo`. But some groups are as strong as `sudo`, and they do not write anything in its log:

| Group | What it can do | Is it root? |
|---|---|---|
| `docker` | start a container that sees the whole disk | **yes** |
| `lxd` | the same, with another program | **yes** |
| `disk` | read and write the disk directly, without looking at permissions | **yes** |
| `shadow` | read the hashes of the passwords | almost |
| `adm` | read the logs | no. But logs have secrets sometimes |

None of them is a mistake of Linux. They exist for a reason. The mistake is that somebody asked for *a small permission for Docker*, and nobody knew what they were giving.

```run
getent group docker lxd disk adm workshop
```

After the last `:` are the people. `gpasswd -d PERSON GROUP` takes one person out of one group. A session that is already open keeps the group until it is closed.

[[groups]]

## Notes that nobody can delete

One thing is missing. The notebook is on the same machine, and root can delete it. So the lines leave the machine at once, for another one that only receives. With `rsyslog` it is one line (`@@` is TCP):

```
*.*   @@logs.lantern.example:514
```

By itself, that line sends them without encryption: inside a company it is a beginning, and TLS is the next step. The lines of `auditd` need their own plugin, or an agent, such as the one that you will see in **One Place for Every Log**.

[[keep]]

## What you can do now

- Read an event of `auditd`, and tell the person who logged in (`auid`) from the account that was used (`uid`).
- Write a rule that catches people and is quiet with the services.
- Read a profile of AppArmor and a line `DENIED`, and decide if the fence is wrong or the program is.
- Read a denial of SELinux, repair a label, and know what `permissive` means before somebody tells you *we have SELinux*.
- Put a filter for passwords in PAM, in the right order.
- Find what is repaired on the disk and still old in the memory.
- Review the folders of the libraries, and the groups that are root with another name.

Write your five lines in the notebook. The next room is a machine that half of the web uses, and that somebody installed in five minutes, four years ago: **The WordPress Problem**.
