import os, random, sys
from datetime import datetime, timedelta
out = sys.argv[1]; os.makedirs(out + "/messages", exist_ok=True); os.chdir(out)
R = random.SystemRandom()
def save(name, lines): open(name, "w").write("\n".join(lines) + "\n")

# What happened to the companies of the sector. For the small ones, the usual door is not the usual door of all
doors = ["phishing", "stolen password", "known flaw", "supplier", "lost device"]
door = R.choice(["stolen password", "known flaw", "supplier"])
second = [d for d in doors[1:4] if d != door]
rows = []
def add(size, n, d):
    for _ in range(n):
        who = R.choices(["criminal", "insider", "activist", "state", "unknown"], [70, 8, 5, 3, 14])[0]
        lost = R.choice({"criminal": ["money", "files", "customer data"], "insider": ["customer data", "files"], "activist": ["website"], "state": ["designs"], "unknown": ["nothing", "files", "customer data"]}[who])
        rows.append((size, who, d, lost))
add("small", R.randint(17, 20), door); add("small", R.randint(9, 12), "phishing"); add("small", R.randint(3, 6), second[0]); add("small", R.randint(2, 5), second[1]); add("small", 2, "lost device")
add("large", R.randint(44, 50), "phishing"); add("large", R.randint(5, 8), door); add("large", R.randint(8, 12), second[0]); add("large", R.randint(6, 9), second[1]); add("large", 3, "lost device")
R.shuffle(rows)
save("sector.csv", ["case,size,who,door,lost"] + [f"{i:03d}," + ",".join(r) for i, r in enumerate(rows, 1)])

# Eight things that happened this week in the office. One of them is honest
stories = {
 "sms": "A text message, on the phone of Tom:\n\n  Your parcel is waiting. There are 1.99 euros of customs to pay before 18:00,\n  or it goes back: https://parcel-customs.example/pay",
 "call": "A telephone call to Iker. He wrote it down:\n\n  Good morning, I am calling from the security of your bank. Somebody is taking\n  money from the account of the company at this moment. I can stop it. You have\n  just received a message with six numbers. Read them to me, please. Quickly.",
 "money": "An email from the supplier of glass, to Omar. The three checks say PASS: it comes\nfrom the mailbox of Vera, who has worked there for years:\n\n  Hello, Omar. As we said, here is the invoice of this month, 18,400 euros. We\n  have changed banks, so please use the new account, the one in the document.\n  I am in meetings all day. It is better if you write to me here.",
 "qr": "A sticker on the parking meter in front of the door, on top of the old one:\n\n  NEW! Pay with your phone. Point at the square and write your card.",
 "tired": "The phone of Nina, on Sunday, from 03:10 to 03:40. Fourteen times:\n\n  Are you trying to log in? [Yes] [No]\n\nAnd then a message from a number that she does not know:\n\n  This is the help desk. We are repairing the login. Press Yes and it will stop.",
 "door": "At the door of the office, at 08:55. A person with a coffee in each hand, a\nbackpack, and no card round the neck:\n\n  Good morning! Could you hold the door for me? I start today, with Leo.",
 "usb": "On the floor of the car park, a USB stick with a label written by hand:\n\n  Salaries 2027 - private",
 "honest": "An email from Ada, to everybody. She also said it on Monday, in the meeting:\n\n  On Thursday at 18:00 the mail will stop for half an hour, because we are moving\n  it to the new machine. You do not have to do anything, or open anything. If\n  you have any doubt, ask me at my desk.",
}
order = list(stories); R.shuffle(order)
for i, k in enumerate(order, 1): save(f"messages/{i}.txt", [stories[k]])

# The help desk: what eleven programs do, without saying what they are
desk = {
 "worm": "On Monday it was on one computer. On Tuesday, on thirty-one. Nobody opened anything: it goes from one to the next by itself.",
 "trojan": "They downloaded a free program that turns photos into PDF. It does it very well. It also lets somebody in from outside, and its page did not say so.",
 "ransomware": "The documents do not open, and a note asks for money. A company of the same street paid, and the key that they received worked.",
 "wiper": "The documents do not open, and a note asks for money. But the program filled them with random bytes and kept no key. Nobody can give them back, not even its author.",
 "virus": "It came inside a game that a friend gave them. Now every program that they open is a little bigger, with the same piece inside. The computers that did not get a file from them are clean.",
 "spyware": "Nothing is broken. A picture of the screen every minute, the list of contacts and the places where the laptop has been leave for an address outside.",
 "keylogger": "Nothing is broken. There is a small hidden file that grows when they type, and only then. In it are their passwords, letter by letter.",
 "adware": "Since they added a free toolbar, windows with offers open on every page, and the browser starts on a shop that they do not know. No data goes out.",
 "rootkit": "The computer says that it has no strange program and no open port. From another computer, the port is there. It answers with lies about itself.",
 "bot": "It is a little slow, and nothing else. Together with ten thousand more, it is sending visits to a website until it falls down.",
 "bomb": "Three months after a colleague left, on the first day of the month, the program of the salaries deleted its own data. The lines had been in the code for a year.",
}
letters = list("ABCDEFGHIJK"); R.shuffle(letters); of = dict(zip(desk, letters))
save("desk.txt", [f"{l}. {t}\n" for l, t in sorted((of[k], t) for k, t in desk.items())])

# The seven phases of the attack on the company Glow, out of order
steps = ["On the website of Glow, they read who pays the invoices and how the addresses of its emails are written.",
 "They prepare a document that looks like an invoice and has a program inside.",
 "The document arrives by email at the office of Glow.",
 "Somebody opens it, says yes to a warning, and the program runs for the first time.",
 "The program copies itself into another folder, so that it starts with every session.",
 "Every five minutes, it asks a server outside what it has to do.",
 "It takes a copy of the list of customers, and locks the documents."]
while True:
    letters = list("ABCDEFG"); R.shuffle(letters)
    if letters != sorted(letters): break
save("glow.txt", [f"{l}. {t}" for l, t in sorted(zip(letters, steps))])

# The list of the group, and the names that our computers have asked for
pcs = [f"pc-{i:02d}" for i in range(1, 41)]
hexa = lambda n: "".join(R.choice("0123456789abcdef") for _ in range(n))
nums = R.sample(range(10000, 99999), 8); known, fresh = nums[:7], nums[7]
hit = R.choice(known); shared = R.choice(["fonts", "icons", "images"]) + "-cdn.example"
ind = [("domain", f"invoice-{n}.example", f"2027-0{R.randint(3, 6)}", "high", "Grey Heron: gives its orders") for n in known]
ind += [("address", f"203.0.113.{n}", f"2027-0{R.randint(2, 6)}", "medium", "Grey Heron: sends the emails") for n in R.sample(range(2, 250), 9)]
ind += [("hash", hexa(64), f"2027-0{R.randint(3, 6)}", "high", "Grey Heron: the program in the document") for _ in range(12)]
ind += [("domain", shared, "2024-02", "low", "Seen in one case. It belongs to a company that many websites use")]
R.shuffle(ind)
save("indicators.csv", ["kind,value,seen,trust,note"] + [",".join(r) for r in ind])
victim, other, clerk = R.sample(pcs, 3)
usual = ["www.news.example", "mail.lantern.example", "weather.example", "docs.lantern.example", "invoices.lantern.example", "maps.example", "search.example", "music.example"]
t0 = datetime(2027, 7, 5, 8, 0); log = []
def ask(pc, name, n):
    for _ in range(n): log.append((t0 + timedelta(days=R.randint(0, 3), seconds=R.randint(0, 9 * 3600)), pc, name))
for pc in pcs:
    for u in R.sample(usual, 6): ask(pc, u, R.randint(4, 14))
for pc in R.sample(pcs, 33): ask(pc, shared, R.randint(1, 4))
ask(victim, f"invoice-{hit}.example", R.randint(12, 20)); ask(other, f"invoice-{fresh}.example", R.randint(3, 6)); ask(clerk, "invoice-templates.example", 2)
save("dns.log", [f"{t:%Y-%m-%dT%H:%M:%SZ} {pc} {n}" for t, pc, n in sorted(log)])

print(f"door={door}\nhonest={order.index('honest') + 1}\nmoney={order.index('money') + 1}")
print("families=" + "".join(of[k] for k in ("virus", "worm", "trojan", "rootkit", "wiper")))
print("quiet=" + "".join(of[k] for k in ("spyware", "keylogger", "adware", "bomb")))
print("tricks=" + "".join(str(order.index(k) + 1) for k in ("sms", "call", "qr", "tired", "usb")))
print("chain=" + "".join(letters)); print(f"victim={victim}\nfresh=invoice-{fresh}.example")
