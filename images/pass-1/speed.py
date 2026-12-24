"""How many passwords can this computer try in one second? One line for each way of keeping them."""
import hashlib
import time

salt = b"sixteen letters!"


def tries_per_second(one_try):
    end, times = time.time() + 2, 0        # it works for two seconds
    while time.time() < end:
        one_try()
        times += 1
    return times / 2


def show(name, one_try):
    print(f"{name:26}{tries_per_second(one_try):14,.1f} tries per second")


show("SHA-256", lambda: hashlib.sha256(b"boat").hexdigest())
show("PBKDF2, 100,000 rounds", lambda: hashlib.pbkdf2_hmac("sha256", b"boat", salt, 100_000))
show("PBKDF2, 600,000 rounds", lambda: hashlib.pbkdf2_hmac("sha256", b"boat", salt, 600_000))
