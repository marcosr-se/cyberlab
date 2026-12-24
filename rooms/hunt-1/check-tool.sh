s=/home/student/beacon.py
[ -f $s ] || { echo "I cannot find /home/student/beacon.py."; exit 1; }
d=$(mktemp -d); chmod 755 "$d"
python3 - "$d" <<'P'
import random, sys
from datetime import datetime, timedelta
d = sys.argv[1]; R = random.Random()
def write(name, rows):
    rows.sort()
    open(f"{d}/{name}", "w").write("time,computer,destination,bytes\n" + "".join(f"{(datetime(2027, 1, 9) + timedelta(seconds=round(t))).strftime('%Y-%m-%dT%H:%M:%SZ')},{a},{b},{R.randint(300, 9000)}\n" for t, a, b in rows))
def person(pc, site):
    t, r = 0, []
    for _ in range(60): t += R.choice([5, 9, 40, 300, 2500]); r.append((t, pc, site))
    return r
def clock(pc, site, every, n, wobble): return [(i * every + R.uniform(-wobble, wobble) + 500, pc, site) for i in range(n)]
normal = person("pc-01", "news.example") + person("pc-02", "news.example") + person("pc-02", "mail.example") + clock("pc-03", "short.example", 60, 8, 0)
write("normal", normal)
write("attack", normal + clock("pc-07", "slow.example", 900, 40, 30) + clock("pc-01", "quick.example", 60, 200, 2) + person("pc-07", "news.example"))
P
chmod 644 "$d"/*
run() { setpriv --reuid student --regid student --init-groups env HOME=/home/student timeout 20 python3 $s "$1" 2>&1 | sort; }
g=$(run "$d/normal"); [ -z "$g" ] || { echo "On a day with only people, and one program that calls 8 times, it must print nothing. It printed:"; echo "$g" | tail -5; exit 1; }
g=$(run "$d/attack"); [ "$g" = "$(printf 'pc-01 quick.example\npc-07 slow.example')" ] || { echo "There are two regular ones: pc-01 quick.example (each minute) and pc-07 slow.example (each 15 minutes). It printed:"; echo "${g:-(nothing)}" | tail -5; exit 1; }
echo "It finds the two heartbeats and ignores the people."
