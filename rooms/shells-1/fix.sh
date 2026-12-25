set -e
perl -0pi -e '
s/new ProcessBuilder\("sh", "-c", "\.\/label " \+ name\)/new ProcessBuilder(".\/label", "--", name)/;
s/String lines = run\(new ProcessBuilder\("sh", "-c", "grep -i " \+ what \+ " stock\.csv"\)\);/StringBuilder lines = new StringBuilder();\n        for (String line : Files.readAllLines(Path.of("stock.csv")))\n            if (line.toLowerCase().contains(what.toLowerCase())) lines.append(line).append("\\n");/;
s/Web\.escape\(lines\)/Web.escape(lines.toString())/;
' /srv/site/App.java
! grep -q '"sh"' /srv/site/App.java
restart-site
sed -i '/chain output/,$ { s/policy accept;/policy drop;/; s/^    # write your rule here/    ip daddr 10.13.37.20 tcp dport { 22, 5514, 8080 } accept/ }' /etc/nftables.conf
nft -f /etc/nftables.conf
# Everything that has a wire with the stranger
for p in $(ss -Htnp dst 10.13.37.66 | grep -v '"java"' | grep -o 'pid=[0-9]*' | cut -d= -f2 | sort -u); do kill "$p"; done
sleep 1
