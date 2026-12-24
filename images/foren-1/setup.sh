#!/bin/bash
# gen.py invents the case and prints its answers. Nothing in it is real.
set -e
H=/home/student; C=$H/case; W=$(mktemp -d); A=$W/answers; mkdir "$W/files"
python3 /lab/gen.py "$C" "$W/files" > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
flag=$(lab-flag deleted)

# A USB stick: a FAT disk of 8 MB inside a file. Deleting on it only frees the space, as on a real one.
usb=$C/usb.img
truncate -s 8M "$usb"; mkfs.fat -n LANTERN "$usb" >/dev/null
echo "Meeting point: the old lighthouse, Sunday at 07:00. Bring the list. $flag" > "$W/files/plan.txt"
touch -d "2026-12-20 19:$(shuf -i 10-59 -n1)" "$W/files/plan.txt"
mcopy -m -i "$usb" "$W"/files/* ::/
mdel -i "$usb" ::/plan.txt ::/shopping.txt
lab-answer hash "$(sha256sum "$usb" | cut -d' ' -f1)"
chmod 444 "$usb"

lab-answer tampered "$(got tampered)"
lab-answer disguise "$(got disguise)"
lab-answer when "$(got when)"
lab-answer memory "$(got memory)"
rm -rf "$W" /lab/gen.py
chown -R student:student $H
