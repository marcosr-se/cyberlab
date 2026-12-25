f=/etc/pam.d/common-password; c=/etc/security/pwquality.conf
q=$(grep -n -E '^password[[:space:]]+\S.*pam_pwquality\.so' $f | head -1); u=$(grep -n -E '^password[[:space:]]+\S.*pam_unix\.so' $f | head -1)
[ -n "$u" ] || { echo "The line of pam_unix.so is not there any more. Without it nobody can change a password."; exit 1; }
grep -q -E '^password[[:space:]]+requisite[[:space:]]+pam_deny\.so' $f || { echo "The line of pam_deny.so has to stay: it says no when nobody else has said yes."; exit 1; }
[ -n "$q" ] || { echo "Nobody looks at the new password yet: pam_pwquality.so is still turned off."; exit 1; }
[ "${q%%:*}" -lt "${u%%:*}" ] || { echo "pam_pwquality.so looks at the password after pam_unix.so has saved it. It has to go before."; exit 1; }
[[ $q =~ password[[:space:]]+(requisite|required)[[:space:]] ]] || { echo "pam_pwquality.so gives its opinion, and nobody has to listen to it. It has to be requisite."; exit 1; }
[[ $u == *use_authtok* ]] || { echo "pam_unix.so asks for the password again, and that one has not passed the filter. It needs use_authtok."; exit 1; }
[[ $q == *enforcing=0* ]] || grep -q -E '^[[:space:]]*enforcing[[:space:]]*=[[:space:]]*0' $c && { echo "With enforcing = 0 the filter only complains, and accepts the password."; exit 1; }
echo "seven green lamps on the stairs" | pwscore >/dev/null 2>&1 || { echo "A good long password is refused too. Try it with pwscore, and read why."; exit 1; }
n=$(sed -n -E 's/^[[:space:]]*minlen[[:space:]]*=[[:space:]]*([0-9]+).*/\1/p' $c | tail -1)
[[ $q =~ minlen=([0-9]+) ]] && n=${BASH_REMATCH[1]}
[ "${n:-8}" -ge 12 ] || { echo "The filter is there, but it accepts a password of ${n:-8} characters. The guide says 12."; exit 1; }
[ "$n" -le 20 ] || { echo "$n characters at least? They will write it on a piece of paper. Between 12 and 20."; exit 1; }
echo "First the filter, then the one that saves it, and both of them talk about the same password."
