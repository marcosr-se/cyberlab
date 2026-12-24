cd /home/student
cat > errors.py <<'T'
import sys

count = 0
for line in open(sys.argv[1]):
    if "ERROR" in line:
        count += 1
print(count)
T
cat > top.py <<'T'
import sys

times = {}
for line in open(sys.argv[1]):
    word = line.strip()
    times[word] = times.get(word, 0) + 1
print(max(times, key=times.get))
T
chown student:student errors.py top.py
