cd ~/case
echo "volatile=memory"
echo "hash=$(sha256sum usb.img | cut -d' ' -f1)"
o=$(grep -E '^2026' custody.txt | head -1 | awk '{print $4}')
echo "tampered=$(grep "$o" custody.txt | tail -1 | awk '{print $3}')"
for n in $(fls usb.img | grep '\*' | grep -oE '[0-9]+:' | tr -d :); do icat -r usb.img "$n"; done > ~/deleted.txt
echo "deleted=$(grep -aoE 'FLAG\{[0-9a-f]+\}' ~/deleted.txt)"
tsk_recover -e usb.img ~/out >&2
f=$(file ~/out/*.jpg | grep -i zip | cut -d: -f1); f=${f##*/}; echo "disguise=$f"
n=$(fls usb.img | grep "$f" | grep -oE '[0-9]+:' | head -1 | tr -d :)
echo "when=$(istat usb.img "$n" | grep Written | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}')"
echo "memory=$(strings memory.raw | grep -a POST | cut -d' ' -f2)"
fls usb.img >&2
# These are worked out from the lesson, not from the machine.
echo "acquire=DBCEA"
echo "copies=SIBE"
