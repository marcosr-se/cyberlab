cd /home/student/devices || exit 1
opens() { printf %s "$1" | cryptsetup open --test-passphrase --key-file - "$2" 2>/dev/null; }
cryptsetup isLuks omar.img || { echo "omar.img is not an encrypted disk any more. Press Reset, and begin again."; exit 1; }
n=0; while read -r p; do opens "$p" omar.img && n=$((n + 1)); done < /run/lab/omar
[ $n = 2 ] || { echo "Omar, or the rescue key, cannot open this disk any more. Press Reset: only one slot had to go."; exit 1; }
opens lantern-setup omar.img && { echo "The password that all the laptops share still opens the disk of Omar."; exit 1; }
echo "Only Omar and the rescue key open it."
