## You know it, and you will not recognise it

Leo came out of the exam of **Security+** with a strange face. "One question asked how to stop *tailgating*, and one of the answers was an *access control vestibule*. What on earth is that?"

It was the double door of the bank: the second one does not open until the first one is closed. He knew the thing, and not its name. So he lost the point.

This course explains ideas with simple words. The exams use a language of their own. This room is the dictionary between the two: about two hundred words, in five parts, which are the five domains of Security+. Almost everything here you **already know how to do**.

```
   1 Concepts      2 Threats        3 Architecture   4 Operations       5 Management
   ███ 16 %        █████ 24 %       ████ 19 %        █████ 27 %         ███ 14 %
```

Do one part each evening, not all of them today. Read the left column, cover the right one with your hand, and say the word aloud.

## How the exam asks

At most 90 questions in 90 minutes, and you need 750, on a scale that goes from 100 to 900. A few are small simulations: put these rules in order, drag each device to its place. They usually come first, and they eat time. **Leave them for the end.**

The other ones look like this one, and the trick is always in one word written in capitals:

> A company discovers that an intruder is sending data out of a server **right now**. Which of the following should the analyst do **FIRST**?
> **A.** Restore the server from a copy · **B.** Take the server off the network · **C.** Write the report · **D.** Look for the root cause

The four of them are good ideas. Only one goes first.

| The word | What it wants |
|---|---|
| **FIRST**, **NEXT** | the order. Several answers are right, but later |
| **BEST**, **MOST likely** | two are possible. One of them fits **all** the details of the story |
| **LEAST**, **NOT**, **EXCEPT** | the opposite of what your eyes expect. Read it twice |
| *with the least effort*, *at the lowest cost* | the best control of the world is wrong here if it is expensive |

Three rules: read the last sentence before the story; throw out the two impossible ones; and never leave an empty answer, because a mistake does not take points away.

[[first]]

## 1 · Concepts

**Doors.** In the exam there are also streets and buildings:

| What it is | The exam calls it |
|---|---|
| short posts, so that a car cannot be driven into the entrance | **bollards** |
| two doors, and the second one opens when the first one has closed | **access vestibule**, *access control vestibule*, or *mantrap* |
| a card that opens doors | **access badge** |
| they notice heat, weight, or movement with waves | sensors: **infrared**, **pressure**, **microwave**, **ultrasonic** |

**Traps.** You saw this idea in **The Laptop in the Taxi**. Now, its family:

| The trap | Its name |
|---|---|
| a false machine | **honeypot** |
| a whole false network | **honeynet** |
| a false document, *salaries.xlsx* | **honeyfile** |
| a false key or a false record, that shouts when somebody uses it | **honeytoken** |
| an account that nobody uses, and that must never log in | **canary account** |

**Zero trust.** You met it in **The Map of a Company**. The exam cuts it into two planes:

```
  CONTROL PLANE    policy engine  ──►  policy administrator
                   (decides: yes/no)   (gives or takes away the pass)
  ───────────────────────────│─────────────────────────────────────
  DATA PLANE     Nina ──►  policy enforcement point  ──►  the salaries
                           (the door that obeys)
```

[[plane]]

**Changes**, from **Before You Touch It**, and **keys for a short time**, from **Who Still Has a Key?**:

| What you know | The exam calls it |
|---|---|
| the people who say yes or no to a change | **change advisory board**, CAB |
| who and what will notice it | **impact analysis** |
| the hours in which something may be touched | **maintenance window** |
| how we go back if it goes wrong | **backout plan** |
| we do not go back: we repair it going forward | **fail forward** |
| the steps written down, always the same | **standard operating procedure**, SOP |
| only what is on the list may run, against all except what is on the list | **allow list**, **deny list** |

**Keys**, from **Hashes, Keys and Certificates** and **The Life of a Key**:

| What you know | The exam calls it |
|---|---|
| one key for both sides, against a pair of keys | **symmetric**, **asymmetric** |
| two strangers agree on a secret while everybody listens | **key exchange** (*Diffie-Hellman*) |
| a different key for each conversation, so that stealing the big one does not open the old ones | **perfect forward secrecy** |
| making a hash slow on purpose, with many rounds | **key stretching** (PBKDF2, bcrypt, Argon2) |
| who signed it cannot say later that they did not | **non-repudiation** |
| a hash that also needs a secret key: *it has not changed, and it comes from who I think* | **HMAC** |
| a certificate that signs itself, and one that is good for `*.lantern.example` | **self-signed**, **wildcard** |
| the first piece, in which everybody has to believe | **root of trust** |
| a corner of the chip of a telephone, where the keys live apart | **secure enclave** |
| a book that everybody can read, and in which nobody can change an old page | **blockchain**, *open public ledger* |

Three letters that go together: **AAA**. *Authentication*: who are you? *Authorization*: what may you do? *Accounting*: what did you do?

[[keys]]

## 2 · Threats

**Who**, from **Who Is Out There**:

| Who | The exam calls them | What they usually want |
|---|---|---|
| a country, with time and money | **state-sponsored**, or *nation-state*. Its long attacks: *advanced persistent threat*, APT | secrets, influence, war |
| a gang that works like a company | **organized crime**, *crime syndicate* | money |
| people with a cause | **hacktivist** | to be heard |
| somebody with a programme of others and no idea | **unskilled attacker** (*script kiddie*) | to show off, chaos |
| somebody from inside, angry **or only careless** | **insider threat** | revenge, money, or nothing at all |
| the marketing team, which pays for a tool without telling anybody | **shadow IT** | to finish its work |

**The tricks on people:**

| The trick | The exam calls it |
|---|---|
| an email to everybody · to one person, with their details · to the director | **phishing** · **spear phishing** · **whaling** |
| by SMS · by voice · with a QR code | **smishing** · **vishing** · **quishing** |
| an invented story, prepared before: *hello, I am from the bank* | **pretexting** |
| the false email from the boss, with an invoice | **business email compromise**, BEC |
| they poison the website that the victims always visit | **watering hole** |
| `lantren.example` | **typosquatting** |
| something false, by mistake · on purpose | **misinformation** · **disinformation** |
| behind you, through your door · over your shoulder · in your bin | **tailgating** · **shoulder surfing** · **dumpster diving** |
| a false voice or a false face, made with AI | **deepfake** |

[[people]]

**The attacks:**

| What happens | The exam calls it |
|---|---|
| many passwords against one account · one password against many accounts · passwords stolen from another website | **brute force** · **password spraying** · **credential stuffing** |
| using the record of a password without knowing the password | **pass the hash** |
| repeating a message that was good once | **replay** |
| convincing the two sides to speak an old, weak language | **downgrade** |
| two different files with the same hash | **collision**. Looking for any two: *birthday attack* |
| somebody in the middle | **on-path** (before, *man in the middle*) |
| a small question with a huge answer, sent in the name of the victim | **amplified** and **reflected** DDoS |
| a false answer that sends `bank.example` to another address | **DNS poisoning** |
| a Wi-Fi point that nobody asked for · one that copies the name of yours | **rogue access point** · **evil twin** |
| `../../etc/passwd` | **directory traversal** |

**The weak points:**

| What it is | The exam calls it |
|---|---|
| a program writes more than what fits, on top of what was next to it | **buffer overflow** |
| code put into the memory of another program | **memory injection** |
| it looks, something changes, and then it acts | **race condition**: *time-of-check* and *time-of-use*, TOC/TOU |
| from a virtual machine to the computer that holds it | **virtual machine escape** |
| the disk of another customer, given to you without cleaning it | **resource reuse** |
| an app from outside the store · taking off the locks of a telephone | **sideloading** · **jailbreaking**, *rooting* |
| nobody makes patches for it any more | **end of life**, *legacy* |
| there is no patch **yet**, and it is already used | **zero-day** |
| the program that lives inside the device itself | **firmware** |

**The signs.** *Something is wrong* is written like this:

| What you see | The exam calls it |
|---|---|
| Madrid at nine, Tokyo at ten | **impossible travel** |
| the same person in two places at once | **concurrent session usage** |
| many people who suddenly cannot log in | **account lockout** |
| the machine is hot, and nobody is using it | **excessive resource consumption** |
| two hours that are not in the log | **missing logs** |
| a log that arrives at an hour when it never does | **out-of-cycle logging** |
| a program that does not touch the disk: it lives in the memory | **fileless malware** |
| programs that came with the laptop, and that nobody wanted | **bloatware** |

[[signs]]

**Artificial intelligence**, new in this version of the exam. You met most of it in **Talking to the Machine**:

| What happens | The exam calls it |
|---|---|
| a text, from the visitor or in something that it reads, gives orders to the assistant | **prompt injection** |
| the person who is writing convinces the model to forget the limits of its maker | **jailbreaking** |
| false examples get into what it **learns from** | **data poisoning** |
| the model is healthy, and the thing that it looks at has been changed a little, to deceive it | **evasion** |
| it invents something and says it with total security | **hallucination** |
| it treats some people worse, because its examples did | **bias** |
| nobody can say why it decided that | lack of **explainability** |

[[machine]]

## 3 · Architecture

**The cloud.** You know the idea of *who looks after what* from **Someone Else's Computer**. It depends on how much you rent:

```
                      a server          IaaS            PaaS           SaaS
                      of yours      (a machine)     (a place for    (a finished
                                                     your code)      program)
  data, accounts         you            you             you             YOU
  the program            you            you             you            them
  operating system       you            you            them            them
  machines, building     you           them            them            them
```

Look at the first line: **the data and the accounts are always yours.** It is a question in every exam.

| What you know | The exam calls it |
|---|---|
| the cloud of everybody · only yours · a mixture · one shared by hospitals, for example | **public** · **private** · **hybrid** · **community** |
| in your own building | **on-premises** |
| you give only a function, and you do not see any machine | **serverless**, FaaS |
| a program cut into many small ones | **microservices** |
| the network is changed with programs, and not with cables | **software-defined networking**, SDN |
| the computers of factories and of the electricity | **ICS**, and the system that watches them, **SCADA** |
| a system that has to answer in time, always: a brake, a pump | **real-time operating system**, RTOS |
| a computer inside a thing: a lamp, a lift | **embedded system**, **IoT** |
| a network without any cable to the outside | **air-gapped** |

**The boxes of the network**, from **The Map of a Company** and **Who May Plug In?**:

| What it does | The exam calls it |
|---|---|
| the only machine from which the others are managed | **jump server**, *bastion* |
| the zone between the street and the house | **screened subnet** (before, *DMZ*) |
| a firewall that only sees addresses and ports · one that understands the program | **layer 4** · **layer 7** |
| firewall, IDS and filter, all in one box, with knowledge of programs and people | **next-generation firewall**, NGFW. The small one for small offices: **UTM** |
| it asks who you are before the cable works | **network access control**, NAC, with **802.1X** and **EAP** |
| tunnel, firewall and filters rented in the cloud: with the network of the offices · without it | **SASE** · **SSE** |
| the door for the administrators does not go through the normal network | **out-of-band management** |
| it is in the way, and it can stop things · it only looks at a copy | **inline** · **tap**, *monitor* |

And when the box breaks? If everything passes, it is **fail-open**: people go on working, without a guard. If nothing passes, it is **fail-closed**: safe, and stopped. For the emergency door of a building, people come first: always *open*.

[[boxes]]

**Data**, from **What Is This Data Worth?**:

| What you know | The exam calls it |
|---|---|
| kept · travelling · open in the memory | **at rest** · **in transit** · **in use** |
| the recipe, the designs | **trade secret**, **intellectual property** |
| data of a person · of their health · of their card | **PII** · **PHI** · **cardholder data** (PCI DSS) |
| the system lets you in only from one place on the map · the law of the country where the data are is the one that counts | **geofencing** · **data sovereignty** |
| who decides **why** the data are used · who does it for them | **controller** · **processor** |
| who answers for them · who takes care that they are correct and well used · who looks after the systems where they are kept | **owner** · **steward** · **custodian** |

**Getting up again**, from **The Day After the Fire**:

| What you know | The exam calls it |
|---|---|
| another office with everything on, and data of today | **hot site** |
| with machines, but the data have to be brought | **warm site** |
| four walls and electricity | **cold site** |
| in another city, so that the same flood does not reach the two | **geographic dispersion** |
| the second one starts by itself when the first one falls | **failover** |
| the old and the new one work together, and are compared | **parallel processing** |
| each change is written down before it is made | **journaling** |
| a copy of everything, all the time, in another place | **replication** |
| how long between one breakdown and the next · how long to repair it | **MTBF** · **MTTR** |
| one piece that stops everything if it breaks | **single point of failure** |

[[again]]

## 4 · Operations

| What you know | The exam calls it |
|---|---|
| your telephone, at work · theirs, and you may use it for your things · you choose it from a list | **BYOD** · **COPE** · **CYOD** |
| looking for mistakes in the code without running it · attacking it while it runs | **static analysis**, SAST · **dynamic analysis**, DAST |
| throwing rubbish at a program, to see if it breaks | **fuzzing** |
| the program carries the signature of whoever made it | **code signing** |
| it warns when an important file changes | **file integrity monitoring**, FIM |
| it learns what is normal for each person, and shouts at what is strange | **user behavior analytics**, UBA or UEBA |
| an EDR that also looks at the email, the network and the cloud | **XDR** |
| a family of languages, so that a guide written by one company works in the scanner of another | **SCAP** |
| a scanner with an account · without one · without installing anything | **credentialed** · **non-credentialed** · **agentless** |
| making a rule shout less, without going blind | **alert tuning** |
| cleaning a disk so that it can be used again · breaking it · erasing it with a magnet | **sanitization** · **destruction** · **degaussing** (it does nothing to an SSD) |

**Holes**, from **From CVE to Decision**:

| What you know | The exam calls it |
|---|---|
| what anybody can find in public | **OSINT** |
| companies of the same kind that tell each other what is attacking them | **information-sharing organization**, ISAC |
| you find a hole, you tell the owner in private, and they get time to repair it | **responsible disclosure** |
| the same, with a prize | **bug bounty** |
| looking again after the repair | **rescan**, *validation of remediation* |

**Identity**, from **Who Still Has a Key?**:

| What you know | The exam calls it |
|---|---|
| giving the account and its permissions · taking them away | **provisioning** · **de-provisioning** |
| checking that you are really you before giving you the account | **identity proofing** |
| several companies accept the same account | **federation** |
| labels decide, and not even the owner can change them · the owner decides · the job decides · details decide: hour, place, device | **MAC** · **DAC** · **RBAC** · **ABAC** |
| a password · a telephone · a finger · a place | something you **know** · **have** · **are** · **somewhere you are** |
| the finger of a stranger opens · mine does not · the point where the two are equal | **false acceptance**, FAR · **false rejection**, FRR · **crossover error rate**, CER |
| administrator for one hour, and only when it is needed | **just-in-time permissions** |
| a key that is born for one job and dies with it | **ephemeral credentials** |

[[identity]]

**The incident.** In **The Worst Morning** you had six steps. The exam has seven, because it cuts *identify* into two: **detection** (something is happening) and **analysis** (what is it, and how far has it gone?). Learn them like a song:

```
 preparation → detection → analysis → containment → eradication → recovery → lessons learned
                                      (stop it)     (take it out)  (back to    (the meeting, and the
                                                                    work)       ROOT CAUSE analysis)
```

| What you know | The exam calls it |
|---|---|
| talking about an invented incident around a table · doing it as if it were real | **tabletop exercise** · **simulation** |
| nobody may delete this: there will be a judge | **legal hold** |
| who had the evidence, from when until when | **chain of custody** |
| copying the evidence · looking for what the lawyers have asked for | **acquisition** · **e-discovery** |
| the plan for one kind of incident: who does what, and when · the exact steps of one task, done by a person or by a machine | **playbook** · **runbook** |
| the shortcut of today, that somebody will pay for | **technical debt** |

[[song]]

## 5 · Management

**Papers and people:**

| What you know | The exam calls it |
|---|---|
| what you may and may not do with the computers of the company | **acceptable use policy**, AUP |
| the ones at the top who answer for everything · the group that prepares it | **board** · **committee** |
| looking into a supplier **before** you sign | **due diligence** |
| doing every day what a sensible person would do | **due care** |
| the one who chooses the supplier is his cousin | **conflict of interest** |
| *we may come and look at your house* | **right-to-audit clause** |

**The contracts**, by their initials:

| | |
|---|---|
| **SLA** · **SLO** | the promise in the contract, with a penalty · the stricter goal of the team, without a penalty |
| **MOU** · **MOA** | we want to work together · the same, with who does what |
| **MSA** · **SOW**, **WO** | the big contract, once · each job: what, when and how much |
| **NDA** · **BPA** | silence · how two partners share the work and the money |
| **RFI** · **RFP** · **RFQ** | tell me about it · make me a proposal · tell me the price |

[[paper]]

**Risk**, with the numbers of **The Paper That Works**:

| What you know | The exam calls it |
|---|---|
| with words, *high, medium, low* · with euros | **qualitative** · **quantitative** |
| before doing anything · what is left after the controls | **inherent risk** · **residual risk** |
| how much risk the company wants · how far it may go beyond that, without panic | **risk appetite** · **risk tolerance** |
| the number that warns you before it happens | **key risk indicator**, KRI |
| pay an insurance · live with it · stop doing it · make it smaller | **transfer** · **accept** · **avoid** · **mitigate** |
| what part of the thing is lost each time | **exposure factor**, EF |

Three multiplications, and they always come up: **SLE = value × EF**, how much each time. **ARO**, how many times a year. **ALE = SLE × ARO**, how much a year.

[[euros]]

**Looking from outside:**

| What you know | The exam calls it |
|---|---|
| comparing what the standard asks for with what there is | **gap analysis** |
| a signature that says *I have checked it, and it is true* | **attestation** |
| the tester knows everything · something · nothing | **known** · **partially known** · **unknown environment** |
| looking without touching the target · touching it | **passive** · **active reconnaissance** |
| the ones who attack · defend · both together, to learn | **red** · **blue** · **purple team** |
| *delete everything that you have about me* | **right to be forgotten** |
| what hurts more than the fine | **reputational damage** |

[[outside]]

## 6 · The other words, for the CC

The **CC** of ISC2 asks for almost the same things. It has its own timed test, and these words are not in the other tables. They are good for *Security+* too:

**Who may do what**:

| You know it as | The exam calls it |
|---|---|
| the record says which person did it, and not only which account | **accountability** |
| the login asks for more when something is strange: a new country, a new device | **adaptive authentication** |
| a permission that exists for two hours, and then goes away alone | **just-in-time access** |
| two people for one action, such as the two keys of a safe | **dual control** |
| people change their post from time to time · they must take holidays, and somebody else sees their work | **job rotation** · **mandatory vacation** |
| so many roles that each person has one | **role explosion** |
| who acts, a person or a program · what is touched, a file or a table | **subject** · **object** |
| you say who you are, with a name · you prove it, with a password | **identification** · **authentication** |
| how secret the things are that a person may see: *secret*, *top secret* | **clearance** |
| with that *secret* you still do not open every secret file, only the ones of your work | **need to know** |
| the directory of a company with Windows: its people, its groups and its computers | **Active Directory** |
| a program that remembers a long and different password for each website | **password manager** |
| a website does not keep your password. It keeps a slow hash, and mixes a different piece of random text into each one | **salted hash**. The piece is the **salt** |
| the card with a chip, *something you have* · the standard of the security keys that only answer to the real page | **smart card** · **FIDO2** |

**The network**:

| You know it as | The exam calls it |
|---|---|
| in *Zero Trust*, who says yes or no · who opens or closes the door | **policy decision point** · **policy enforcement point** |
| only the traffic of the company goes by the VPN | **split tunnel** |
| the router of your house: many devices go out with one public address | **NAT** |
| a firewall that remembers who began each conversation · one that looks at each packet alone | **stateful** · **stateless**, or *packet filter* |
| each server speaks only with those that it needs, also inside one network | **micro-segmentation** |
| for each folder or each port, the list of who may do what | **access control list**, ACL |
| what no line allows is closed | **implicit deny**, or *deny by default* |
| the screen of a Windows computer, used from far away. It listens at port 3389, and never open to the internet | **RDP**, *remote desktop* |
| an address of IPv4 has 32 bits, and one of IPv6 has 128 · the addresses that are only for inside: `10.x`, from `172.16.x` to `172.31.x`, and `192.168.x` | **private addresses** |

**Data, incidents and providers**:

| You know it as | The exam calls it |
|---|---|
| ask people only for the data that you need | **data minimization** |
| the steps of an incident: be ready · see it · stop it from growing · take away its cause · come back · learn | **preparation** · **detection** · **containment** · **eradication** · **recovery** · **lessons learned** |
| the key of an encrypted disk is destroyed, so nobody can read it | **cryptographic erasure** |
| a strong magnet for old disks and tapes, but not for SSD | **degaussing** |
| the numbers, each one next to its goal | **scorecard** |
| a model was good, the world changed, and now it is wrong more often | **model drift** |
| who can do you harm, a person or a group · the way in that they use: an email, a USB stick | **threat actor** · **attack vector** |
| the first account of a cloud, which can do everything: with a second factor, and kept for emergencies | **root account** |
| a key was published by mistake. To delete the file is not enough: the key has to stop working | **revoke** the key, and make another one (**rotation**) |
| all your things are with one provider, and to leave costs too much | **vendor lock-in** |
| another company does the work and loses the data, and your customers still ask **you** | you can give away the work, and not the **responsibility** |

## What you can do now

You can read a question of Security+, or of CC, and hear behind it something that you have already done with your hands. That is the hard half. The words are the easy one.

Now, the clock. In **Certifications**, inside *Security+*, there is a **timed test**: 90 questions, 90 minutes, and at the end, which rooms to go back to. The one of *CC* has 100 questions and 120 minutes. Do not do it tonight. Let three days go by, read the tables once more, and then sit down without a telephone.

Write your five lines in the notebook: the ten words that you did not know. When the numbers are good, the next step is **Show Your Work**.
