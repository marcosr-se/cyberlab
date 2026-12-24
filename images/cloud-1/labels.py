"""Prints the label of each new order. On the first day of the month, or with the word --month, it also writes the summary."""
import json, os, subprocess, sys
from datetime import date
from pathlib import Path

settings = {}
for line in open(Path(__file__).parent / "settings.ini"):
    if "=" in line and not line.strip().startswith("#"):
        name, value = line.split("=", 1)
        settings[name.strip()] = value.strip()

# With a key in the settings, the program uses that key. Without one, "cloud" asks for the role of this machine.
env = dict(os.environ, CLOUD_SHARED_CREDENTIALS_FILE="/dev/null")
if settings.get("key_id"):
    env.update(CLOUD_ACCESS_KEY_ID=settings["key_id"], CLOUD_SECRET_ACCESS_KEY=settings.get("secret", ""))

def cloud(*words, text=None):
    p = subprocess.run(["cloud", *words], env=env, input=text, capture_output=True, text=True)
    if p.returncode:
        print(p.stderr.strip())
        sys.exit("The labels are not printed.")
    return p.stdout

print("I am", json.loads(cloud("sts", "get-caller-identity"))["Arn"].split(":")[-1])
orders, reports, made = settings["orders"], settings["reports"], []
for line in cloud("s3", "ls", f"s3://{orders}/new/").splitlines():
    name = line.split()[-1]
    order = json.loads(cloud("s3", "cp", f"s3://{orders}/new/{name}", "-"))
    label = f"{order['number']}\n{order['name']}\n{order['street']}\n"
    cloud("s3", "cp", "-", f"s3://{orders}/labels/{order['number']}.txt", text=label)
    made.append(str(order["number"]))
print(len(made), "labels printed:", *made)
if date.today().day == 1 or "--month" in sys.argv:
    cloud("s3", "cp", "-", f"s3://{reports}/{date.today():%Y-%m}.csv", text="number\n" + "\n".join(made) + "\n")
    print("The summary of the month is in", reports)
