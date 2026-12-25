# Each person does their work, and nobody gets anything else from root
visudo -c 2>&1 | grep -qi "error" && { echo "There is a mistake in the rules of sudo. «visudo -c» says in which file and line."; exit 1; }
b=/etc/lantern/banner.txt; keep=$(mktemp); cp -p $b "$keep"
back() { cat "$keep" > $b; rm -f "$keep"; }
for p in leo nina; do
  runuser -u $p -- bash -c "echo 'Written by $p' >> $b" 2>/dev/null; tail -1 $b | grep -q "Written by $p" || { back; echo "$p has to write the text of the entrance, and cannot change banner.txt."; exit 1; }
done
back
for p in tom mia ada; do runuser -u $p -- test -w $b && { echo "$p can change the text of the entrance too, and that is only for leo and nina."; exit 1; }; done
rm -f /var/backups/lantern/*.tgz
runuser -u tom -- sudo -n /usr/local/sbin/save-orders >/dev/null 2>&1; ls /var/backups/lantern/*.tgz >/dev/null 2>&1 || { echo "Tom cannot make the copy of the orders with: sudo /usr/local/sbin/save-orders"; exit 1; }
runuser -u ada -- sudo -n /usr/local/sbin/station restart website >/dev/null 2>&1 || { echo "Ada cannot start the website again, and her rule was right."; exit 1; }
for p in leo nina tom mia ada; do for c in bash "/usr/bin/nano $b" "nano /etc/shadow" "sudoedit /etc/shadow" "tar -cf /tmp/x /etc/shadow" "tar -czf /var/backups/lantern/x.tgz /srv/orders" "cat /etc/shadow" "less /etc/passwd" "chmod 777 /etc" "station stop website"; do
  sudo -n -l -U $p $c >/dev/null 2>&1 && { echo "$p can still ask root for this: ${c}. Is it needed for the work that NOTES.txt says?"; exit 1; }
done; done
echo "Two people write the text, Tom makes the copy, Ada starts the website, and root does nothing else for them."
