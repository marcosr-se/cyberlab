"""Invents the incident plan of Lantern, with its holes, and the record of a simulation. Prints the answers."""
import os, random, sys
R = random.SystemRandom(); D = sys.argv[1]; os.makedirs(D, exist_ok=True)
def save(name, lines): open(os.path.join(D, name), "w").write("\n".join(lines) + "\n")

ghost = R.choice(["ruben", "marta", "pablo", "elsa"])
# Two people of one role are away in the same week. The third one is at home
away = R.choice(["communication", "management"])
P = [("ada", "yes", "lead technical", ""), ("leo", "yes", "technical", ""), ("mia", "yes", "technical", ""), ("nina", "yes", "lead", ""), ("tom", "yes", "communication", ""), ("sara", "yes", "communication", ""), ("iker", "yes", "communication", ""),
 ("vera", "yes", "management", ""), ("hugo", "yes", "management", ""), ("carla", "yes", "management", ""), ("olga", "yes", "legal", ""), ("bruno", "yes", "legal", ""), (ghost, "no", "technical", "")]
two = {"communication": ("tom", "sara"), "management": ("vera", "hugo")}[away]
# The people who can share a role never share a week, except those two: so there is always a good list
weeks = {}
for group in (["ada", "leo", "mia", "nina"], ["olga", "bruno"], ["tom", "sara", "iker"], ["vera", "hugo", "carla"]): weeks.update(zip(group, R.sample(["week 31", "week 32", "week 33", "week 34", "none"], len(group))))
weeks.update({n: "week 52" for n in two}); weeks[ghost] = "-"
rows = [f"{n},{w},{r},{weeks[n]}" for n, w, r, _ in P]; R.shuffle(rows)
save("people.csv", ["name,works here,can do,holidays"] + rows)
save("contacts.csv", ["role,first,second,channel", "lead,ada,ada,telephone", f"technical,leo,{ghost},telephone", "communication,tom,sara,email", "legal,olga,,telephone", "management,vera,hugo,telephone"])
save("rules.txt", ["RULES FOR THE LIST OF CONTACTS", "", "1. Each role has two different people: the first and the second.", "2. Both work here, and both can do that role (people.csv).", "3. The two of one role are never on holiday in the same week.",
 "4. Nobody is the first one of two roles. On the bad day, one person cannot do two things.", "5. The channel is telephone. If somebody is inside, they may be reading the email."])

# A simulation, minute by minute. One wait is much longer than the others
steps = ["the alarm rings", "nina opens the case", "nina calls the lead", "the lead declares the incident", "the shop is taken off the network", "the first message goes to the staff", "the lawyer is on the telephone"]
slow = R.randrange(2, 7); t = 9 * 60 + R.randint(0, 20); out = []
for i, s in enumerate(steps):
    if i: t += R.randint(48, 75) if i == slow else R.randint(3, 14)
    out.append(f"{'ABCDEFG'[i]},{t // 60:02}:{t % 60:02},{s}")
save("simulation.csv", ["letter,hour,what happened"] + out)

# Five machines want to come back. One fulfils the five conditions
names = R.sample(["pc-04", "pc-09", "pc-12", "shop-1", "files-1", "labels-1"], 5); cond = ["clean", "patched", "passwords changed", "watched", "signed"]
table = [["yes"] * 5]
for miss in R.sample(range(5), 4): table.append(["no" if j == miss else "yes" for j in range(5)])
rowsm = [[n, *r] for n, r in zip(names, table)]; R.shuffle(rowsm)
save("machines.csv", ["machine," + ",".join(cond)] + [",".join(r) for r in rowsm])
print(f"ghost={ghost}\nslow={'ABCDEFG'[slow]}\nrelease={names[0]}")
