#!/bin/bash
set -e
H=/home/student; cd $H
W=$(mktemp -d)
rnd() { od -An -N"$1" -tx1 /dev/urandom | tr -d ' \n'; }

echo "Dear operator: the lamp must stay on all night. $(rnd 8)" > letter.txt
lab-answer hash "$(sha256sum letter.txt | cut -d' ' -f1)"

mkdir downloads
for n in map radio sensor lamp clock; do { echo "Program $n, version 1"; rnd 200; echo; } > downloads/$n.bin; done
(cd downloads && sha256sum ./*.bin | sed 's# \./# #' > SHA256SUMS)
bad=$(shuf -n1 -e map radio sensor lamp clock)
sed -i '1s/version 1/version 1 /' downloads/$bad.bin
lab-answer tampered "$bad.bin"

lab-flag encoded | base64 > secret.b64

pass=$(shuf -n1 -e copper violet walnut saffron)-$(shuf -i 100-999 -n1)
lab-flag safe | openssl enc -aes-256-cbc -pbkdf2 -salt -out safe.enc -pass "pass:$pass"
echo "The password of safe.enc is: $pass" > password-note.txt

openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out my-private.pem 2>/dev/null
openssl pkey -in my-private.pem -pubout -out my-public.pem
lab-flag letter | openssl pkeyutl -encrypt -pubin -inkey my-public.pem -out for-me.enc

mkdir orders
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out "$W/boss.pem" 2>/dev/null
openssl pkey -in "$W/boss.pem" -pubout -out orders/boss-public.pem
echo "Turn the lamp off at 23:00." > orders/a.txt
echo "Open the gate for the truck at 02:00." > orders/b.txt
echo "Paint the door red." > orders/c.txt
good=$(shuf -n1 -e a b c)
for x in a b c; do
  if [ $x = "$good" ]; then openssl dgst -sha256 -sign "$W/boss.pem" -out orders/$x.sig orders/$x.txt
  else echo "another text $x" | openssl dgst -sha256 -sign "$W/boss.pem" -out orders/$x.sig; fi
done
lab-answer genuine "$good"

openssl req -x509 -newkey rsa:2048 -nodes -keyout "$W/k.pem" -out website.crt -days $(shuf -i 800-3000 -n1) -subj "/CN=shop.lantern.example" 2>/dev/null
lab-answer year "$(date -d "$(openssl x509 -in website.crt -noout -enddate | cut -d= -f2)" +%Y)"

# ivan's own home, for SSH
ivan=$(shuf -n1 -e maple cedar birch aspen)-$(shuf -i 100-999 -n1)
echo "ivan:$ivan" | chpasswd
echo "While I am on holiday, water my plants. My password on this machine: $ivan" > ivan-note.txt
lab-flag login > /home/ivan/message.txt
chown ivan:ivan /home/ivan/message.txt; chmod 600 /home/ivan/message.txt
ssh-keygen -A >/dev/null

mkdir vault
printf 'Door 1: 4471\nGenerator code: 2268\nSafe: 90-35-12\n' | base64 > vault/codes.b64
rm -rf "$W"
chown -R student:student $H; chmod 755 $H $H/vault; chmod 644 vault/codes.b64; chmod 600 my-private.pem
