cd /home/student/keys
echo "next=$(for f in company/issued/*.crt; do echo "$(date -d "$(openssl x509 -in $f -noout -enddate | cut -d= -f2)" +%s) $(basename $f .crt)"; done | sort -n | head -1 | cut -d' ' -f2)"
openssl pkey -in found/old-settings.txt -pubout > /tmp/solve.pub
echo "lost=$(for f in company/issued/*.crt; do openssl x509 -in $f -noout -pubkey | cmp -s - /tmp/solve.pub && basename $f .crt; done)"
rm -f /tmp/solve.pub
echo "phone=b"; echo "ways=BCA"; echo "houses=THKE"; echo "quantum=BE"
echo "which=ABCA"; echo "level=DTRFV"
