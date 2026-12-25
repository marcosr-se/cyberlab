# The list that everybody reads: signed by the authority, with the lost one and its reason, and without the ones that are fine
C=/home/student/keys/company; s=$(cat /run/lab/serial); lost=$(cat /run/lab/lost)
openssl crl -in $C/company.crl -noout -CAfile /run/lab/middle.crt 2>&1 | grep -q 'verify OK' || { echo "company/company.crl is not a list signed by the authority of Lantern. Make it again with -gencrl."; exit 1; }
openssl crl -in $C/company.crl -noout -text > /tmp/lab-crl
if ! grep -qE "Serial Number: 0*$s\$" /tmp/lab-crl; then
  if awk -F'\t' -v s="$s" '$4 == s && $1 == "R"' $C/index.txt | grep -q .; then echo "It is revoked in the book of the authority, but the published list does not say so yet. Make the list again."
  else echo "The certificate of the lost key is still valid."; fi
  rm -f /tmp/lab-crl; exit 1
fi
grep -A4 -E "Serial Number: 0*$s\$" /tmp/lab-crl | grep -q 'Key Compromise' || { echo "It is in the list. But the reason is missing or it is another one: whoever reads it has to know that the key was lost. (To correct it, take the R of its line in index.txt... or press Restart, and do it with -crl_reason.)"; rm -f /tmp/lab-crl; exit 1; }
for f in $C/issued/*.crt; do
  n=$(openssl x509 -in "$f" -noout -serial | cut -d= -f2)
  [ "$n" != "$s" ] && grep -qE "Serial Number: 0*$n\$" /tmp/lab-crl && { echo "The lost one is in the list. But $(basename "$f" .crt) is there too, and nothing was wrong with it: that website is down now."; rm -f /tmp/lab-crl; exit 1; }
done
rm -f /tmp/lab-crl; echo "The list says that the certificate of $lost is not valid any more, and why. The others go on working."
