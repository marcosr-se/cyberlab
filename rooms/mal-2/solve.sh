cd ~/document
for f in quarantine/*; do unzip -l "$f" | grep -q 'word/vbaProject.bin' && { echo "box=${f#*/}"; box=$f; }; done
echo "start=$(grep -o 'Sub .*(' family/ours.txt | cut -d' ' -f2 | cut -d'(' -f1)"
text=$(grep StrReverse family/ours.txt | cut -d'(' -f2 | cut -d')' -f1 | sed 's/&/+/g')
echo "print(($text)[::-1])" > ~/undo.py; echo "program=$(python3 ~/undo.py)"
numbers=$(grep -o 'Array(.*)' family/ours.txt | cut -d'(' -f2 | cut -d')' -f1); k=$(grep -o ' - [0-9])' family/ours.txt | grep -o '[0-9]')
echo "print(''.join([chr(n - $k) for n in [$numbers]]))" > ~/undo.py; echo "server=$(python3 ~/undo.py | cut -d/ -f3)"
hash=$(sha256sum "$box" | cut -d' ' -f1); echo "mark=$(grep "$hash" copies.csv | grep -v ',3,' | cut -d, -f1)"
saved=$(grep -o '"[A-Za-z0-9=]*"$' family/ours.txt | sed 's/"//g' | base64 -d)
echo "talk=$(sed -n '/network/,$p' sandbox/second.txt | grep "$saved" | awk '{print $4}' | sort -u | sed 's/\./[.]/g')"
echo "packed=$(grep -l LoadLibraryA programs/p?.txt | sed 's/.*\///; s/\.txt//')"
c=""; for x in A:SetWindowsHook B:BitBlt C:GetClipboardData D:CreateService E:CreateToolhelp32Snapshot; do grep -q "${x#*:}" programs/unpacked.txt && c=$c${x%%:*}; done; echo "can=$c"
