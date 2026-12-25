cd /root/papers
while read -r l _ _ _ _ good _; do have=$(sed -n "s/.*<artifactId>$l<.*<version>\(.*\)<.*/\1/p" pom.xml); [ -n "$have" ] && [ "$have" != "$good" ] && [ "$(printf '%s\n%s\n' "$have" "$good" | sort -V | head -1)" = "$have" ] && echo "library=$l"; done < advisories.txt
echo "twice=$(grep ' 200$' /var/log/site/coupons.log | cut -d' ' -f3,4 | sort | uniq -d | cut -d' ' -f1)"
echo "inside=$(grep ' 192.168.*200$' /var/log/site/photos.log | cut -d' ' -f2 | sort -u)"
