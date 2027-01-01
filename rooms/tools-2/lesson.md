## Somebody has a laptop

In **Names in the Night** the programs were outside. Now somebody has one account and one laptop of Lantern, and it is not a very good account. What do they want? Always the same three things: **another password**, **another machine**, and **to stay**.

For each one there are programs with famous names. An antivirus knows many of them, so they arrive changed, or only in the memory. That is why Ada does not learn the names to look for the names. She learns **what each one has to touch**, because that does not change.

They also prefer the machine that nobody watches: a printer or a screen without EDR, which sends no records. So the inventory of Ada has a column for that.

This room says what they are, what they leave and what closes them. It does not say how to use them.

## Guessing: at the door or at home

There are two ways of trying passwords, and an exam loves to ask for the difference:

| | **Online**: at the door | **Offline**: at home |
|---|---|---|
| Against | a login that answers | a list of hashes that somebody already has |
| Speed | a few each second | millions or billions each second |
| Who sees it | your records, line by line | nobody |
| Programs | **Hydra**, **Medusa** (many logins at the same time) | **Hashcat** (with the graphics card), **John the Ripper** (very good at recognising formats) |
| What closes it | a limit of tries, a second step | slow hashes with salt, long passwords, and that nobody takes the list |

Offline does not always mean *all the combinations*. In a **mask attack** you say the shape: *one capital letter, six small ones, two numbers*. People do write passwords with that shape, so the work becomes thousands of times smaller. A rule of the company that asks for *one capital and one number* has just told everybody the shape. Length helps, and the shape does not.

[[door]]

## What the network gives away

A laptop looks for a name, and the DNS does not know it. Then Windows can shout to the whole room: *does anybody know who is `printr`?* It uses **LLMNR** and **NBT-NS**. **Responder** is a program that always says *it is me*. The laptop believes it, and begins to log in. So the answer of the greeting (**NetNTLMv2**) arrives at the wrong place. It is made with the hash of the password, and it is **not** that hash: it cannot be used for a *pass-the-hash*.

The same trick exists with the proxy. With **WPAD**, a browser asks the network *who tells me which proxy to use?*, and anybody can answer.

And with that greeting there are two ways to go on. One is to take it home, to Hashcat. The other is **NTLM relay**: to pass it at once to another server, as in a game with a friend in the middle, and come in there without ever knowing the password.

| What | What closes it |
|---|---|
| shouting for names | LLMNR, NBT-NS and WPAD switched off by a policy |
| the relay | **signing** compulsory in SMB and LDAP. The one in the middle cannot sign. The web pages that accept NTLM, such as the one of the certificates, need something else: *Extended Protection*, or no NTLM at all |
| the greeting taken home | long passwords, and Kerberos where you can |

[[shout]]

## Where Windows keeps the keys

You know from **Tickets and Old Hashes** how Windows says who you are. These are the places where a key waits:

| Place | What there is | What closes it |
|---|---|---|
| the memory of **LSASS** | the keys of whoever is logged in now | *Credential Guard*, LSASS as a protected process, and administrators who do not log in to laptops |
| the **SAM** | the hashes of the **local** accounts of one computer | a different local password in each one (**LAPS**) |
| **NTDS.dit** | the hashes of **everybody**, in the domain controller | very few people go in there, and its copies are kept like the original |

To take them out is **credential dumping**, and the most famous program for it is **Mimikatz**. And each stolen thing has its *pass*:

| Name | What is stolen | Then |
|---|---|---|
| **pass-the-hash** | the hash of NTLM **itself**, from the memory or the SAM | you are that person, without the password |
| **pass-the-ticket** | a ticket of Kerberos | the same, until the ticket ends |
| **pass-the-token** | the token or cookie of a session on the web or in the cloud | you are inside, and nobody asks for the second step. You have to **close the sessions**: a new password alone may not be enough |

Kerberos has its own family of names. You learned the ideas, and these are the words:

| Name | The idea | The sign |
|---|---|---|
| **Kerberoasting** | any person may ask for a ticket for a service, and part of it is encrypted with the password of the service account. They try it at home | many `4769` from one person in a minute, often with the old encryption `0x17` (RC4) |
| **AS-REP roasting** | the same, with accounts that have the option *do not require preauthentication* | `4768` without preauthentication. Take that option away |
| **golden ticket** | with the key of `krbtgt`, they make tickets for anybody | tickets that nobody gave. Change the password of `krbtgt` **twice** |
| **silver ticket** | with the key of **one** service, tickets for that service | the domain controller sees nothing |

**Rubeus** is the program for tickets. **Certify** looks for templates of certificates that anybody can use to say that they are somebody else.

[[passes]]

## The ones who ask questions

Before moving, they look around. These programs only ask, and almost all the questions are allowed to any employee:

| Name | What it asks | What you see |
|---|---|---|
| **BloodHound** | who can reach whom in the domain. It draws a graph, and the shortest road to *Domain Admins*. Each arrow needs what the one before gives | one laptop that asks LDAP for **everything** in some minutes |
| **PowerView**, of the box **PowerSploit** | the same questions from PowerShell | the text in event `4104`: names such as `Get-DomainUser` |
| **PowerUpSQL** | the SQL Servers of the company, and their bad settings | connections from one laptop to all the databases |
| **Seatbelt** · **WinPEAS** · **LinPEAS** | what is badly closed in **this** computer, in Windows or in Linux | many different things read in a short time |

BloodHound is the best present for whoever defends. Ada runs it herself, with permission, and looks for the one arrow that many roads share:

```
 mia ──► Helpdesk ──► can reset ──► svc-print ──► admin of ──► PRINT-1 ◄── logged in ── ada-admin
 tom ──► Warehouse ─┘                                                                       │
                                                                               Domain Admins ◄─┘
```

[[graph]]

One of the things that Seatbelt and WinPEAS look for is an **unquoted service path**. A service starts `C:\Program Files\Label Maker\print.exe`, and somebody forgot the quotes. Windows tries first `C:\Program.exe`, and then `C:\Program Files\Label.exe`. If a normal person can write in one of those places, their program starts with the power of the service. The repair is two quotes, and that nobody else can write there.

And a **kiosk**, the screen of the entrance with only one application? People escape from it by a window that nobody thought of: *print*, *save as*, *help*, a link. So the account of a kiosk can do nothing, even outside its application. The same happens with an editor or a pager that somebody may run with `sudo`: from inside it, they open a shell. It is a **shell escape**.

And with libraries: a program looks for a **DLL** in several folders, one after another. If a normal person can write in the first one, their DLL is loaded and not the good one. It is **library injection**. Sysmon writes it as event **7**, if somebody has switched that event on (it comes switched off): a DLL without a signature, from a folder of a person. What closes it: folders where normal people cannot write, programs that load their libraries by the full path, and a list of what may run. In Linux, the variable `LD_PRELOAD` is used for the same idea.

## Moving to the next machine

Windows has several honest ways of working on a machine that is far away:

- **RPC** (*Remote Procedure Call*) is the base of many of them: a program calls a function that is in another computer. Port 135 is only the reception. It says at which high port each service is.
- **WMI** is a way of asking Windows about itself, and of giving it orders: *which disks have you got? Start this.*
- **WinRM** is the door of PowerShell for working from far away.

They are closed in the same way: the firewall accepts them only from the machines of the administrators. Each road has a door, and leaves a trace **on the machine where they arrive**:

| Road | Port | Programs that use it | What stays there |
|---|---|---|---|
| a service that starts far away | 445 (SMB) | **PsExec**, and some of **Impacket** | event `7045`: a new service, and a file in `ADMIN$` |
| **WinRM** | 5985, and 5986 with TLS | PowerShell, **Evil-WinRM** | a logon of type 3, and children of `wsmprovhost.exe` |
| **WMI** | 135 (**RPC**) and a high port | Impacket, PowerShell | children of `WmiPrvSE.exe` |
| **DCOM**: objects of a program, used from far away | 135 and a high port | Impacket | a child of a program that should not have any, such as `mmc.exe` |
| **RDP** · **VNC** | 3389 · 5900 | the usual client | a logon of type 10 · only the record of the program itself |
| **SSH** | 22 | **sshuttle**: a whole network inside one SSH | the login, and too many connections from the bridge |

**Impacket** is a library of Python that speaks the languages of Windows. **CrackMapExec**, today **NetExec**, tries one account against hundreds of machines, and says where it opens. In the records it is the same account at fifty doors in one minute. **Proxychains** makes any program go out through a proxy, for example the bridge of **Through the Wall**. So the records show the address of the **bridge**, asking for things that it never asks for. It is closed with a list of where that bridge may go.

There is also a jump between networks. **VLAN hopping** goes from one VLAN to another without passing by the firewall, because a socket on the wall accepted to speak as a *trunk*, or because a packet had **two labels** and the switch took off only the first one. What closes it: sockets fixed as *access*, and a *native* VLAN that nobody uses.

And do not forget the printers: **LPD** (port 515) and **JetDirect** (9100) print what anybody sends. They are computers with a disk, that nobody updates.

What closes almost all of it is one sentence: **a laptop never needs to talk with another laptop**. The firewall of Windows can say it.

[[road]]

## Tools that were already there

The quietest visitor brings nothing. They use what Windows has: it is called **living off the land**. No name is bad here. What counts is **who** starts it, and **from where**:

| Program | Honest | Strange |
|---|---|---|
| `net user`, `net group` | a technician | a laptop of sales asks for *Domain Admins* |
| `netstat -ano` | which connections, and of which process | the first minute after a strange logon |
| `route print` | which networks this machine knows | the same |
| `findstr` | the `grep` of Windows | it looks for `password` in all the files |
| `rundll32.exe` | starts a function of a library, all day | with a file from *Downloads*, or with none |
| `msbuild.exe` | builds programs, for Leo | in accounts |
| `mmc.exe` | the consoles of the administrator | with a child `cmd.exe` |
| `ftp.exe` | almost nobody, today | it runs a list of commands from a file |
| `cmd.exe`, a file `.bat` | small scripts of the company | a child of Word |
| `explorer.exe` | the desktop: the parent of what a person opens | with a parent that is not normal |
| **PowerShell ISE** | the old editor of scripts | the same as PowerShell. What runs in it also writes `4104` |

Often what you find is a script, and not a name. You do not need to write it: read it. This one was in `C:\Users\Public`:

```powershell
$list = Get-Content .\names.txt
foreach ($pc in $list) {
  if (Test-Connection $pc -Count 1 -Quiet) { "$pc is on" }
}
```

`$list` is a **variable**, `foreach` takes the names one by one, and `if` asks. So: *which of these machines are switched on?* A machine that does not answer the ping is missing from the list, even if it is on. In Python the same words come back, and three more: a **function** is a piece with a name (the same lines three times become one function, and a repair is made once), a **class** joins data with its functions, as in Java, and a **library** is a file that others wrote, and that you bring with `import`.

[[land]]

## Staying, and going out

**Metasploit** you have already seen. Its brother **msfvenom** makes the file that will call home. When there are many machines that call home, somebody needs a panel: a **C2 framework** (*command and control*), such as **Covenant**, Sliver or Cobalt Strike. It has three pieces: the **server**, the **agent** on each machine, and a **listener** that waits for the calls. The call looks like the web, and it repeats: that is what you look for in **The Guard That Takes Notes**.

To hide, the agent can live inside another program. In **process injection** it writes itself in a process that is already working. In **process hollowing** it starts a good one, stopped, takes out what is inside, and puts its own. In the list you read `svchost.exe`. In the memory there is another thing, and its parent is not the normal one. An EDR sees the steps (start stopped, empty, write, go on). A list of allowed programs stops the one that would do it, and a person without administrator rights cannot do it to the processes of the system.

Things can also hide in a file that looks normal. In NTFS a file can have a second content that the folder does not show, an **alternate data stream** (ADS): `dir /r` shows it. **Steganography** hides a message inside a photo or a song.

A **covert channel** is a road that was not made for carrying data: names of DNS that are too long, or pings (**ICMP**) with something inside. The size and the number give them away.

Whoever stays also cleans. To delete or change the records is **log tampering**. In Windows, to clear the security log writes one last event, `1102`: *somebody has cleared me*. A copy of the records in another machine is what they cannot reach.

Before going out, the things are packed: a `.zip` or a `.7z` **with a password**, so that nobody can look inside. (A normal `.zip` still shows the **names** of the files. A `.7z` can hide them too.) The sign is a big new file, in a folder where nobody works, at a strange hour. A DLP cannot read it, so it has to be stopped **because** it cannot be read.

The easiest door is the **email**: one attachment to a private address, or a rule that sends a copy of everything outside, every day. It is closed by forbidding the rules that forward outside, and by looking at them.

An **extension of the browser** is also a way to stay. It reads every page, it comes back when the browser starts, and a new password does not take it out. The company decides which ones may be installed.

And things go out by strange doors: a cloud folder of a private person, a web page to paste text, or a virtual disk (`.vhdx`) that somebody opens as if it were a USB stick. The answer is a list of what is allowed, and a look at how much goes out.

## The fire drill

If you know all these signs, you can ask *would we see it?*, without waiting for a thief. It is a **breach and attack simulation** (BAS):

| Name | What it does |
|---|---|
| **Atomic Red Team** | hundreds of very small tests, one for each technique of ATT&CK. You run **one**, and look if its rule rings |
| **Caldera**, of MITRE | joins many steps and does them by itself, like a visitor |
| **Infection Monkey** | walks from machine to machine, and shows how far it gets: it tests your **walls** |

It is not a penetration test. It proves that a known thing is seen. It does not find what nobody thought of. And it also needs permission, and somebody of the SOC who knows the hour.

In a report of a real test, put the number of the ATT&CK technique next to each step too. Then the SOC can compare it with its rules, and see which one is missing.

[[drill]]

[[night]]

## What you can do now

You can read a famous name in a report and say what it touches, what it leaves and what closes it. You can tell a thief at the door from a thief who has taken the list home. And you know that the best defence of this room is boring: long passwords, signing, few administrators, and laptops that do not talk among themselves.

Write your five lines in the notebook. To practise with these programs, with permission, go to the page **Practice**. In **The Half Without Commands** come the papers of the same job.
