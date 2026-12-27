cd ~/audit
# both locks open for any account: the folder where NTFS says Modify and the share does not stop it
for f in $(grep ',NTFS,Authenticated Users,Modify' permissions.csv | grep Shares | cut -d, -f1 | awk -F'\\' '{print $3}'); do grep -E "Shares.$f,Share,(Everyone|Authenticated Users),(Change|Full Control)" permissions.csv > /dev/null && echo "share=$f"; done
echo "uac=b"
for s in $(grep ',LocalSystem,' services.csv | cut -d, -f2); do grep -q "^C:.$s,NTFS,Authenticated Users,Modify" permissions.csv && echo "service=$s"; done
diff november.csv december.csv | grep '^>' | cut -c3- > .new
echo "drift=$(cut -d, -f1 .new | sort -u | wc -l | tr -d ' ')"
for c in $(cut -d, -f1 .new | sort -u); do grep ",$c," requests.csv | grep -qE 'Defender|antivirus|Remote|Administrator|Tamper' || echo "nobody=$c"; done
rm -f .new
echo "rule=ACB"
echo "old=$(grep ",$(tail -1 smb1-audit.csv | cut -d, -f4)," devices.csv | cut -d, -f1)"
# These are worked out from the lesson, not from the machine.
echo "state=2132"
echo "lists=BC1"
