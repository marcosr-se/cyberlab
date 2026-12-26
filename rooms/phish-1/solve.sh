cd ~/inbox
echo "reply=$(grep -i '^Reply-To' *.eml | sed 's/.*@//; s/[>[:space:]]*$//')"
echo "lookalike=$(grep '^From' *.eml | grep Payroll | sed 's/.*@//; s/>.*//')"
d=$(grep -h href *.eml | sed 's|.*href="*http://||; s|/.*||' | awk -F. '{print $(NF-1)"."$NF}'); echo "link=$d"
echo "failed=$(grep -l 'spf=fail' *.eml)"
m=$(grep -l 'filename=' *.eml); o=$(mktemp -d); cp "$m" "$o"; (cd "$o" && munpack "$m" >&2)
echo "malware=$(grep "$(sha256sum "$o"/*.exe | cut -d' ' -f1)" known-bad.txt | cut -d' ' -f3)"
echo "genuine=$(grep -l '^From: Service Desk <desk@lantern.example>' $(grep -l 'spf=pass' *.eml))"
echo "victim=$(grep "$d" proxy.log | grep POST | cut -d' ' -f2)"
echo "aim=DACBA"
echo "seal=c"
echo "logo=CBDA"
