cd ~/devices
echo "ghost=$(grep -v -w -F -f people.txt inventory.csv | tail -n +2 | cut -d, -f1)"
echo "read=$(strings nina.img | grep 'password' | sed 's/.*password //')"
echo "isolate=$(grep -B 1 'came by email' watcher.txt | head -1 | cut -d' ' -f2)"
echo "phone=SWKBL"
echo "leak=$(grep -E 'ES[0-9]{22}' outgoing.log | grep -v invoice | cut -d' ' -f2)"
echo "trap=$(grep passwords-old files.log | grep -v ' backup ' | cut -d' ' -f2)"
# These are worked out from the lesson, not from the machine.
echo "xdr=VXEXE"
echo "family=TCNFP"
echo "canary=BEH"
