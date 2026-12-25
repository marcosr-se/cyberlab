echo "rule=c"
echo "odd=$(find / -xdev -perm -4000 -type f 2>/dev/null | sort | diff /root/clean.txt - | grep '^>' | grep -v show-log | cut -d' ' -f2)"
echo "prove=$(runuser -u mia -- show-log /root/safe.txt | grep -o 'FLAG{.*}')"
echo "task=$(grep -o '/srv/shared/[a-z-]*' /opt/lantern/nightly.sh)"
t=$(grep -E ' (nano|tar) -> sh$' /var/log/lantern/programs.log | cut -d' ' -f1)
echo "climbed=$(awk -v t="$t" '$1 <= t' /var/log/auth.log | grep -E 'COMMAND=/usr/bin/(nano|tar) ' | tail -1 | cut -d' ' -f3)"
