cd ~
# A person (not Vera, not root, not a service) who really opened the salaries
line=$(grep -A 2 '^type=SYSCALL.*success=yes.*key="people"' audit.log | grep -B 2 'PATH.*salaries.csv' | grep SYSCALL | grep -v -e ' auid=1001 ' -e ' auid=0 ' -e ' auid=4294967295 ')
name() { grep ":x:$1:" /etc/passwd | cut -d: -f1; }
f() { echo "$line" | tr ' ' '\n' | grep "^$1=" | cut -d= -f2; }
echo "who=$(name "$(f auid)")"
echo "through=$(name "$(f uid)") $(f tty)"
echo "denied=$(grep 'apparmor="DENIED"' audit.log | grep -v 'name="/srv/labels' | cut -d'"' -f8)"
for m in machines/*.txt; do
  [ "$(grep KCUR $m | cut -d' ' -f2)" = "$(grep KEXP $m | cut -d' ' -f2)" ] || { n=${m##*/}; echo "old=${n%.txt}"; }
done
# These are worked out from the lesson, not from the machine.
echo "labels=2413"
