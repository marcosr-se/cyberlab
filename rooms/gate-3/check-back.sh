# What the stranger left, and the door through which they came in
n=0; back=$(sed -n 's/^back=//p' /run/lab/answers); w=$(cat /run/lab/tom); h=$(getent shadow tom | cut -d: -f2)
grep -q "$(cut -d' ' -f2 /run/lab/ada.pub)" /home/ada/.ssh/authorized_keys 2>/dev/null || { echo "The key of Ada is not in her file any more. Leave that line."; exit 1; }
case $back in */authorized_keys) [ "$(grep -c '^[^#]*ssh-' $back)" = 1 ] || n=$((n + 1)) ;; *) grep -qs '^[^#]' $back && n=$((n + 1)) ;; esac
case $h in '!'*|'*'*) ;; *) perl -e 'exit(crypt($ARGV[0], $ARGV[1]) eq $ARGV[1] ? 0 : 1)' "$w" "$h" && n=$((n + 1)) ;; esac
[ $n = 0 ] || { echo "The stranger can still come back tonight. Ways left: $n, of the two that there were."; exit 1; }
echo "What they left is gone, and what they knew opens nothing."
