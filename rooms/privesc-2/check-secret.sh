# The old password opens nothing, and nobody reads it any more
word=$(cat /run/lab/word); f=$(cat /run/lab/file); hash=$(getent shadow root | cut -d: -f2)
case $hash in '!'*|'*'*) ;; *) perl -e 'exit(crypt($ARGV[0], $ARGV[1]) eq $ARGV[1] ? 0 : 1)' "$word" "$hash" && { echo "The password of the file is still the one of root. Whoever has read it, has it."; exit 1; } ;; esac
for p in ada leo nina tom mia; do runuser -u $p -- grep -qs "$word" "$f" && { echo "The password is a new one, but $p can still read the old file. Old passwords help to guess the new ones."; exit 1; }; done
runuser -u mia -- test -r /etc/lantern/stock.conf || { echo "Now nobody can read /etc/lantern/stock.conf, and that file was right."; exit 1; }
echo "The password of the file does not open anything, and nobody can read it."
