d=/root/evidence
[ -d $d ] || { echo "There is no folder /root/evidence."; exit 1; }
[ -f $d/hashes.txt ] || { echo "hashes.txt is missing."; exit 1; }
want=$(cat /run/lab/helper.sha)
f=$(cd $d && sha256sum -- * 2>/dev/null | grep "^$want" | sed 's/^[0-9a-f]* *//' | head -1)
[ -n "$f" ] || { echo "I do not see an exact copy of the strange program in the folder."; exit 1; }
[ -f $d/auth.log ] && grep -q "Accepted password" $d/auth.log || { echo "The copy of auth.log is missing."; exit 1; }
# With «sha256sum *», the second time hashes.txt is in its own list, and that line can never match.
(cd $d && grep -v ' hashes\.txt$' hashes.txt | sha256sum -c - >/dev/null 2>&1) || { echo "The hashes do not match the files. Calculate them inside the folder, after you copy the files."; exit 1; }
for x in "$f" auth.log; do grep -q "$(sha256sum "$d/$x" | cut -d' ' -f1)" $d/hashes.txt || { echo "hashes.txt does not have the hash of $x."; exit 1; }; done
echo "Two copies, with their hashes, and they match. Now you can touch the machine."
