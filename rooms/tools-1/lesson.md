## A list of strange names

It is Monday. Leo prints a piece of the record of the shop and puts it in front of Ada. `sqlmap`. `gobuster`. `WPScan`. "Are these people? Are they inside?"

They are programs. Most of them are free, honest and used every day by people with a permission in their pocket. The others use the same ones. So for each name you need the same four things: **what question it answers, what it leaves behind, what closes it, and when you would choose it yourself**.

The PenTest+ asks for all these names. This room has the ones that work from **outside**: public lists, websites, the cloud and people. It does not teach how to use them against anybody. For that there are places with permission, in the page **Practice**.

## Without touching you

With the first group, **the one who searches** does not touch your machines. They ask **other people** about you: it is **passive** reconnaissance, and you do not see who is asking. (Shodan and Censys do visit you, all the time, as they visit everybody. What you never see is who reads their answers.)

| Name | What it gives | Do not confuse it with |
|---|---|---|
| **Shodan** | asks the whole internet, port by port, and keeps the answers. You search in what it already has: `net:` is a range, `port:` a port, `org:` a company | Censys |
| **Censys** | the same idea, and very good with **certificates** | Shodan |
| **DNSdumpster** | a web page with a drawing of the names of a domain | |
| **Amass** | the most patient one for **subdomains**: it joins many sources. It also has an active mode, which does ask your DNS | |
| **theHarvester** | emails, names of people and subdomains, from search engines and public lists. `-d` is the domain, `-b` the source, `-l` the limit of results | |
| **Hunter.io** | how a company writes its emails: `name.surname@` | theHarvester, which looks for the addresses one by one |
| **SpiderFoot** | runs hundreds of questions by itself and joins the answers. Some of its modules do ask your machines, so choose them | Maltego, where a person chooses each step and looks at a drawing |
| **OSINT Framework** | nothing: it is a **web page with links** to other tools, by subject | a scanner |
| **Wayback Machine** | how a page was years ago | |

Each answer of Shodan has a **date**. It says what was open that day. Before you write it in a report, look at the port today, if you have permission.

You know Recon-ng and Maltego from **Ten Programs, Ten Accents**.

A search engine does it too, with **operators**: `site:lantern.example` only that place, `filetype:xls` only that kind of file, `intitle:"index of"` only pages with that title. Three words, and there is the list of prices that nobody had linked. An old copy of a page may also be in a **cache** or in the Wayback Machine. To delete the page is not enough: whatever was in it, such as a key, has to **change**.

And there is a DNS question that goes the other way round. A **PTR** record answers *which name does this address have?* It is a **reverse lookup**: `dig -x ADDRESS` or `nslookup ADDRESS`. The owner of the range writes that name by hand, so it can be old or false. With a whole range, it is a list of machines, with names such as `old-backup`. Those names are free information, so choose boring ones.

A name can also point to nothing. A `CNAME` sends `promo` to a cloud service, the service is deleted, and the record stays. Whoever creates a service with that free name now answers as you. It is a **subdomain takeover**. Delete the record first, and the service after.

People tell things too. In the **social networks** a photo of the new badge, *so happy with our new Fortinet firewall!*, or the list of who works in accounts, are enough to write a very good false email. With the photo somebody can print a badge that **looks** good. It does not copy the chip. The company cannot close the account of anybody. It can say in one page what is not published: badges, screens, names of products, trips of the director.

What do **you** do with this list? Use it before the others do. Each month, ask Shodan and the certificates about your own company, and compare with your inventory.

[[outside]]

## The ones that knock

Now the ones that do speak with you. Most of them say their name in the `User-Agent`, unless somebody changes it. So the name is a present, and its absence proves nothing. The **shape** is what stays:

| Name | What it is for | Its shape in the record |
|---|---|---|
| **Gobuster**, **ffuf**, **DirBuster** | tries thousands of names of folders | many `404` in a second, in the order of a dictionary |
| **Wfuzz** | puts words from a list in **any** part of a request | the same page, with one piece that changes |
| **Nikto** | known files and old versions of a web server | strange paths of programs that you do not have |
| **WPScan** | a WordPress: users, plugins, versions | `/wp-content/plugins/…` one after another. The source of the front page already shows some of those paths, with one visit |
| **sqlmap** | looks for SQL injection and, if it finds one, takes out data | one parameter with quotes, `AND`, `SLEEP` and `UNION`, again and again |
| **Burp Suite** · **ZAP** | stop and change one request · the same, and free, with a scanner | very little, if a person works by hand |
| **Postman** | sends requests to an **API**, and keeps them in collections | normal requests. Look in the collections: people leave keys in them |

There are two ways to find pages. **Crawling** (or *spidering*) follows the links that exist, as a search engine does. **Guessing** tries names from a list. The first one never finds what has no link, and the second one fills your record with `404`. A crawler begins with two files: `robots.txt` says *please do not go here*, and `sitemap.xml` says *here is all that I want you to see*. Neither is a lock. To take text out of pages with a program is called **scraping**.

[[record]]

Two more things that a tester asks before starting. *Is there a WAF in front?* It is seen by its answers: a page of `403` that does not look like the shop, a cookie or a header with the name of the product. And *where is the real server?* If the shop is behind a **CDN**, the names point to the CDN. But the **origin** address escapes by an old DNS record, by an email that the server sends, or by a certificate. If the origin answers anybody, the guard at the door is of no use. What closes it: the origin accepts only the CDN.

[[origin]]

## Nmap has a library

**NSE**, the *Nmap Scripting Engine*, is some hundreds of small scripts that Nmap can run on what it finds. Each one belongs to one or more **categories**, and the category says how careful you have to be:

| Category | What it does |
|---|---|
| `safe` | asks, and should not break or bother anything |
| `default` | the ones that run with `-sC`: quick and useful |
| `discovery` | asks for more: names, shares, versions |
| `vuln` | looks for one known flaw |
| `intrusive` | may break something, or make a lot of noise |
| `brute` · `dos` · `exploit` | tries passwords · may leave the service without air · uses the flaw |

A script can be in several: read all its categories, and not only the first one. With `--script "vuln and safe"` it has to be in both. With `or`, or a comma, one is enough. The last two rows are only for when the page of permission says so in words.

Before the ports, a map asks who is alive: **host discovery**. In your own network it uses ARP, because nobody can refuse to answer that. Farther away, it uses pings and a few usual ports. A machine that does not answer the ping is not always off. If you know that it is alive, `-Pn` skips this step and goes to the ports. `-sn` does the opposite: only who is alive, and no ports.

Then come the ports. A normal connection says SYN, SYN-ACK, ACK. The **SYN scan**, or *half-open*, never says the last word: with the answer it already knows that the door is open. People call it a **stealth scan**, and today the name is too good. The program behind the door writes nothing, because nobody came in. But a firewall or a sensor sees it well: many SYN from one address, and no conversation. It needs the privileges of root. Without them Nmap makes the whole connection (`-sT`), and the program behind the door can write it down. `-sU` asks by UDP. To read the first words that a service says when somebody connects, often its name and version, is **banner grabbing**. With `-O`, Nmap also guesses the **operating system**, by the way in which it builds its packets, and says how sure it is. It needs one open port and one closed port to guess well. A ping gives a clue too: the **TTL** starts at 64 in Linux and usually at 128 in Windows, and each router takes one away.

And one more question, only for HTTPS: *which old languages does this server still accept?* **testssl.sh** and **sslscan** make a list: versions (TLS 1.0 and 1.1 should not be there), weak ciphers, and the certificate with its date. To use an old version, an attacker has to be **between** the two sides.

[[nse]]

## In the cloud and in the boxes

These read **settings**, with an account that you give them. Ada uses almost all of them:

| Name | Looks at | Remember |
|---|---|---|
| **Prowler** · **ScoutSuite** | the account of a cloud, against a list of good rules | the first one gives lines of `PASS` and `FAIL`, and the second one a web page |
| **Pacu** | an AWS account, **as an attacker** who has a key | in the records of the calls you see one key asking for everything: users, roles, buckets |
| **Trivy** · **Grype** | an **image**: its packages against the lists of CVE | Trivy also reads settings and secrets. Grype works well with an SBOM |
| **Docker Bench** | a computer with Docker, against the CIS Benchmark | it prints `[PASS]`, `[WARN]` and `[INFO]` |
| **kube-hunter** | a cluster, from outside or inside: which doors answer | it is not being developed any more. **kube-bench** compares the settings with the CIS Benchmark |
| **TruffleHog** | keys in the history of a repository | it can **ask** if the key still works. Gitleaks finds the shape of the key |

In AWS, a key that begins with `AKIA` is long-term, and one with `ASIA` is temporary.

A container can also have a neighbour that lives next to it, in the same pod, and looks at it or helps it: a **sidecar**. If it is there to look for flaws, it is a *sidecar scan*. Somebody asks for it in the settings of each pod, or the cluster adds it by itself to all the new ones (*injection*). In both cases, look for the pods that do not have it: nobody looks at those.

[[cloud]]

## The ones for people

| Name | What it is | What closes it |
|---|---|---|
| **Gophish** | campaigns of false emails **with permission**: who opened, who clicked, who **told us** | look at the last number, and never at who fell |
| **SET** (*Social-Engineer Toolkit*) | false pages and messages, for tests | the same as any phishing |
| **Evilginx** | a false page that sits **between** you and the real one. You type the password and the code, both work, and it keeps the **session** | a security key or a passkey: it looks at the address, and says no. The code of six digits does **not** help |
| **BeEF** | controls the browser of whoever visits a page with its script. It often comes in by an XSS | repair the XSS, a CSP, an updated browser |

All of them look for the same: that you type your password in the wrong place. It is **credential harvesting**. In your records it looks like one login page that you do not know, visited from the link of an email.

Two more, without a program of their own. In a **watering hole** they do not write to you: they poison a page that all your trade visits, such as the one of the lamp makers, and wait. The sign: several people visit the same good page, and right after it their computers ask for a script or a file from a place that nobody knows. It is closed with an updated browser, a filter for what goes out, and by telling the owner of the page. And **eavesdropping** is to listen: the call in the train, or the network without encryption.

[[session]]

## Which one would you take?

An exam rarely asks *what is Nikto?* It gives a case, with three details, and four names. Read the details in this order: **what may I touch?** (only public lists, or also the machine), **what is it?** (a web page, a cloud, people), and **how quiet or how careful must it be?**

Words that are easy to mix up:

| | |
|---|---|
| **LFI** · **RFI** | the page includes a file that is **already in the server** · or one that it **brings from another place** |
| **SQL injection** · **LDAP injection** | the text of a stranger becomes part of a question to the database · or to the **directory**, where a `*` can mean *anybody*. In the record you see `*`, `(` and `)` in the box of the name. It is closed as the other one: escape those characters, and accept only the ones that a name can have |
| a **collision** | two different files with the same hash. It happens in MD5 and SHA-1, so a signature made with them can fit another document. Use SHA-256 |
| **session fixation** · stealing a session | you log in with a session number that the **thief** chose · the thief takes yours. For the first one, the number changes at the login |

[[choose]]

[[note]]

## What you can do now

You can read a strange name in a record and say what it was asking, and if you should run. You can separate what looks at lists from what knocks at the door. And you know which of these programs should be yours, before they are somebody else's.

Write your five lines in the notebook: the five names that were new. In **Inside the House** come the programs that work when somebody is already in.
