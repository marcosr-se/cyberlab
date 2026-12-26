cd ~/access
tail -n +2 left.csv | while IFS=, read -r p d; do l=$(grep "^$p," accounts.csv | cut -d, -f3); [[ $l > $d ]] && echo "back=$p"; done
echo "models=CADEBF"
for p in $(grep servers-admin grants.csv | cut -d, -f1); do grep -q "^$p,computers," staff.csv || echo "creep=$p"; done
echo "both=$(grep -E 'suppliers-create|payments-approve' grants.csv | cut -d, -f1 | sort | uniq -d)"
echo "factor=BEADCFD"
for c in A B C D; do x=$(base64 -d < cards/$c.txt); grep -q SignatureValue <<< "$x" && grep -q 'panel.lantern' <<< "$x" && grep -q 'NotOnOrAfter="2027-09-20' <<< "$x" && echo "card=$c"; done
for d in $(cut -d' ' -f1 emergency.log); do grep -q "^$d" book.txt || echo "glass=$d"; done
echo "provision=jonas ruben copies-robot"; echo "reader=2 3 10"; echo "lend=BFGI"
