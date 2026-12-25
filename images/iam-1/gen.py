import base64, os, random, sys
from datetime import date, timedelta
out = sys.argv[1]; os.makedirs(out + "/cards", exist_ok=True); os.chdir(out)
R = random.SystemRandom(); today = date(2027, 9, 20)
def save(name, lines): open(name, "w").write("\n".join(lines) + "\n")
ROLES = {"sales": ["orders-read", "customers-read"], "warehouse": ["orders-read", "labels-print"], "accounts": ["invoices-read", "suppliers-create"],
 "head of accounts": ["invoices-read", "payments-approve"], "design": ["designs-write"], "computers": ["servers-admin", "accounts-admin"]}
people = "tom leo nina mia vera sara hugo lena paul ines bruno marta noel olga pia raul".split(); R.shuffle(people)
want = ["sales"] * 5 + ["warehouse"] * 4 + ["accounts"] * 3 + ["head of accounts"] + ["design"] * 2 + ["computers"]
staff = dict(zip(people, want)); staff["ada"] = "computers"; names = sorted(staff)
creep = R.choice([p for p in people if staff[p] == "sales"]); both = R.choice([p for p in people if staff[p] == "accounts"])
save("staff.csv", ["person,role,in this role since"] + [f"{p},{staff[p]},{'2027-05-03' if p == creep else today - timedelta(days=R.randint(300, 1800))}" for p in names])
save("roles.csv", ["role,permission"] + [f"{r},{p}" for r in ROLES for p in ROLES[r]])
gone = R.sample("clara diego elsa fran gala ivan".split(), 3); left = {p: today - timedelta(days=R.randint(60, 300)) for p in gone}; back = R.choice(gone)
save("left.csv", ["person,last day"] + [f"{p},{left[p]}" for p in sorted(gone)])
acc = [f"{p},yes,{today - timedelta(days=R.randint(0, 3))}" for p in staff] + [f"{p},yes,{left[p] + timedelta(days=R.randint(12, 40)) if p == back else left[p] - timedelta(days=R.randint(0, 2))}" for p in gone]
save("accounts.csv", ["person,open,last login"] + sorted(acc))
old = {p: R.choice(["sales", "warehouse", "design"]) for p in gone}
grants = [f"{p},{x}" for p in staff for x in ROLES[staff[p]]] + [f"{p},{x}" for p in gone for x in ROLES[old[p]]] + [f"{creep},servers-admin", f"{both},payments-approve"]
save("grants.csv", ["person,permission"] + sorted(grants))

# Four cards of the company that says who everybody is. Only one is good for the panel of the shop, today
panel, who = "https://panel.lantern.example", R.choice([p for p in people if staff[p] == "sales"])
def card(aud=panel, until="2027-09-20T10:05:00Z", signed=True):
    s = f"  <Signature>\n    <SignatureValue>{base64.b64encode(os.urandom(24)).decode()}</SignatureValue>\n  </Signature>\n" if signed else ""
    return (f'<Assertion ID="_{os.urandom(6).hex()}" IssueInstant="{until[:11]}{int(until[11:13]) - (until[14:16] == "05"):02d}:{"55" if until[14:16] == "05" else "00"}:00Z">\n  <Issuer>https://login.lantern.example</Issuer>\n{s}'
     f'  <Subject>\n    <NameID>{who}@lantern.example</NameID>\n  </Subject>\n  <Conditions NotOnOrAfter="{until}">\n    <Audience>{aud}</Audience>\n  </Conditions>\n'
     f'  <Attribute Name="role">\n    <AttributeValue>sales</AttributeValue>\n  </Attribute>\n</Assertion>\n')
cards = {"good": card(), "other": card(aud="https://holidays.example"), "late": card(until="2027-09-19T17:05:00Z"), "bare": card(signed=False)}
letters = list("ABCD"); R.shuffle(letters); of = dict(zip(cards, letters))
for k, x in cards.items(): save(f"cards/{of[k]}.txt", [base64.b64encode(x.encode()).decode()])

# The account for emergencies: every time that it was used, and the book of what happened
days = sorted(R.sample(range(20, 240), 4)); uses = [today - timedelta(days=d) for d in days][::-1]; alone = R.randrange(4)
why = ["the server of the accounts did not answer", "the second step was down for the whole company", "Ada was in hospital, and the shop was down", "the certificate of the login page had run out"]; R.shuffle(why)
save("emergency.log", [f"{d} {R.randint(9, 22):02d}:{R.randint(10, 59)} login emergency-1 success" for d in uses])
save("book.txt", ["What has happened, and who opened the envelope", ""] + [f"{d}  {w}. Envelope opened by {R.choice(['Vera', 'Ada', 'Tom'])}, closed again, and new password." for i, (d, w) in enumerate(zip(uses, why)) if i != alone])
print(f"back={back}\ncreep={creep}\nboth={both}\ncard={of['good']}\nglass={uses[alone]}")
