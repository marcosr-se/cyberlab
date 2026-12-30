## A domain that answers

In **The Company Directory** you read a copy of a directory, and in **Tickets and Old Hashes** you read its tables. Today there is a real one, and it answers.

Lantern has bought **Marsh & Sons**. They repair old lamps, and they have a domain of their own: `marsh.example`. Nobody has looked at it for years. Before we join it with ours, somebody has to go through it.

They never paid for a Windows Server. Their domain controller is a Linux with **Samba**, a free program that speaks the same languages as Active Directory:

| The language | What it does | You know it from |
|---|---|---|
| **DNS** | *where is the domain controller?* | **Talking to Machines** |
| **Kerberos** | tickets: *who are you?* | **The Company Directory** |
| **LDAP** | questions: *what do you know about…?* | **The Company Directory** |

Windows computers can enter this domain and see no difference. Three things are different here: there is no event viewer, some new parts of Microsoft do not exist, and it is managed with one command, `samba-tool`.

Press **Start machine**. In a few seconds you have a whole domain.

```run
cat NOTES.txt
cd domain
samba-tool user list
```

Where is the domain controller? Every computer asks this to the DNS when it starts, with a question for a **service** and not for a machine (`SRV`):

```run
dig +short _kerberos._udp.marsh.example SRV
```

The last two pieces are the port, `88`, and the name of who answers.

## A ticket in your hand

`kinit` asks for the ticket to come in, and `klist` shows the tickets that you have. A person types the password. Here it is in a file, so give it with `<`:

```run
kinit audit < audit.txt
klist
```

You have one ticket. Look at its two dates, and at how it is called. Now ask the directory something, with LDAP. `ldapsearch` shows your ticket, and nobody asks you for the password again:

```run
ldapsearch -LLL -Q '(sAMAccountName=audit)' sAMAccountName memberOf userAccountControl
klist
```

The piece between quotes is the filter that you know. After it go the fields that you want. `-LLL` and `-Q` take away the talk. (At the end there are some lines with `refldap`: *I also have other folders*. Leave them.)

`klist` has two tickets now. You did not ask for the second one: `ldapsearch` did, for the service `ldap` of `dc1`.

[[ticket]]

## What anybody can read

Now think about it. `audit` is an account without any power, and it can ask about **everybody**. It is not a mistake of Marsh: any directory works like this. So whatever somebody writes in it, the whole company can read.

There is a field for notes, `description`. These are the groups that have one, and whose name begins with `D`:

```run
ldapsearch -LLL -Q '(&(objectClass=group)(sAMAccountName=D*)(description=*))' sAMAccountName description
```

The domain brings them with their explanation. Now do the same with the accounts of the programs, `objectClass=user`. Their names begin with `svc-`.

[[told]]

## A number that is many boxes

`userAccountControl` is one number, and it is a sum. Each box of the account has a value, and it is there or not:

| Value | The box |
|---|---|
| 512 | a normal account. It is always there |
| 2 | it is **closed** |
| 65536 | the password never ends |
| 4194304 | it does **not** need the proof before the ticket (*pre-authentication*) |

So `514` is 512 + 2: a normal account that is closed. You know the last box from **Tickets and Old Hashes**: with it, the domain gives anybody an answer that they can take home, and try passwords on it.

How do you ask for *whoever has this box*? With a rule of the directory that has a name of its own, a long number. Nobody knows it by heart. Copy it:

```
(userAccountControl:1.2.840.113556.1.4.803:=VALUE)          who has this box?
```

Try it with the closed ones, and then with the other box:

```run
ldapsearch -LLL -Q '(userAccountControl:1.2.840.113556.1.4.803:=2)' sAMAccountName
```

[[easy]]

## Repair two accounts

`samba-tool` changes things without a ticket: you are root on the machine where the list lives. (That is why nobody else may be.)

| Command | What it does |
|---|---|
| `samba-tool user show NAME` | everything about an account |
| `samba-tool user setpassword NAME --random-password` | a long password that nobody knows |
| `samba-tool user edit NAME --editor=nano` | opens the account as a text. You change a line, or take it out, and save |

Two accounts need you. In one, somebody wrote the password where all can read it. To take the text out is not enough, because it has been read for years. In the other one, take the box out of the sum.

On a real day, first you tell the owner of the program, and you give them the new password. Here nobody is waiting.

[[services]]

## Who is an administrator, in the end?

```run
samba-tool group listmembers "Domain Admins"
```

One of those names is not a person. You know from **The Company Directory** what that means. LDAP can open the groups inside groups too, with another long number. This filter says: *people who are in this group, or in a group that is in it, as deep as you want*:

```run
ldapsearch -LLL -Q '(&(objectClass=user)(memberOf:1.2.840.113556.1.4.1941:=CN=Domain Admins,CN=Users,DC=marsh,DC=example))' sAMAccountName
```

[[hidden]]

Now take out what is not on Ada's list. These are the two commands:

```
samba-tool group listmembers "GROUP"
samba-tool group removemembers "GROUP" NAME
```

If `NAME` has a space, it needs its quotes too. The group itself is not bad. Its people need it on Monday.

[[admins]]

## Who is still here?

```run
column -s, -t left.csv
samba-tool user list --hide-disabled
```

The second one shows only the accounts that are **open**. To close one, `samba-tool user disable NAME`. To open it again, `samba-tool user enable NAME`.

[[left]]

Do you want to see it? Close an account and ask for its ticket. The domain does not even look at the password. It says that this client's *credentials have been revoked*.

## A rule that says no

These are the rules for the passwords of the whole domain:

```run
samba-tool domain passwordsettings show
cat policy.txt
```

One line should frighten you: `Account lockout threshold (attempts): 0`. Zero is not *no mistakes*. It is *as many as you want*.

And why do they not end every 42 days? Because people then write `Summer1`, `Summer2`, `Summer3`. The NIST and Microsoft say the same now: long, and changed only when there is a reason. A lockout also has two sides: with a very low number, anybody can close the account of the director by writing nonsense five times.

You change them with `set`, and the same words:

```
samba-tool domain passwordsettings set --min-pwd-length=NUMBER
```

The others are `--max-pwd-age`, `--account-lockout-threshold`, `--account-lockout-duration` and `--reset-account-lockout-after`. You can write them all in one line.

[[policy]]

## What happened last night?

Until today nobody was counting the mistakes. Did somebody use that? This domain controller writes each login as a line of JSON. It has many fields:

```run
head -1 night.json
```

| Field | What it says |
|---|---|
| `eventId` | the same number as in Windows: `4624` came in, `4625` did not |
| `status` | `NT_STATUS_OK`, or why not |
| `clientAccount` | who they said that they were |
| `serviceDescription` | which door: `Kerberos KDC` is who gives the tickets |

`grep -o` shows only the piece that you ask for. So this counts how it went:

```run
grep -o '"status": "[^"]*"' night.json | sort | uniq -c
```

(`[^"]*` is *everything until the next quote*.)

To see two pieces of each line, ask for one **or** the other with `-E`. They come out one under the other, in the order of the night:

```run
grep -o -E '"status": "[^"]*"|"clientAccount": "[^"]*"' night.json | head -12
```

One person who is wrong once, and then right, is a finger that slipped. Many names in a row, with one mistake each, is something else. You know it from **Windows Remembers**: one password, tried on everybody (**password spraying**). It never reaches ten mistakes for one person, so the lockout does not see it. And if one of them had that password…

[[victim]]

(In this lab, all of it comes from the same machine. On a real network, the address would be your best clue.)

## One page for Ada

[[note]]

## What you can do now

You can ask for a ticket and say what it is for, ask a living directory with a filter, read a number that is many boxes, find an administrator behind a group, and change the rules of a whole domain. You have also seen that whoever has a normal account can read almost everything.

Everything that you typed with `ldapsearch` works the same against a domain with Windows. Do it only on yours, or with a written permission.

Write your five lines in the notebook. Next comes **The Office in the Cloud**, where the same questions have other names.
