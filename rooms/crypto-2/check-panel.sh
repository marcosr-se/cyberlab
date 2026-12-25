# A visitor who only knows the root: both names, the whole chain, a new key and a sensible life
P=/home/student/keys/panel; R=/run/lab/root.crt; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
timeout 5 openssl s_client -connect localhost:8443 -servername panel.lantern.example -showcerts -CAfile $R < /dev/null > "$T/all" 2>/dev/null
grep -q 'BEGIN CERT' "$T/all" || { echo "The panel does not answer at port 8443. Look with: panel-tls restart"; exit 1; }
openssl x509 -in "$T/all" -out "$T/first" 2>/dev/null
n=$(grep -c 'BEGIN CERT' "$T/all")
openssl x509 -in "$T/first" -noout -checkend 0 >/dev/null || { echo "The panel still shows a dead certificate. Is the new one in panel/panel.crt, and did you restart it?"; exit 1; }
openssl x509 -in "$T/first" -noout -subject | grep -q 'Websites' && { echo "The first certificate of the file is the one in the middle. First goes the one of the panel."; exit 1; }
openssl verify -CAfile $R -untrusted /run/lab/middle.crt "$T/first" >/dev/null 2>&1 || { echo "The certificate is alive, but the authority of Lantern has not signed it."; exit 1; }
[ "$n" -lt 2 ] && { echo "The panel sends only its own certificate. A visitor who does not know the middle one cannot follow the signatures."; exit 1; }
grep -q 'Verify return code: 0 (ok)' "$T/all" || { echo "The certificates do not follow each other up to the root: $(grep -m1 'Verify return code' "$T/all")"; exit 1; }
for name in panel status; do
  openssl x509 -in "$T/first" -noout -checkhost $name.lantern.example | grep -q 'does match' || { echo "The certificate is not valid for $name.lantern.example. All the names go in subjectAltName."; exit 1; }
done
openssl x509 -in "$T/first" -noout -pubkey > "$T/pub"; cmp -s "$T/pub" /run/lab/old.pub && { echo "Everything answers. But the key is still the old one: make a new one."; exit 1; }
openssl x509 -in "$T/first" -noout -checkend $((201 * 86400)) >/dev/null && { echo "This certificate lives for more than 200 days. If the key is lost, that is a very long time."; exit 1; }
m=$(stat -c %a $P/panel.key); case $m in 600|400) ;; *) echo "Other people of this machine can read panel/panel.key ($m)."; exit 1;; esac
echo "The panel is back: two names, the whole chain, a new key, and only its owner can read it."
