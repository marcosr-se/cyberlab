#!/usr/bin/env python3
"""Invents the leaked user file of the shop, a list of common passwords and one slow record.
Usage: gen.py FOLDER. It prints four answers: twins, danger, staff and tester."""
import hashlib
import os
import random
import sys

out = sys.argv[1]
os.makedirs(out, exist_ok=True)

# The ones that everybody uses. Each of them has at least two users: the check of the repair knows it.
TOP = """123456789 password sunshine football princess iloveyou qwertyuiop baseball superman butterfly
password1 chocolate letmein1 basketball computer michelle liverpool 1234567890 welcome1 whatever""".split()
WORDS = """summer winter spring autumn monday friday sunday lantern dragon monkey tiger flower orange banana cherry coffee
cookie guitar silver golden purple yellow rabbit pirate soccer tennis hockey racing castle bridge window garden forest river
mountain ocean island beach thunder shadow angel happy lucky smile music dance party pizza cheese pepper ginger honey
sugar candy lemon apple peach kitten puppy horse eagle falcon wolf panther""".split()
ENDS = ["1", "12", "123", "1234", "2020", "2021", "2022", "2023", "2024", "2025", "2026", "!", "1!", "123!", "01", "07", "10", "11", "13", "21", "22",
        "23", "33", "55", "66", "69", "77", "88", "99", "00", "111", "321", "777", "999", "000", "2010", "2012", "2015", "2018", "2019", "007", "101", "1990"]
rest = [form(w) + e for w in WORDS for e in ENDS for form in (str, str.capitalize)]
random.shuffle(rest)
common = random.sample(TOP, len(TOP)) + rest
common = common[:3000]


def fast(password):
    return hashlib.sha256(password.encode()).hexdigest()


NAMES = """ada bruno carla diego elsa felix greta hugo irene jonas karla lucas marta nora oscar paula quim rosa sven tara
ursula victor wanda xenia yago zoe""".split()
names = [f"{n}{i}" for n in NAMES for i in range(10, 99)]
random.shuffle(names)

passwords = {}


def strong():
    while True:
        p = "-".join(random.sample(WORDS, 3)) + "-" + str(random.randint(100, 999))
        if p not in common:
            return p


def add(password, times):
    for _ in range(times):
        passwords[names.pop()] = password


# One password has more users than any other.
twins = random.randint(15, 22)
first, *others = random.sample(TOP, len(TOP))
add(first, twins)
for word in others:
    add(word, random.randint(2, 5))
for word in random.sample(common[len(TOP):], random.randint(18, 34)):
    add(word, 1)
for _ in range(random.randint(130, 150)):
    add(strong(), 1)

staff = random.sample([f"staff-{n}" for n in ("ada", "bruno", "carla", "elsa", "hugo", "nora", "oscar")], 6)
for name in staff:
    passwords[name] = strong()
passwords[staff[0]] = random.choice(common[len(TOP):])
danger = sum(p in set(common) for p in passwords.values())
passwords["mia"], passwords["leo"] = "mia-Bird-27", "leo-Lamp-58"

lines = [f"{n}:{fast(p)}\n" for n, p in passwords.items()]
random.shuffle(lines)
with open(os.path.join(out, "users.txt"), "w") as f:
    f.writelines(lines)
with open(os.path.join(out, "common.txt"), "w") as f:
    f.writelines(w + "\n" for w in common)

# A test account, kept in the slow way. Its password is far enough down the list to feel the difference.
word, salt = common[random.randint(200, 350)], os.urandom(16)
with open(os.path.join(out, "slow.txt"), "w") as f:
    f.write(f"tester:pbkdf2:100000:{salt.hex()}:{hashlib.pbkdf2_hmac('sha256', word.encode(), salt, 100_000).hex()}\n")

print(twins, danger, staff[0], word)
