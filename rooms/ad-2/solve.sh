cd ~/domain
name() { grep ",$1," computers.csv | cut -d, -f1; }
echo "doors=NNKK"
echo "rc4=$(awk -F, '$2 == 4769 && $6 == "0x17" {print $4}' events.csv | sort -u)"
echo "ntlm=$(awk -F, '$2 == 4776 {print $3}' events.csv | sort -u)"
echo "tier=$(awk -F, '$2 == 4768 && $3 ~ /-admin$/ {print $5}' events.csv | sort -u | cut -d: -f4 | while read -r a; do name "$a"; done | grep -v ADMIN-1)"
echo "twice=c"
who=$(awk -F, '$2 == 4769 {print $3 "," $4}' events.csv | sort -u | cut -d, -f1 | uniq -c | sort -n | tail -1 | awk '{print $2}')
echo "odd=$(echo "$who" | cut -d@ -f1)"
trap=$(grep ',trap,' accounts.csv | cut -d, -f1)
echo "where=$(name "$(awk -F, -v t="$trap" '$2 == 4769 && $4 == t {print $5}' events.csv | sort -u | cut -d: -f4)")"
