# The folders where root looks for its programs: nobody else can put anything there
p=$(env -i HOME=/root TERM=xterm bash -lc 'echo "$PATH"' 2>/dev/null); trap=$(cat /run/lab/trap)
for d in $(tr ':' '\n' <<< "$p" | sort -u); do
  [ -d "$d" ] || continue
  for who in ada leo nina tom mia; do
    runuser -u $who -- test -w "$d" && { echo "Root looks for its programs in $d, and $who can put a new one there."; exit 1; }
    w=$(runuser -u $who -- find "$d" -maxdepth 1 -type f -writable 2>/dev/null | head -1); [ -n "$w" ] && { echo "Root can start $w, and $who can change it."; exit 1; }
  done
done
f=/srv/tools/$trap; [ -e $f ] && grep -q "I could have done anything" $f && { echo "The program that the stranger left is still there: $f"; exit 1; }
for t in today boxes; do runuser -u tom -- env -i HOME=/home/tom bash -lc $t 2>/dev/null | grep -qi boxes || { echo "Tom types $t, as every day, and it does not work."; exit 1; }; done
echo "Root only starts programs of root, and the office still has its small tools."
