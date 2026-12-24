s=/home/student/samples/boat.yar
[ -f $s ] || { echo "I cannot find ~/samples/boat.yar."; exit 1; }
d=$(mktemp -d); mkdir "$d/bad" "$d/good"
put() { { head -c 300 /dev/urandom; printf '\0'; printf '%s\0' "${@:2}"; head -c 300 /dev/urandom; } > "$d/$1"; }
# new members of the family, that nobody has seen
put bad/one "PaperBoat loader 3.4" "COPY_TO=/home/shared/.fonts/" "http://newplace77.example/orders"
put bad/two "http://other12.example/orders" "PaperBoat loader 1.0" "x" "COPY_TO=/home/shared/.fonts/cups"
put good/one "How to fold paper boats"; put good/two "http://pizza.example/orders"; put good/three "COPY_TO=/backup/photos" "boot loader 2.1"
put good/four "/home/shared/documents" "User-Agent: viewer/1.0"; put good/five "nothing here"
chmod -R a+rX "$d"
run() { setpriv --reuid student --regid student --init-groups timeout 20 yara $s "$1"; }
out=$(run "$d/bad" 2>&1); grep -q "error" <<< "$out" && { echo "YARA does not understand the rule:"; echo "$out" | head -4; exit 1; }
for x in one two; do grep -q "$d/bad/$x" <<< "$out" || { echo "I have made two new samples of the family, with another version and another server, and your rule misses at least one. Do not use the parts that change."; exit 1; }; done
[ -z "$(run "$d/good" 2>/dev/null)" ] || { echo "It also marks new files that are clean. Is one single text enough?"; exit 1; }
[ "$(run /home/student/samples/family | grep -c sample-)" -ge 4 ] || { echo "It does not find the four samples of the folder family."; exit 1; }
[ -z "$(run /home/student/samples/clean 2>/dev/null)" ] || { echo "It marks some files of the folder clean."; exit 1; }
echo "It finds the family, also the new copies, and no clean file."
