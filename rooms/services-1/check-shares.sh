# The guests lose "office" and keep "catalogue". Nina, with her password, works as always
testparm -s /etc/samba/smb.conf >/dev/null 2>&1 || { echo "smb.conf has a mistake. This says where: testparm -s"; exit 1; }
for _ in 1 2 3 4 5 6; do smbclient -N //localhost/catalogue -c ls 2>/dev/null | grep -q prices && break; sleep 0.5; done
smbclient -N //localhost/catalogue -c ls 2>/dev/null | grep -q prices || { echo "The screen of the shop window cannot read the folder \"catalogue\" any more. Is the service running? station list"; exit 1; }
smbclient -N //localhost/office -c ls 2>/dev/null | grep -q deliveries && { echo "A guest, without a name, still opens the folder \"office\". Did you restart the service? station restart shares"; exit 1; }
useradd -M lab-visitor 2>/dev/null; printf 'visitor-1\nvisitor-1\n' | smbpasswd -s -a lab-visitor >/dev/null 2>&1
smbclient -U lab-visitor%visitor-1 //localhost/office -c ls 2>/dev/null | grep -q deliveries && open=1
smbpasswd -x lab-visitor >/dev/null 2>&1; userdel lab-visitor 2>/dev/null
[ -n "$open" ] && { echo "Guests are out. But anybody with an account in this machine opens \"office\", even if they are not of the office. One line is missing."; exit 1; }
nina() { smbclient -U "nina%$(cat /run/lab/nina)" //localhost/office -c "$1" 2>/dev/null; }
nina ls | grep -q deliveries || { echo "Nina is of the office, and she cannot open her folder any more. Look at the line \"valid users\"."; exit 1; }
echo test > /tmp/lab-test; nina "put /tmp/lab-test lab-test; rm lab-test" | grep -q NT_STATUS && { echo "Nina can read her folder, but she cannot write in it."; exit 1; }
echo "The guests see the catalogue and nothing else. The office works as always."
