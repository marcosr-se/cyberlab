cd ~
echo "hash=$(sha256sum letter.txt | cut -d' ' -f1)"
echo "tampered=$(cd downloads && sha256sum -c SHA256SUMS 2>/dev/null | grep FAILED | cut -d: -f1)"
echo "encoded=$(base64 -d secret.b64)"
pass=$(grep -oE '[a-z]+-[0-9]+$' password-note.txt)
echo "safe=$(openssl enc -d -aes-256-cbc -pbkdf2 -in safe.enc -pass "pass:$pass")"
echo "letter=$(openssl pkeyutl -decrypt -inkey my-private.pem -in for-me.enc)"
for x in a b c; do (cd orders && openssl dgst -sha256 -verify boss-public.pem -signature $x.sig $x.txt 2>/dev/null | grep -q OK) && echo "genuine=$x"; done
echo "year=$(openssl x509 -in website.crt -noout -dates | grep notAfter | grep -oE '20[0-9]{2}')"
# ssh only takes a password from a person, or from the program that SSH_ASKPASS names.
ask=$(mktemp); printf '#!/bin/sh\necho "%s"\n' "$(grep -oE '[a-z]+-[0-9]+$' ivan-note.txt)" > "$ask"; chmod 700 "$ask"
echo "login=$(SSH_ASKPASS=$ask SSH_ASKPASS_REQUIRE=force ssh -n -o StrictHostKeyChecking=no -o LogLevel=ERROR ivan@target cat message.txt)"
rm "$ask"
echo "keys=CABC"; echo "chat=B24"
