cd /home/student/phone
M=app/resources/AndroidManifest.xml; J=app/sources/com/bluefin/lanternhome
echo "extra=$(grep -o 'permission\.[A-Z_]*' $M | cut -d. -f2 | grep -vE 'INTERNET|CAMERA|POST_NOTIFICATIONS')"
echo "door=$(grep 'exported="true" />' $M | grep -oE '[A-Za-z]+Activity')"
echo "key=$(grep guestLamps $J/Api.java | grep -oE 'R.string.[a-z]+_key' | cut -d. -f3)"
echo "bridge=$(grep -A 1 '@JavascriptInterface' $J/HelpActivity.java | grep -oE '(session|allLampsOn|openSettings)\(' | tr -d '(')"
echo "robot=$(grep ' 403$' requests.log | cut -d' ' -f2 | sort | uniq -c | sort -nr | head -1 | awk '{print $2}')"
echo "sign=b"
N=next/sources/com/bluefin/lanternhome; r=
grep -q '1_000_000' $N/Pairing.java && r="$r Pairing"
grep -q password $N/Pictures.java && r="$r Pictures"
grep -q 'lamp + ' $N/History.java && r="$r History"
grep -q 'Bearer' $N/Net.java && r="$r Net"
grep -q MAIL_PASSWORD $N/Texts.java && r="$r Texts"
grep -q wifi $N/Export.java && r="$r Export"
echo "report=$(for c in $r; do grep " $c.java" next/report.txt | awk '{print $1}'; done | sort -n | tr '\n' ' ' | sed 's/ $//')"
