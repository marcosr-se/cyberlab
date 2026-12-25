one() { tail -n +2 | head -1 | cut -d, -f"$1"; }
u=$(spl --csv 'index=signins result=failure | stats count by user | sort -count | head 1' | one 1); echo "user=$u"
echo "hour=$(spl --csv 'index=signins result=failure | timechart span=1h count | sort -count | head 1' | one 1 | cut -c12-13)"
echo "country=$(kql --csv 'Signins | where Result == "success" | summarize count() by Country | sort by count_ asc | take 1' | one 1)"
echo "shells=$(kql --csv 'Processes | where Program contains "shell" | count' | one 1)"
echo "spray=$(spl --csv 'index=signins | stats dc(user) as people by address | sort -people | head 1' | one 1)"
echo "office=$(kql --csv 'Signins | summarize Bad = countif(Result == "failure"), Ok = countif(Result == "success") by Address | where Bad > 20 and Ok > 5' | one 1)"
q="Processes | where User == \"$u\" | summarize Times = count() by Program, Host | sort by Times asc | take 5"
echo "program=$(kql --csv "$q" | tail -n +2 | grep -vE 'powershell|outlook|chrome|excel|winword|svchost|teams' | cut -d, -f1)"
h=$(kql --csv "$q" | one 2)
echo "destination=$(kql --csv "Network | where Host == \"$h\" | summarize Sent = sum(Bytes) by Destination | top 1 by Sent" | one 1)"
