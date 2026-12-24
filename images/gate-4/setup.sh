#!/bin/bash
# gen.py invents the case and prints its answers. Nothing in it is real.
set -e
H=/home/student; C=$H/weekend; W=$(mktemp -d); A=$W/answers; mkdir "$W/files"
python3 /lab/gen.py "$C" "$W/files" > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
echo "To do on Saturday: 1) log in 2) customers 3) leave the door open. $(lab-flag usb)" > "$W/files/todo.txt"
touch -d "2026-12-04 18:$(shuf -i 10-59 -n1)" "$W/files/todo.txt"
truncate -s 8M "$C/usb.img"; mkfs.fat -n BLUE "$C/usb.img" >/dev/null
mcopy -m -i "$C/usb.img" "$W"/files/* ::/; mdel -i "$C/usb.img" ::/todo.txt ::/list.txt; chmod 444 "$C/usb.img"
lab-answer link "$(got link)"
lab-answer victim "$(got victim)"
lab-answer utc "$(got utc)"
lab-answer server "$(got server)"
lab-answer order "$(got order)"
lab-answer left "$(got left)"
rm -rf "$W" /lab/gen.py
chown -R student:student $H
