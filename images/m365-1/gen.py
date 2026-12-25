import csv, json, os, random, sys
from datetime import datetime, timedelta
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
R = random.SystemRandom(); start = datetime(2027, 10, 1); MON = 3 * 86400          # from Friday the 1st to Monday the 4th of October, 08:40 UTC, which is 10:40 in Spain
at = lambda s: (start + timedelta(seconds=int(s))).strftime("%Y-%m-%dT%H:%M:%SZ")
def table(name, head, rows):
    with open(name + ".csv", "w", newline="") as f: w = csv.writer(f, lineterminator="\n"); w.writerow(head.split()); w.writerows([at(r[0]), *r[1:]] for r in sorted(rows))
def lines(name, rows): open(name, "w").write("\n".join(rows) + "\n")
upn = lambda p: p + "@lantern.example"
people = "ada leo nina tom mia omar iker sara hugo lena paul ines bruno clara diego elsa fran gala ivan jana luca marta noel olga pia raul sonia teo yago".split()
nums = R.sample(range(5, 250), len(people)); home = {p: f"198.51.100.{n}" for p, n in zip(people, nums)}
office = "192.0.2.10"; far = [f"203.0.113.{n}" for n in R.sample(range(5, 250), 9)]
bad, vpn, mobile, hotel, *spray = far; lands = R.sample(["RO", "NG", "BR", "VN", "TR", "ID", "MX", "UA"], 6); evil, *others = lands
some = [p for p in people if p not in ("ada", "nina", "leo")]
old, rover, forgotten = R.sample(some, 3); tunnel = R.sample([p for p in people if p not in (rover, old)], 4)
twice = set(R.sample([p for p in people if p not in (old, forgotten)], 11)) | {"vera", "ada"}      # the second step has been switched on one person at a time
BROWSER, MODERN, SMTP = "Browser", "Mobile Apps and Desktop clients", "Authenticated SMTP"
apps = ["Outlook", "Office 365 SharePoint Online", "Microsoft Teams", "Shop panel"]
SAY = {"0": "", "50126": "Invalid username or password.", "500121": "Authentication failed during strong authentication request."}
S = []
def sign(t, who, app, ip, land, client, code="0"): S.append((t, upn(who), app, ip, land, client, code, SAY[code], ("multi" if who in twice and client != SMTP else "single") + "FactorAuthentication", "notApplied"))

# A normal life: Friday, a little at the weekend, and Monday until eleven
def moment():
    d = R.choices([0, 1, 2, 3], [60, 4, 3, 33])[0]
    return d * 86400 + (R.triangular(5.6 * 3600, 18 * 3600, 8.5 * 3600) if d < 3 else R.triangular(4.8 * 3600, 8.6 * 3600, 7.2 * 3600))
for p in people:
    for _ in range(R.randint(52, 62)):
        t = moment(); ip = office if t % 86400 < 14 * 3600 and not 86400 < t < MON and R.random() < .7 else home[p]
        if R.random() < .04: sign(t - 25, p, "Outlook", ip, "ES", BROWSER, "50126")
        if p in twice and R.random() < .05: sign(t - 40, p, "Outlook", ip, "ES", BROWSER, "500121")
        sign(t, p, R.choice(apps), ip, "ES", R.choice([BROWSER, MODERN]))
# Four go out through the VPN that the company pays for, and one telephone goes out to the internet through another country
for p in tunnel:
    for _ in range(R.randint(5, 9)): sign(moment(), p, R.choice(apps), vpn, "NL", MODERN)
for _ in range(R.randint(9, 14)): sign(moment(), rover, "Outlook", mobile, "FR", MODERN)
# The printer, and an old program that nobody remembers
for _ in range(R.randint(30, 40)): sign(moment(), "printer", "Office 365 Exchange Online", office, "ES", SMTP)
for _ in range(R.randint(7, 12)): sign(moment(), old, "Office 365 Exchange Online", office, "ES", SMTP)
# Noise from outside, which gets in nowhere: password spraying by the old door
for ip, land in zip(spray, others):
    t = R.randint(3600, MON)
    for p in R.sample(people + ["vera", "info", "printer"], R.randint(14, 24)): sign(t, p, "Office 365 Exchange Online", ip, land, SMTP, "50126"); t += R.randint(30, 300)
# Vera is at a fair in Lisbon since Friday
for _ in range(R.randint(14, 20)): sign(min(moment(), MON + 30900), "vera", R.choice(apps[:3]), hotel, "PT", R.choice([BROWSER, MODERN]))
# And somebody has her password. They ask her telephone again and again, until she says yes
n = R.randint(9, 23); t = MON + R.randint(int(1.2 * 3600), int(2.2 * 3600))
for _ in range(R.randint(1, 3)): sign(t, "vera", "Outlook", bad, evil, BROWSER, "50126"); t += R.randint(20, 60)
for _ in range(n): sign(t, "vera", "Outlook", bad, evil, BROWSER, "500121"); t += R.randint(65, 170)
inside = t; sign(inside, "vera", "Outlook", bad, evil, BROWSER)
for k in (700, 2400, 5200): sign(inside + k + R.randint(0, 300), "vera", R.choice(apps[:2]), bad, evil, BROWSER)
for _ in range(R.randint(2, 4)): sign(moment(), "vera", "Outlook", hotel, "PT", BROWSER, "500121")      # these ones are hers, from the hotel
table("SigninLogs", "TimeGenerated UserPrincipalName AppDisplayName IPAddress Location ClientAppUsed ResultType ResultDescription AuthenticationRequirement ConditionalAccessStatus", S)

# What changes in the directory
app = R.choice(["PDF Easy Reader", "Invoice Helper", "Quick Scan", "Mail Cleaner", "Signature Studio"])
A = [(moment(), upn(p), "Consent to application", x, "success") for p, x in zip(R.sample(people, 5), ["Lamp Planner: User.Read", "Meeting Notes: User.Read Calendars.Read", "Travel Cards: User.Read", "Meeting Notes: User.Read Calendars.Read", "Colour Picker: User.Read openid"])]
A += [(R.randint(9 * 3600, 12 * 3600), upn("ada"), "Consent to application", "Help Desk: Mail.Read User.Read", "success")]
A += [(moment(), upn(p), "User registered security info", "Authenticator app, new telephone", "success") for p in R.sample(people, 2)]
A += [(moment(), upn("ada"), o, x, "success") for o, x in [("Add member to group", R.choice(people) + " to Warehouse"), ("Add member to group", R.choice(people) + " to Sales"), ("Reset user password", upn(R.choice(people))), ("Update user", upn(R.choice(people)))]]
A += [(inside + R.randint(100, 260), upn("vera"), "User registered security info", "Authenticator app, new telephone", "success"),
      (inside + R.randint(300, 600), upn("vera"), "Consent to application", f"{app}: Mail.Read User.Read offline_access", "success")]
table("AuditLogs", "TimeGenerated InitiatedBy OperationName TargetResources Result", A)

# What is done with the mail and with the documents
firms = dict(zip(R.sample(["North Glass", "Copper & Sons", "Bright Bulbs", "Oak Boxes", "Silk Shades", "Fast Vans", "Blue Cables", "Paper Moon"], 7), [R.randrange(10**19, 10**20) for _ in range(7)]))
fake = R.choice(list(firms)); domain = lambda f: f.lower().replace(" & ", "-").replace(" ", "-") + ".example"
folder = R.choice(["RSS Feeds", "Conversation History", "Notes", "Junk Email", "Archive"])
O = []; do = lambda t, who, ip, op, load, obj="", par="": O.append((t, upn(who) if who != "anonymous" else who, ip, op, load, obj, par))
W = [("Newsletters", "news.example", "Reading"), ("Orders", "shop.example", "Orders"), ("Holidays", "holidays.example", "Staff"), ("Fairs", "fair.example", "Fairs"), ("Transport", "vans.example", "Transport")]
for p, (a, b, c) in zip(R.sample(people, 5), W): do(moment(), p, office, "New-InboxRule", "Exchange", "", f"Name={a}; FromAddressContainsWords={b}; MoveToFolder={c}")
do(inside + R.randint(700, 1000), "vera", bad, "New-InboxRule", "Exchange", "", f"Name=.; FromAddressContainsWords={domain(fake)}; MoveToFolder={folder}; MarkAsRead=True")
for _ in range(170): p = R.choice(people); do(moment(), p, R.choice([office, home[p]]), R.choice(["Send", "MailItemsAccessed", "MailItemsAccessed"]), "Exchange")
for _ in range(R.randint(16, 25)): do(moment(), "vera", hotel, R.choice(["Send", "MailItemsAccessed"]), "Exchange")
for k in range(R.randint(9, 14)): do(inside + 1000 + k * R.randint(50, 80), "vera", bad, "MailItemsAccessed", "Exchange")
sent = inside + R.randint(3000, 4200); do(sent, "vera", bad, "Send", "Exchange")
docs = ["/Warehouse/shelves.xlsx", "/Sales/prices-2028.xlsx", "/Design/new-lamp.pdf", "/Sales/customers.xlsx", "/Staff/holidays.xlsx", "/Accounts/salaries.xlsx"]; R.shuffle(docs)
leak, *quiet = docs; press = ["/Press/catalogue.pdf", "/Press/photos.zip"]
crowd = [f"203.0.113.{n}" for n in range(1, 255) if f"203.0.113.{n}" not in far]
def link(doc, who, n, most):                                                          # n addresses open it, some of them more than once
    t = R.randint(6 * 3600, 12 * 3600); do(t, who, office, "AnonymousLinkCreated", "SharePoint", doc)
    ips = R.sample(crowd, n)
    for ip in ips + [R.choice(ips) for _ in range(most - n)]: do(R.randint(t + 600, MON + 30900), "anonymous", ip, "AnonymousLinkUsed", "SharePoint", doc)
link(leak, R.choice(some), R.randint(11, 16), R.randint(20, 24)); link(press[0], "leo", 41, 60); link(press[1], "leo", 25, 30)
link(quiet[0], R.choice(some), 1, R.randint(26, 33)); link(quiet[1], R.choice(some), 2, 5)       # one customer who opens it many times
for _ in range(220): p = R.choice(people); do(moment(), p, R.choice([office, home[p]]), R.choice(["FileAccessed", "FileAccessed", "FileModified"]), "SharePoint", R.choice(docs + press))
table("OfficeActivity", "TimeGenerated UserId ClientIP Operation OfficeWorkload OfficeObjectId Parameters", O)

# The table of accounts: the account that we have checked for each supplier, and the invoices that are paid today at twelve
iban = lambda n: "ES00" + str(n)                                                       # 00 is never a real check number
moved = R.choice([f for f in firms if f != fake])
lines("suppliers.csv", ["supplier,account,checked"] + [f"{f},{iban(n)},{'2027-06-14 by telephone: they changed their bank' if f == moved else f'2026-{R.randint(1, 12):02d}-{R.randint(10, 28)} by telephone'}" for f, n in sorted(firms.items())])
who = list(firms) + R.sample([f for f in firms if f != fake], 3) + [fake]; R.shuffle(who); num = R.sample(range(2000, 9999), len(who))
rows = []; hit = R.choice([i for i, w in enumerate(who) if w == fake])
for i, w in enumerate(who): rows.append(f"{num[i]},{w},{R.randint(180, 6400) if i != hit else R.randint(9100, 18900)}.{R.randint(0, 99):02d},{iban(firms[w] if i != hit else R.randrange(10**19, 10**20))}")
lines("invoices.csv", ["invoice,supplier,euros,account"] + rows)
lines("nina.txt", ["Monday 4 October, 10:40", "", "Hello. There is something that I do not like.", "",
 "This morning I had an email from Vera, from her real address, inside a conversation that we already had:", f"  \"{fake} has a new bank. Here is the invoice again, with the new account. Please pay it today, I am in meetings.\"", "",
 "The payments go out at twelve. I called Vera, in Lisbon. She has not written to me today. But she says", "that last night the telephone did not stop asking her if it was her, and that then somebody called:", "\"I am from Computers. To make it stop, type the number that I tell you.\" She typed it.", "", "What do we do?", "", "Nina"])

# The policies that Ada is preparing. Seven things are wrong
E = ["emergency-1", "emergency-2"]
P = [{"displayName": "1 A second step for everybody", "state": "enabledForReportingButNotEnforced", "conditions": {"users": {"includeUsers": ["All"], "excludeUsers": E + ["printer", forgotten]}, "applications": {"includeApplications": ["Office365"]}, "clientAppTypes": ["browser", "mobileAppsAndDesktopClients"]}, "grantControls": {"operator": "OR", "builtInControls": ["mfa"]}},
 {"displayName": "2 No old programs", "state": "enabled", "conditions": {"users": {"includeUsers": ["All"], "excludeUsers": E + ["printer"]}, "applications": {"includeApplications": ["All"]}, "clientAppTypes": ["other"]}, "grantControls": {"operator": "OR", "builtInControls": ["block"]}},
 {"displayName": "3 The printer, only from the office", "state": "enabled", "conditions": {"users": {"includeUsers": ["printer"], "excludeUsers": []}, "applications": {"includeApplications": ["All"]}, "clientAppTypes": ["all"], "locations": {"includeLocations": ["All"], "excludeLocations": []}}, "grantControls": {"operator": "OR", "builtInControls": ["block"]}},
 {"displayName": "4 Administrators", "state": "enabled", "conditions": {"users": {"includeRoles": ["Global Administrator"], "excludeUsers": []}, "applications": {"includeApplications": ["All"]}, "clientAppTypes": ["all"]}, "grantControls": {"operator": "OR", "builtInControls": ["mfa", "compliantDevice"]}}]
def pretty(p):
    c = p["conditions"]; j = json.dumps
    return "\n".join([f'  {{ "displayName": {j(p["displayName"])},', f'    "state": {j(p["state"])},', '    "conditions": {', '      "users": {'] + [f'        {j(k)}: {j(v)}{"," if k != list(c["users"])[-1] else ""}' for k, v in c["users"].items()] + ["      },"]
     + [f'      {j(k)}: {j(v)}{"," if k != list(c)[-1] else ""}' for k, v in c.items() if k != "users"] + ["    },", f'    "grantControls": {j(p["grantControls"])} }}'])
lines("policies.json", ["[", ",\n\n".join(map(pretty, P)), "]"])
lines("people.txt", sorted(people + ["vera"]))
print(f"door={bad}\nprompts={n}\nold={old}\napp={app}\nfolder={folder}\ninvoice={num[hit]}\nfile={leak}")
