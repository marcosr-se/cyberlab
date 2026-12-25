cd ~/night
echo "halves=6"; echo "cure=c"
python3 - <<'P'
smallest = {}
for line in open("stock.log"):
    hour, address, item, answer, ms = line.strip().split("|")
    if "letter" in item and answer == "no":
        words = item.split(); place, number = int(words[3]), int(words[7])
        smallest[place] = min(number, smallest.get(place, 999))
print("taken=" + "".join(chr(smallest[p]) for p in range(1, 9)))
quick, slow = {}, {}
for line in open("newsletter.log"):
    f = line.strip().split("|"); t = slow if int(f[5]) >= 3000 else quick
    t[f[1]] = t.get(f[1], 0) + 1
print("clock=" + max(quick, key=lambda a: min(quick[a], slow.get(a, 0))))
P
