r=/home/student; d=$(mktemp -d); chmod 755 "$d"; trap 'rm -rf "$d"' EXIT
[ -s $r/hunt.kql ] || { echo "I cannot find ~/hunt.kql."; exit 1; }
row() { echo "2027-11-02T0$((RANDOM % 9)):00:00Z,$1,mia,$2,$3,\"$4\""; }
{ echo "time,host,user,parent,program,command"
  row bad-1 winword.exe powershell.exe "powershell.exe -nop -enc AAAA"; row bad-2 excel.exe cmd.exe "cmd.exe /c start a.exe"; row bad-3 outlook.exe wscript.exe "wscript.exe a.js"; row bad-4 excel.exe powershell.exe "powershell.exe -File a.ps1"; row bad-5 winword.exe mshta.exe "mshta.exe http://a.example/x"
  row ok-1 services.exe powershell.exe "powershell.exe -enc AAAA"; row ok-2 winword.exe splwow64.exe "splwow64.exe 8192"; row ok-3 outlook.exe winword.exe "winword.exe notes.docx"; row ok-4 explorer.exe powershell.exe "powershell.exe"; row ok-5 explorer.exe cmd.exe "cmd.exe"; row ok-6 outlook.exe chrome.exe "chrome.exe"; } > "$d/processes.csv"
chmod 644 "$d/processes.csv"
got=$(SEARCH_DATA=$d timeout 20 kql --csv -f $r/hunt.kql 2>&1) || { echo "$got"; exit 1; }
for i in 1 2 3 4 5; do grep -q "bad-$i" <<< "$got" || { echo "On another day of records, it misses this one:"; grep "bad-$i" "$d/processes.csv" | cut -d, -f4-; echo "(The answer has to show the column Host.)"; exit 1; }; done
for i in 1 2 3 4 5 6; do grep -q "ok-$i" <<< "$got" && { echo "It warns about this one, and it is normal:"; grep "ok-$i" "$d/processes.csv" | cut -d, -f4-; exit 1; }; done
echo "On another day of records it finds the five bad ones, and leaves the normal work alone."
