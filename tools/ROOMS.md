# How to write a room

## The one rule

**The student never needs anything that has not been taught before.** Nobody can integrate without knowing how to add.

- The student is a second-year software engineer: knows Java and some SQL, and starts from zero in everything else (terminal, networks, web, Python, cryptography, Windows). English is their second language.
- The rooms of stages 0, 1 and 4 form **one chain** (`needs` in `tools/catalog.txt`). A room may use everything taught earlier in the chain, and nothing else.

  `rules → shell-1 → shell-2 → bash-1 → net-1 → net-2 → http-1 → proxy-1 → py-1 → py-2 → crypto-1 → win-1 → gate-1 → soc-1 → logs-1 → siem-1 → sigma-1 → pcap-1 → ids-1 → phish-1 → winlog-1 → hunt-1 → mal-1 → foren-1 → ir-1 → threats-1 → siem-2 → soar-1 → endpoint-1 → gate-4` (and `access-1` comes after `proxy-1`)

  The rooms of the other stages leave that chain and use what is in their `needs`, and in the `needs` of those:

  `access-1 crypto-1 py-2 → pass-1` · `access-1 → sqli-1 → path-1 → xss-1 → cmd-1 → upload-1` · `upload-1 pass-1 → auth-1 → csrf-1 → enum-1 → pass-2 → recon-2 → recon-1 → sqli-2 → juice-1 → gate-2 → ssrf-1 → xxe-1 → deser-1 → jwt-1 → api-1 → review-1 → llm-1`, and `llm-1 threat-1 supply-1 → gate-5` · `cloud-1 review-1 → cloud-2` · `gate-1 → vuln-1` · `gate-1 → harden-1` · `access-1 logs-1 → errors-1` · `errors-1 py-2 → logic-1` · `errors-1 sigma-1 → pipeline-1` · `pipeline-1 vuln-1 → supply-1` · `logic-1 pass-1 → threat-1` · `supply-1 harden-1 → cont-1` · `gate-2 harden-1 → shells-1 → privesc-1 → privesc-2 → services-1 → services-2` · `crypto-1 harden-1 → cloud-1` · `win-1 crypto-1 → ad-1` · `threat-1 vuln-1 → method-1 → report-1 → grc-1` · `endpoint-1 → case-1 → winlog-2 → foren-2 → mem-1 → mal-2` · `ids-1 → pcap-2 → zeek-1` · `services-2 vuln-1 → scan-1 → harden-2` · `llm-1 → include-1 → nosql-1 → browser-1 → proxy-2 → js-1` · `review-1 → mobile-1` · `ad-1 harden-1 → win-2`, and `win-2 winlog-2 → ad-2` · `iam-1 siem-2 → m365-1` · `arch-1 → arch-2` · `crypto-1 harden-1 → crypto-2` · `grc-1 → data-1`, and `grc-2 data-1 → iso-1`

- Inside a room, a question uses only what is **above** it. A hint guides: it is never the only place where a command, an option, a symbol or an idea is explained. The same goes for solutions.
- If something was taught many rooms ago, remind it in one short sentence, with the title of that room in bold. Do not teach it twice.
- A Gate only combines. It never needs anything new.

## Where each basic is taught

| Where | What |
|---|---|
| shell-1 | `pwd ls cd cat man head tail less grep` (`-i`, `^`), `*`, paths, Tab, Control+C, quotes, the pipe, `wc -l`, `sort` (`-n -r`), `uniq -c`, `find`, `2>/dev/null`, and making and moving files: `mkdir cp mv rm`, `echo`, `>`, `>>` |
| shell-2 | users, root, `/root`, `ls -l`, `chmod`, `id`, groups, `./`, `sudo`, processes, PID, `ps aux`, command line |
| bash-1 | variables, `$( )`, quotes, exit codes, `$?`, `exit`, `&&`, `\|\|`, `;`, `grep -q`, `[ ]`, `if … then … fi`, `for`, `seq`, `while read`, `<`, `nano`, scripts, `awk '{print $2}'`, `cut -d -f` |
| net-1 | IP, ports, `ip`, `getent`, `nc`, `nmap`, firewall, `ss`, `ps -p`, `station` |
| net-2 | packets, `tcpdump`, HTTP and HTTPS in one sentence, encrypted |
| http-1 | requests, methods, status codes, headers, HTML, forms, cookies, sessions, `curl` (`-i -s -d -b -L`, a port in the address) |
| proxy-1 | Burp, `curl -A` |
| py-1, py-2 | Python |
| crypto-1 | `sha256sum` (`-c`, several files with `*`), `ssh USER@MACHINE`, `base64 -d`, `openssl`, signatures, certificates |
| win-1 | accounts and services of Windows, PowerShell, CSV files, `getent group sudo` |
| logs-1 | the lines of `auth.log`, `grep -v -c -o -E`, `\.`, `sort -u`, `useradd`, cron |
| sigma-1 | rules, YAML, `curl -o`, `curl -T`, `wget` |
| access-1 | reading and repairing a method of `App.java` with `nano`, Control+W, `restart-site`, a cookie jar (`curl -c`), authentication and authorisation, `cut -d' ' -f3,5` |
| sqli-1 | text that becomes a command, `PreparedStatement`, a list of what is allowed, `GRANT`, `%27` and the other characters of an address, `tail -1`, `$` at the end in `grep` |
| path-1 | `..` in an address, `normalize` and `startsWith` of a `Path`, a number instead of a path, `chmod 750` on a folder, `grep -A`, looking at what is rare |
| xss-1 | tags, `<script>` and where it runs, stored and reflected, `Web.escape` at the exit, `javascript:`, CSP, `HttpOnly`, `reply.header` |
| cmd-1 | `sh -c`, `&`, `ProcessBuilder` with a list, `--`, the record of the programs that start |
| upload-1 | forms with files, `curl -F`, `file`, `grep -v`, the first bytes of a file, `UUID` for a name, `nosniff` |
| auth-1 | a session dies in the server, answers that say who is a customer, a code for one person and one time, `Map.remove(key, value)`, closing the other sessions |
| csrf-1 | a `GET` never changes anything, hidden fields, a token for each session, `SameSite`, the header `Origin` |
| enum-1 | what is in the folder and no page uses, `robots.txt`, the list of a folder, `find -type f`, `cut -f2-`, `grep -rq`, `curl -o /dev/null -w`, lists of names against a website |
| pass-2 | brute force, spraying and stuffing, a lock that hurts the owner, `request.address`, `429`, the code of the telephone (TOTP), no session before the second step, OTP, HOTP and TOTP, the password manager |
| recon-2 | metadata with `exiftool` (`-GPSPosition`, `-all=`), notes in HTML, the public list of certificates, `grep -e`, what has to be a secret and what does not, looking only at yourself |
| recon-1 | what a permission says, a wide map and then a slow one, `nmap -oN`, `0.0.0.0` against `127.0.0.1`, `diff`, who makes a map in the records of a firewall |
| sqli-2 | blind injection: the answer yes or no, and the clock; working out from the records what was taken, `split("|")` |
| juice-1 | working without a guide: be a customer first, a table of what the site receives, when to change and when to ask, the tools of the browser, the access log of a web server |
| ssrf-1 | who decides where the server goes, addresses from inside, a name that points inside, jumps, `InetAddress`, `URI`, `matches` with `[0-9]+`, `throw` |
| xxe-1 | XML, `DOCTYPE`, entities, the switches of two readers of Java, UTF-16 and `iconv`, `grep -l` |
| deser-1 | objects turned into bytes, `readObject` acts before you ask, `ObjectInputFilter`, a text instead of an object, looking again at what comes back, `grep -L`, `grep -B` |
| jwt-1 | JWT: three pieces, who decides how it is checked, a secret from `/dev/urandom`, `exp`, the role of today, OAuth in one drawing (`redirect_uri`, `state`, `aud`), one card in two hands |
| api-1 | an API and its verbs, `curl -H`, `curl -X`, only what is shown goes out, only what may change comes in, an old version with other rules, who still uses it |
| review-1 | reading code without running it: the doors, the places that hurt, going backwards, protections that do not protect, what is missing, a note for a colleague |
| llm-1 | one text for rules and data, tools for each task, a yes from a person, the permission of whoever asks, the answer of a model is the text of a stranger, poisoning, taking a model or a session, may it decide about people? |
| gate-3 | nothing new: the exam. Two doors and two ways in, six ways to become root, a night in four records, and two machines without a guide in TryHackMe |
| gate-5 | nothing new: the exam. Seven mistakes next to protections that seem enough, versions number by number, an audit |
| shells-1 | the three wires of a shell (`/proc/PID/fd`), a door and a call, `ss -tnp`, `ps axf`, `kill PID`, the firewall for what goes out (`nft`, `ip daddr`), the shape of a call in the records, what a stranger asks first |
| privesc-1 | what else a favour of root can do: `sudo` (another file, another program, any words), the letter `s` and `find -perm -4000` against a clean list, the thread of `cron` to its end; `chgrp`, `chown -R`, `chmod u-s`, `usermod -aG`, `ls -ld`; the parent of a shell of root |
| privesc-2 | what somebody has left behind: `grep -ri`, changing a password before deleting it, a service only for inside that runs as root, `runuser -u`, capabilities (`getcap -r /`, `setcap -r`), `$PATH` and `type -a`, many different things in a short time, a list of your own |
| services-1 | who can knock, what it asks for, what it gives: shares with `smbclient` and `smb.conf` (`guest ok`, `valid users`), FTP read with `tcpdump` against SFTP, Redis with `redis-cli` and `bind`, how a ransomware looks in the record of a share |
| services-2 | asking twice, for TCP and for UDP (`ss -lunp`); `dig`, `axfr` and `allow-transfer`; SNMP, `public` against version 3, a password in a command line; `VRFY`, an open relay and `mynetworks`; `/etc/exports` |
| cloud-2 | conditions in a policy, who writes each key, what happens when a key does not come (`Not…`, `ForAllValues`), roles for GitHub (`aud`, `sub`), from an action to its command `aws` |
| errors-1 | stack traces as a stranger reads them, `400` and `500`, defaults, a reference number in the page and in the log, `UUID`, `grep -A` |
| logic-1 | `&`, `wait`, `uniq -d`, looking first and acting later, operations in one step (`Set.add`, `synchronized`), the two ends of a range, a program that logs its own decisions |
| pass-1 | `hashlib`, a dictionary attack, salt, PBKDF2 and its rounds, `SecureRandom`, `MessageDigest.isEqual`, renewing old records at the login, length against strange letters, history, age and lists of leaked passwords (k-anonymity) |
| vuln-1 | CVE, CWE, CVSS, EPSS, KEV, `sort -t -k`, `dpkg -l` and `-i`, `zcat`, backporting, mitigations, `station restart`, zero-day against unpatched, unsupported and obsolete, who outside has to know, a disclosure policy |
| harden-1 | a checklist, `0.0.0.0` against `127.0.0.1`, `/etc/passwd` and `nologin`, `/etc/cron.d`, `ssh-keygen`, `ssh-copy-id`, `sshd -t`, `usermod -L -e 1`, `visudo`, least privilege, a list of hashes to compare later |
| pipeline-1 | `git` (`log -p -S`, `show`, `add`, `commit`), a key in the history, Gitleaks, a Semgrep rule, a pre-commit hook, a workflow, tags against hashes |
| supply-1 | direct and transitive libraries, `pom.xml`, an SBOM, typosquatting, checksums of the libraries, fixed versions, when to update, what a code signature proves and what it does not |
| cont-1 | image, layer and container, what the walls are made of, a Dockerfile (`FROM` with a digest, `COPY`, `USER`, two stages), `tar tf` and `tar xf`, a compose file, `cap_drop`, `read_only` |
| cloud-1 | users and roles, buckets, policies in the JSON of AWS (`Effect`, `Action`, `Resource`, `Principal`), a Deny wins, the record of calls, `awk '{print $4, $5}'`, long keys against roles, the five marks of a cloud, public, private, community and hybrid, a program without a server, CSPM |
| ad-1 | domain, domain controller, OU and long name, tickets, `Get-ADUser`, `Get-ADGroupMember -Recursive`, groups inside groups, closing an account, which policy wins, who can become an administrator |
| method-1 | the questions before a job, one page of permission, names and addresses in and out, the seven phases, notes with one clock, stop and call, cleaning up |
| report-1 | the seven parts of a finding, a title that says what happens, a vector of CVSS 4.0, steps that somebody else can repeat, a summary for the boss, what must not be copied |
| tools-1 | the names of the programs from outside (Shodan, Censys, Amass, theHarvester, sqlmap, Gobuster, WPScan, Prowler, Pacu, Trivy, Grype, Gophish, Evilginx, BeEF), search operators, PTR, the categories of NSE, crawling against guessing, the origin behind a CDN |
| tools-2 | online against offline, Responder and relay, LSASS, SAM and NTDS, the names of the attacks on Kerberos, BloodHound, the roads between machines and their traces (`7045`, `wsmprovhost`, `WmiPrvSE`), living off the land, C2, process hollowing, BAS |
| method-2 | kinds of test, OSSTMM, CREST, DREAD, OCTAVE, test cases, changing the aim, deconfliction, choosing an exploit, root cause, peer review, the pieces of a report, four kinds of repair, SSDLC and IAST, secure distribution, client acceptance |
| grc-1 | risk, control and evidence, the register, personal data and the 72 hours, NIS2, ENS, the Cyber Resilience Act, ISO 27001 and SOC 2, the cycle of a risk, KRI against KPI, the four answers to a risk, what breaking a law costs, categories of risk, current mitigations |
| threats-1 | who attacks and why, the names of the tricks for people and of the families of malware, the Cyber Kill Chain, the Diamond Model, the Pyramid of Pain, TLP, `grep -F -w -f LIST`, `cut -c`, a list of indicators and what it does not have, motives, a false voice or logo, where the news of a threat come from, the life cycle of an attack |
| siem-2 | the same question in SPL and in KQL: search, keep, count, order; `timechart` and `bin`, `has` against `contains`, counting different people, translating a rule, one address with many people behind it |
| soar-1 | MTTD and MTTR, what a machine may do alone, a playbook in Python with four limits (ours, for how long, a brake, what happens when it breaks), `elif`, `is None`, who can cause the alert, a model that believes what the attacker wrote, playbook, runbook and SOP, a ticket that opens by itself, is it worth automating?, anomaly detection, chatbot against agent, guardrails |
| siem-3 | a live OpenSearch: indexes, the last record of each machine, a pipeline with `grok` and `date`, time zones by name, `on_failure`, mapping (`text`, `keyword`, `date`, `ip`), reindex, normalising (ECS), a network in one question |
| endpoint-1 | an inventory, a disk that is read without a password, LUKS and its slots (`cryptsetup`), getting rid of a disk, antivirus against EDR, isolating, BYOD and MDM, DLP and `[0-9]{4}`, traps (honeytokens), the life of a laptop in five steps, XDR, orders of an MDM, the family of the traps (honeypot, honeyfile, canary account) |
| resil-1 | RPO and RTO, a copy that is tried (`tar tzf`, `xzOf`, `xzf -C`), a program of copies that does not lie, 3-2-1 and a copy that nobody can change, what is switched on first, RAID is not a copy, a drill around a table, high availability, clusters, capacity, MTBF and MTTR, the kinds of test of a plan |
| grc-2 | policy, standard, procedure and guideline, the two surnames of a control, six questions before a change, suppliers and the initials of a contract, SLE and ALE, audits, SOC 2 of type I and II, the number that matters in a campaign, the papers of a company by name, defence in layers, who learns what (awareness and training), a culture where a mistake is told, the four canons of ISC2, compliance monitoring, the four moments of training |
| ot-1 | Purdue, PLC and registers, Modbus, DNP3, BACnet, MQTT, CoAP, CAN, SPAN and TAP, channels, deauthentication, the programs of the air, badge cloning, MobSF, ADB, Drozer, Frida, Scapy, tcpreplay |
| scan-2 | reading Angry IP Scanner, Masscan, Nmap, Nessus, OpenVAS (QoD), Nikto, Nuclei, ZAP, Metasploit `check`, Recon-ng and Maltego, `grep -l`, `tail -n +2`, `less -S` |
| plan-1 | the seven parts of an incident plan, declaring, two people for each role, who tells whom, tabletop, simulation and purple team, release from isolation, symptom, contributing factor and root cause, after action report |
| iam-1 | joiner, mover and leaver, DAC, MAC, RBAC and ABAC, permissions that pile up, separation of duties (`uniq -d`), real second factors and passkeys, SAML in base64, an account for emergencies, an access review, identity proofing, provisioning, FAR, FRR and CER, tokens, access for a visitor and just in time, SSO against federation, global, local and service accounts, a policy on paper and in the system |
| arch-1 | a flat network and the blast radius, OSI, zones and deny by default, DHCP, IPv6 as a second door, ARP and somebody in the middle, Wi-Fi and the evil twin, VPN against zero trust, OT, micro-segmentation, WIPS, which guard stands where |
| iac-1 | reading Terraform (`resource`, `var`), the state and its secrets, `plan` before `apply` and what `-/+` destroys, a Deployment without root and without the machine, a `Secret` is base64, `cluster-admin`, `tf-check` and `yaml-check` |
| kube-1 | the real API server of Kubernetes: `kubectl get`, `describe`, `apply`, `auth can-i --as`, Role and ClusterRole with their bindings, `create pods` as a road to the secrets, Pod Security (`enforce=restricted`), the token of a pod, NetworkPolicy and its dashes, the audit log |
| cms-1 | looking after a CMS: which extension today, switched off is not gone, comparing with the original (`diff -rq`), a program among the photos, an administrator nobody knows, `wp-config.php`, the order of an update |
| pivot-1 | segmentation and the machine with a foot on each side, `ssh -J`, `scp`, a tunnel with `-L` (and what `-R` and `-D` are), `Match User` with `PermitOpen`, a firewall by address on the machine behind, a crossing at night, DNS tunnelling, the jump host |
| threat-1 | drawings with their borders of trust, STRIDE, the four answers to a threat, misuse stories, requirements that can be tested |
| pcap-2 | `tshark -z io,phs` and `conv,tcp`, `tcpdump -x` and `-F`, `$((0x80))`, TTL, flags in hexadecimal, fragments, ICMP, capture filters (`ip[6:2]`), SNI, JA3 and JA4, ECH, QUIC, `docker cp` |
| zeek-1 | `zeek -r`, `zeek-cut`, `conn_state`, `uid`, where the sensor sits, adding with `awk`, `{30}` in `grep -E`, `sys.stdin`, `and`, jitter, NetFlow and IPFIX |
| case-1 | severity against priority, event, alert, case and incident, pulling a thread, enrichment and its limits, OPSEC, facts against opinions, competing hypotheses, three ways to close, escalation, handover, `grep -E 'A\|B'`, `tar -czf`, evidence that is not of a computer, asking for it before it is deleted |
| winlog-2 | Sysmon 1, 3, 7, 11, 13 and 22; 4688 against Sysmon 1; `ProcessGuid`, the tree of Windows, programs used for something else, 4104, 7045, 4698, WMI, Autoruns, `ConvertFrom-Json`, `Get-WinEvent -FilterHashtable`, include and exclude in Sysmon |
| foren-2 | triage and KAPE, hives and five keys, Prefetch, Amcache against having run, the two dates of the MFT, `$I` and `$R`, LNK, `csv.DictReader`, `text[:19]`, `timedelta`, `sort()`, `a or b`, proved, probable and not known |
| mem-1 | order of volatility, `vol` and nine plugins, normal parents, hidden processes, `cut -f` at tabs, `strings -e l`, code without a file and its false positives, why a hash fails in memory, clean or build again |
| mal-2 | macros and `vbaProject.bin`, `unzip -l -p`, `for f in FOLDER/*`, the words of olevba, `[::-1]`, `ZoneId`, the reports of a sandbox and their silence, entropy, sections and imported functions, defanging, YARA `nocase` and `any of ($x*)` |
| scan-1 | `column -s, -t`, `dpkg -S`, Lynis, `sshd -T`, a scan with an account and without one, false positives and negatives, exceptions, deadlines |
| harden-2 | the rules of auditd, `auid`, `ausearch`, `aureport`, an AppArmor profile, the modes of SELinux, PAM, `pwscore`, `uname -r`, needrestart, `ld.so.conf.d`, `gpasswd -d` |
| win-2 | share against NTFS, UAC, open services, `Compare-Object`, `Select-Object -Unique`, `Format-List`, baseline and drift, ASR, AppLocker by publisher, path or hash, LAPS, audit, pilot and everybody, an exception with an owner and a last day, `try-monday`, gMSA |
| ad-2 | the two tickets, 4768, 4769, 4771, 4776, 4662, 4738 and 4728, RC4 (`0x17`) against AES, gMSA, pre-authentication, delegation, tiers, Protected Users, who copies the directory, templates, krbtgt twice |
| ad-3 | a living Samba domain: `kinit`, `klist`, `ldapsearch` with a ticket, `userAccountControl` as a sum, the two long rules of LDAP, `samba-tool` (users, groups, password rules), `grep -o`, logins in JSON |
| m365-1 | tenant, consent and roles, `SigninLogs`, `AuditLogs`, `OfficeActivity`, impossible journeys, legacy sign-in, mailbox rules, the false invoice, conditional access (`whatif`), closing an account in order, how long the records last, KQL `make_set` and `min` |
| kql-2 | the tables of Defender and Sentinel (`SigninLogs`, `EmailEvents`, `UrlClickEvents`, `Device…`, `CloudAppEvents`), `getschema`, `ago`, `extend`, `arg_max`, `mv-expand`, `let`, `join` and its kinds, `between`, `in~`, what a custom detection rule asks for |
| sentinel-1 | workspace, content hub, connectors and their tables, the roles of Sentinel and their scope, `Usage`, `Heartbeat`, DCR (XPath, facilities, `transformKql`), AMA and Arc, analytics tier and data lake, Azure Policy with a remediation task |
| sentinel-2 | the kinds of analytics rule, `queryFrequency` and `queryPeriod`, `ingestion_time()`, watchlists, entity mapping, alert and incident grouping, suppression, automation rules and their order, playbooks and their trigger, anomaly rules and UEBA |
| mde-1 | Defender for Endpoint: advanced features, device groups with rank and automation level, ASR from Audit to Block with one exclusion, the timeline with `union`, SHA-256 against names, investigation package, isolate and contain, live response, indicators |
| xdr-1 | which Defender product sees what, `AlertInfo` with `AlertEvidence`, consent phishing, `MicrosoftGraphActivityLogs`, a service account in a new place, KeyQL, actions for each entity, attack disruption, alert tuning, retention of the audit, Security Copilot |
| hunt-2 | which `Device…` table answers what, `ThreatIntelIndicators` and old indicators, `$left` and `$right`, bookmarks, KQL jobs in the data lake, summary rules, a notebook that finds a rhythm, the MCP server, blast radius and choke point |
| portal-1 | Windows Event Forwarding (source and collector initiated, `wecutil`), the MITRE page of Sentinel, which page for which problem (Threat Explorer, DLP, insider risk, Defender for Cloud, app governance, threat analytics, workbooks), which button, Security Copilot and SCU |
| arch-2 | access port, trunk and tag, 802.1X and RADIUS, MAB, NetFlow, SPAN and TAP, the phases of IPsec (`tunnel`), proxies and WAF, `%6C`, DDoS, DNSSEC and DoH, `cut -d'?'`, the state of a computer before it comes in, web filters, layer 4 against layer 7, which way in for each one, one box and the day that it breaks (fail open or closed) |
| crypto-2 | `genpkey`, a CSR with its names, the chain and the middle one, `s_client`, whose key is this (`cmp -s`), revoking and the CRL, OCSP, TPM, HSM, KMS and escrow, post-quantum |
| include-1 | ten lines of PHP, a piece that is run and not read, `php -l`, filters that fall short, decoding and then looking at the whole text, `^…$`, a template is never made of what the visitor writes, `===` |
| nosql-1 | questions that are objects (`$ne`, `$regex`), types at the door (`instanceof String text`), LDAP and XPath with gaps, GraphQL: schema, introspection, permission by field, a limit of fields and levels |
| browser-1 | origin, CORS with a list (`Set.of`, `contains`), `Vary: Origin`, preflight, `frame-ancestors` and `X-Frame-Options`, the `Origin` of a WebSocket, `postMessage`, the headers of a page |
| proxy-2 | proxy, cache, CDN and balancer, the key of a cache, `X-Cache`, the name from the settings, the last `X-Forwarded-For`, `Cache-Control`, `Vary`, `Content-Length` against `Transfer-Encoding` |
| js-1 | JavaScript against Java, minified and obfuscated, `node -p`, `unfold`, never running it, `integrity`, `script-src`, DOM XSS, `textContent`, `new URL().origin`, a table of places, prototypes, `Object.hasOwn` |
| mobile-1 | `jar tf`, the manifest, `exported`, the network configuration, pinning, secrets in a package, private drawers, WebView bridges, the signing key, MASVS, reading the report of a tool |
| dast-1 | ZAP with a plan in YAML (`spider`, `passiveScan-wait`, `activeScan`, `alertFilter`, `exitStatus`), a false alarm silenced in one place, what a scanner did not visit (`grep -v -x -F -f`), `curl -G --data-urlencode`, `form-action` and `base-uri`, what DAST never sees |
| data-1 | four boxes, owner and custodian, giving the answer and not the table, tokens and masks, pseudonymous against anonymous, how long data is kept, in which country it is, kinds of data, their life from birth to the bin, controller and processor, the rights of a person, a legal hold |
| iso-1 | the ISMS and its scope, the Statement of Applicability, sampling, major and minor nonconformities, NIST CSF, CIS Controls, the clock of DORA, the levels of the AI Act, answering a questionnaire, first, second and third party audits, attestation, tests of four kinds, gap analysis, law against industry standard |
| phish-1 | spear phishing and whaling, DKIM broken by itself, BIMI, messages of the telephone |
| siem-1 | how a record arrives (syslog, agent, API), severities, a dashboard, joining two halves of a story |
| soc-1 | from a fear to a rule (use case) |
| ir-1 | the order of an incident, the first evidence, containing, cleaning and recovering, who has to know, police and ransom, the plan with its roles, training, internal and external advisory, five whys and root cause, the post-incident report |
| ids-1 | rules of a firewall (`nft`), rules of Suricata, a rule that is too noisy, NIDS, NIPS, HIDS and HIPS against EDR |
| foren-1 | an image and its hash, the line of time, deleted files, a write blocker, `dd`, image, snapshot and backup, e-discovery |
| winlog-1 | 4624, 4625, 4672, 4720, 4732 and their fields, PowerShell with records, 4740, a hole in the record (1102, 1100) |
| signs-1 | the signs of twelve attacks in records, did it work?, `Origin` and the three marks of a cookie, extensions, ARP, replay, when to copy the memory, `grep -E 'A\|B'`, `cut -d: -f1,2` |
| place-1 | where a program can live, the four costs, lock-in, what cannot be moved (duty), scaling up and out, power and environment, ease of recovery, open source against proprietary |
| doors-1 | controls of a building and four sensors, comparing two records with `diff`, tailgating, cloned cards, visitors, key register, skimming, Bluetooth, NFC, RFID, jamming, WEP to WPA3 (SAE), WPS, heat map |
| change-1 | who depends on a thing, CAB, freeze, downtime and window, allow lists after a move, restarts and their order, fail forward, version of papers, SOP, `grep TEXT FOLDER/*` |
| vendor-1 | MSP, SaaS and logistics, a stolen token, RFI, EOI, RFP, RFQ, conflict of interest, limits, ROSI, MOA against MOU, vendor registry, exit clause, SLI, SLO and SLA, assurance mechanisms |
| exam-1 | the official words of Security+ for what the other rooms explain with simple ones |
| bridge-1 | which exam of HTB or OffSec, an entrance test, the order of the outside exercises |
| cap-1, cap-2, mock-1, mock-2, mock-3, cap-3, career-1 | nothing new: a whole job, a company to defend, three rehearsals with a clock (machines, defence, code), two real programs, and the first job |

## Words

- What you type is a **command**, always. "Order" is only for the order of things.
- Short sentences, one idea in each. Explain a word the first time it appears.
- A drawing first, then the text. No long blocks: the reader starts skimming.

## The lesson (`lesson.md`)

- Each `## Title` is a **step**. The page shows one open step at a time, with its questions inside, so a step is short and has at most two or three questions. The title must make sense in a list.
- `[[task-id]]`, alone on its line, places a question.
- A block that starts with ` ```run ` gives every line a button that writes it in the terminal. Use it for commands that work exactly as they are, on the machine of that room and at that moment. In an example session, whatever follows a prompt such as `student@target:~$ ` gets the same button. Nothing else gets one: not the drawings, not the examples with invented names.
- Never put the command that answers a question in a `run` block: the example is a click, the exercise is theirs.
- Notes such as `◄── the user` go beside example output, never beside something that the reader will type. For a list of commands with their meaning, use a table.
- It ends with "What you can do now", the five lines for the notebook and the title of the next room.

## The questions (`room.json`)

- `ask` says exactly what to write as the answer: "only the name", "with its ending". The page also shows the shape of the answer (`***.***`).
- `commands` is the list that the student opens beside the terminal: `["ls -a", "also shows the hidden files"]`. One entry for each command or option that **this** room teaches for the first time, in the order of the lesson. First, what you type, with capitals for the gaps (`grep WORD FILE`); then what it does, in twelve words at most. For something that is not typed in the shell (Python, YAML, a filter, a rule), add a third value, `"code"`: `["max(ages, key=ages.get)", "the key with the highest value", "code"]`.
- Three hints for each question. In a Gate, the first one only says which room to look at.
- Each room has a reminder in `rooms/recaps.json`: 20 to 60 words with what the others assume when they name it. It opens with a click on the name of the room, in bold, in any lesson. The short route of a certification (`route.js`) leaves rooms out, so a sentence such as "you know this from **X**" has to make sense with that reminder and nothing else.
- `npm test` fails if a hint or a solution uses a command or an option that is not in the `commands` of this room or of an earlier one.

## Try it

- A seed for `awk` is `$((RANDOM * 32768 + RANDOM))`. With `$RANDOM$RANDOM`, one start in four gave the awk of Debian a number that is too big, and then the case is always the same one.

| Command | What it does |
|---|---|
| `npm test` | the quick tests: the rule above, the shape of the files |
| `tools/dry-site.sh ROOM` | for a website in Java: starts it without Docker, solves the room, and tries the checks before and after the fix. With `-k` it leaves you inside |
| `tools/dry.sh ROOM` | for a case that a `gen.py` invents: makes it five times and solves it |
| `npm run verify` | the real one, with Docker. It also types every example of the lesson |

GitHub runs the last one after every push, on two kinds of processor.
