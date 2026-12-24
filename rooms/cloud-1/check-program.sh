# As the student: the program does its work of every day, and of the first day of the month.
cd /home/student/labels 2>/dev/null || { echo "I cannot find the folder ~/labels."; exit 1; }
[ -f settings.ini ] && [ -f labels.py ] || { echo "~/labels needs its two files, labels.py and settings.ini."; exit 1; }
out=$(python3 labels.py --month 2>&1) || { echo "The program does not work: $(grep -v '^$' <<< "$out" | tail -2 | head -1)"; exit 1; }
grep -q "labels printed: [0-9]" <<< "$out" || { echo "The program runs, but it does not print any label. Has settings.ini lost its line «orders»?"; exit 1; }
grep -q "I am user/" <<< "$out" && { echo "The program works, but with the long key that is in its settings. If the machine has its role, take the key out of the file."; exit 1; }
grep -q "I am assumed-role/labels/" <<< "$out" || { echo "The program works, but it does not use the role «labels»: $(head -1 <<< "$out")"; exit 1; }
grep -v '^ *#' settings.ini | grep -qE 'NKEY|^ *secret *= *[^ ]' && { echo "The program uses the role, but the old key is still written in settings.ini."; exit 1; }
exit 0
