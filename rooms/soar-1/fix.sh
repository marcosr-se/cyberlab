cat > /home/student/answer/playbook.py <<'P'
OURS = [line.split(",")[0] for line in open("ours.csv")]

def answer(alert, do):
    address = alert.get("address")
    if do.last_hour >= 5:
        do.wake("Too many answers in one hour. I have stopped")
    elif alert["rule"] == "account under attack":
        do.close(alert["user"])
        do.wake("Somebody wants the account of " + alert["user"])
    elif address is None:
        do.wake("An alert came without an address")
    elif address in OURS:
        do.wake("Look at this one, it is ours: " + address)
    else:
        do.block(address, 30)
P
