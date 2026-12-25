#!/bin/bash
# Three disks and the papers of the office. gen.py invents the papers. Nothing in them is real.
set -e
H=/home/student; D=$H/devices; A=$(mktemp)
python3 /lab/gen.py $D > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer ghost "$(got ghost)"
lab-answer read "$(got read)"
lab-answer isolate "$(got isolate)"
lab-answer leak "$(got leak)"
lab-answer trap "$(got trap)"
got read > /run/lab/word

# The disk of Nina, as it is. The other two, encrypted: without the key, what is behind the beginning is only noise
truncate -s 8M $D/nina.img; mke2fs -q -t ext2 -d $D/.nina $D/nina.img; rm -rf $D/.nina
disk() { # FILE, and then its passwords, one for each slot
  local f=$1 first=$2; shift 2
  dd if=/dev/urandom of=$f bs=1M count=20 status=none
  printf %s "$first" | cryptsetup luksFormat -q --type luks2 --pbkdf pbkdf2 --pbkdf-force-iterations 1000 --key-file - $f
  for p in "$@"; do printf %s "$p" > /run/lab/new; printf %s "$first" | cryptsetup luksAddKey -q --pbkdf pbkdf2 --pbkdf-force-iterations 1000 --key-file - $f /run/lab/new; done; rm -f /run/lab/new
}
word() { echo "$(shuf -n1 -e violet tundra pepper canvas)-$(shuf -n1 -e river window ladder orbit)-$(shuf -i 100-999 -n1)"; }
omar=$(word); rescue=$(shuf -i 100000-999999 -n4 | paste -sd-)
disk $D/omar.img lantern-setup "$omar" "$rescue"; printf '%s\n%s\n' "$omar" "$rescue" > /run/lab/omar; chmod 600 /run/lab/omar /run/lab/word
disk $D/vera.img lantern-setup "$(word)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
