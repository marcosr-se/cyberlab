cd /home/student/shop
# The name of the method in which there is a line like that
where() { awk -v like="$2" '/^    static .*\(/ { m = $0; sub(/\(.*/, "", m); sub(/.* /, "", m) } $0 ~ like { print m }' "$1" | sort -u | head -1; }
echo "doors=$(cat *.java | grep -c 'visit.sent(')"
echo "search=$(where Search.java "'%?\" [+]")"
echo "fine=$(where Search.java '(<=|BY) " [+]')"
p=$(where Papers.java 'replace[(]"[.][.]/"'); [ -n "$p" ] || p=$(where Papers.java 'LOGOS.resolve[(]visit[.]sent[(]"maker"[)][)];'); echo "papers=${p:-photo}"
p=$(where Pages.java 'sent[(]"name"[)][.](strip|replace)[(]'); echo "pages=${p:-opinions}"
echo "jobs=$(where Jobs.java '"-c", .*" [+]')"
echo "orders=$(where Orders.java 'if [(]order == null[)] return')"
c=$(where Codes.java 'new Random[(]'); [ -n "$c" ] || c=$(where Codes.java 'We do not know you'); echo "codes=${c:-isGood}"
echo "tool=c"
# These are worked out from the lesson, not from the machine.
echo "overflow=B3"
