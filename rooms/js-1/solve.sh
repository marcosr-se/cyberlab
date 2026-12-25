cd /home/student/shop
for f in $(cut -d' ' -f2,3 hashes.txt | sort -u | cut -d' ' -f1 | uniq -c | grep ' 2 ' | awk '{print $2}'); do grep -q "$f" changes.txt || bad=$f; done
echo "file=$bad"
h=$(grep " $bad " hashes.txt | tail -1 | cut -d' ' -f3)
echo "day=$(grep "$h" hashes.txt | head -1 | cut -d' ' -f1)"
echo "quiet=$(node -p "$(grep -oE 'String.fromCharCode\([0-9,]+\)' now/$bad)")"
list=$(grep -oE 'var _0x[0-9a-f]+=\[[^]]*\]' now/$bad)
to=$(node -p "$list; $(grep -oE 'atob\(_0x[0-9a-f]+\[[0-9]\][+]_0x[0-9a-f]+\[[0-9]\]\)' now/$bad)")
echo "host=$(echo "$to" | cut -d/ -f3)"
echo "log=/gift.html?back=/lamps"
echo "places=a"
