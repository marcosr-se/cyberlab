cd ~/memory
echo "order=BDCA"
vol -f memory.raw windows.pstree | tail -n +5 | sed 's/^\** *//' > ~/tree.txt
x=$(grep ProgramData ~/tree.txt | cut -f1); echo "impostor=$x"
vol -f memory.raw windows.pslist | cut -f1 | tail -n +5 > ~/listed.txt
h=$(vol -f memory.raw windows.psscan | tail -n +5 | cut -f1,3,10 | grep -v -w -F -f ~/listed.txt | grep 'N/A'); echo "hidden=$(echo "$h" | cut -f2)"
a=$(vol -f memory.raw windows.netscan | grep -w "$(echo "$h" | cut -f1)" | cut -f5 | sort -u); echo "talks=$a"
echo "secret=$(strings memory.raw | grep -F "$a" | grep -o 'password=.*' | cut -d= -f2 | sort -u)"
echo "service=$(vol -f memory.raw windows.svcscan | cut -f7,10 | grep ProgramData | cut -f1)"
v=$(vol -f memory.raw windows.malware.malfind | grep 'MZ header' | cut -f1); echo "region=$v"
sha256sum files/* | cut -d' ' -f1 > ~/hashes.txt; echo "family=$(grep -F -f ~/hashes.txt known.csv | cut -d, -f2)"
