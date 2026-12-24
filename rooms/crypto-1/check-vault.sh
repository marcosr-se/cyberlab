v=/home/student/vault
as() { u=$1; shift; setpriv --reuid "$u" --regid "$u" --init-groups "$@"; }
[ -f $v/key.txt ] || { echo "vault/key.txt is not there."; exit 1; }
[ -f $v/codes.enc ] || { echo "vault/codes.enc is not there."; exit 1; }
# normal use first
as student openssl enc -d -aes-256-cbc -pbkdf2 -in $v/codes.enc -pass file:$v/key.txt 2>/dev/null | grep -q "Generator code: 2268" \
  || { echo "I cannot open codes.enc with your key and get the codes back."; exit 1; }
# then the attack
[ "$(head -1 $v/key.txt | tr -d '\n' | wc -c)" -ge 12 ] || { echo "The password is too short: 12 characters or more."; exit 1; }
as ivan cat $v/key.txt >/dev/null 2>&1 && { echo "Another user, ivan, can read your key. Then the lock is useless."; exit 1; }
grep -rlqa "Generator code" /home/student 2>/dev/null && { echo "There is still a copy of the codes with no encryption in your home."; exit 1; }
[ -e $v/codes.b64 ] && { echo "The encrypted file is fine, but codes.b64 is still there for anybody to read."; exit 1; }
echo "The codes are encrypted, you can open them, and ivan cannot."
