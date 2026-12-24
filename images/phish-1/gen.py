import base64, hashlib, os, random, sys
from datetime import datetime, timedelta
from email import policy
from email.message import EmailMessage
from email.utils import format_datetime
from datetime import timezone
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
R = random.SystemRandom()
names = ["mia", "leo", "sara", "tom", "nina", "omar", "vera", "hugo"]; R.shuffle(names)
HOME = "lantern.example"
day = datetime(2026, 12, 23, 8, 0, tzinfo=timezone.utc)
ip = lambda: f"{R.choice(['203.0.113', '198.51.100', '192.0.2'])}.{R.randint(2, 250)}"

def mail(sender, domain, to, subject, text, spf="pass", dkim="pass", dmarc="pass", reply=None, html=None, attach=None):
    m = EmailMessage(policy=policy.default.clone(max_line_length=900))   # one header, one line
    t = day + timedelta(minutes=R.randint(0, 240))
    src = f"10.20.0.{R.randint(2, 9)}" if domain == HOME and spf == "pass" else ip()
    m["Received"] = f"from mail.{domain if spf == 'pass' else 'unknown.example'} ([{src}]) by mx.{HOME}; {format_datetime(t)}"
    m["Authentication-Results"] = f"mx.{HOME}; spf={spf} smtp.mailfrom={domain}; dkim={dkim} header.d={domain}; dmarc={dmarc}"
    m["Date"] = format_datetime(t)
    m["From"] = sender
    m["To"] = f"{to}@{HOME}"
    if reply: m["Reply-To"] = reply
    m["Subject"] = subject
    m.set_content(text, cte="7bit")
    if html: m.add_alternative(html, subtype="html", cte="7bit")
    if attach: m.add_attachment(attach[1], maintype="application", subtype="octet-stream", filename=attach[0])
    return m

word = lambda: R.choice(["north", "blue", "rapid", "silver", "green", "stone"]) + R.choice(["mail", "post", "desk", "line"]) + str(R.randint(10, 99))
reply_domain = word() + ".example"
look = R.choice(["lantem.example", "1antern.example", "lanterm.example", "lantern-staff.example"])
link_domain = word() + ".example"
malware = R.choice(["Trojan.PaperBoat", "Trojan.GlassFrog", "Worm.TinDrum", "Stealer.CoalMine"])

mails = {}
boss, supplier = word() + ".example", word() + ".example"
mails["reply"] = mail(f"\"Ada Moreno (Director)\" <ada.moreno@{boss}>", boss, names[0], "Are you at your desk?",
    "Hi,\n\nI am in a meeting and I cannot talk. I need you to do something for me before lunch.\nAnswer only to this email.\n\nAda Moreno\nDirector, Lantern\n", reply=f"ada.moreno.private@{reply_domain}")
mails["lookalike"] = mail(f"Payroll <payroll@{look}>", look, names[1], "Your December payslip",
    "Hello,\n\nWe have changed our system. Please send us your account number again, so that your pay arrives on time.\n\nPayroll\n")
real = f"https://portal.{HOME}/holidays"
fake = f"http://portal.{HOME}.{link_domain}/holidays"
mails["link"] = mail(f"Service Desk <desk@{link_domain}>", link_domain, names[2], "Confirm your holidays today",
    f"Confirm your holidays here: {fake}\n", html=f"<html><body>\n<p>Your holidays are not confirmed. Do it before 18:00:</p>\n<p><a href=\"{fake}\">{real}</a></p>\n</body></html>\n")
mails["failed"] = mail(f"Service Desk <desk@{HOME}>", HOME, names[3], "Mailbox almost full",
    "Your mailbox is almost full. Answer this email with the word KEEP, or your messages will be deleted.\n", spf="fail", dkim="none", dmarc="fail")
body = (f"This is a harmless text file made for a lesson. It plays the part of {malware}.\n" + "%032x\n" % R.getrandbits(128)).encode()
mails["malware"] = mail(f"Accounts <accounts@{supplier}>", supplier, names[4], "Unpaid invoice 20931",
    "Dear customer,\n\nThe invoice is attached. If it is not paid today, we will add 20 %.\n", attach=("invoice-20931.pdf.exe", body))
mails["genuine"] = mail(f"Service Desk <desk@{HOME}>", HOME, names[5], "URGENT: restart your computer before 14:00",
    "Hello,\n\nWe have installed an important update. Please save your work and restart your computer before 14:00.\nThere is nothing to click and nothing to send. If you have doubts, call us on extension 204.\n\nService Desk\n")
order = list(mails); R.shuffle(order)
files = {}
for i, k in enumerate(order, 1):
    files[k] = f"mail-{i}.eml"
    open(files[k], "wb").write(bytes(mails[k]))

bad = [(hashlib.sha256(body).hexdigest(), malware)] + [("%064x" % R.getrandbits(256), n) for n in ["Trojan.OldKettle", "Worm.NightBus", "Adware.Confetti", "Stealer.WetPaint", "Trojan.SlowTrain"]]
R.shuffle(bad)
open("known-bad.txt", "w").write("\n".join(f"{h}  {n}" for h, n in bad) + "\n")

lookers = R.sample(names, 3); victim = lookers[0]
rows = []
def p(minute, who, method, url, code): rows.append((minute * 60 + R.randint(0, 59), who, method, url, code))
for _ in range(260): p(R.randint(0, 560), R.choice(names), R.choice(["GET", "GET", "GET", "POST"]), R.choice([f"https://portal.{HOME}/holidays", f"https://portal.{HOME}/login", "https://news.example/today", "https://weather.example/madrid"]), 200)
for k, who in enumerate(lookers): p(250 + 20 * k, who, "GET", fake, 200)
p(252 + R.randint(0, 5), victim, "POST", fake, 302)
open("proxy.log", "w").write("\n".join(f"{(day + timedelta(seconds=s)).strftime('%Y-%m-%dT%H:%M:%SZ')} {w} {m} {u} {c}" for s, w, m, u, c in sorted(rows)) + "\n")
for k, v in dict(reply=reply_domain, lookalike=look, link=link_domain, failed=files["failed"], malware=malware, victim=victim, genuine=files["genuine"]).items(): print(f"{k}={v}")
