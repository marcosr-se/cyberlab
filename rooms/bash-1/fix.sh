cd /home/student
printf '#!/bin/bash\ngrep ERROR "$1" | wc -l\n' > count.sh
cat > worst.sh <<'T'
#!/bin/bash
[ -f "$1" ] || exit 1
grep ERROR "$1" | awk '{print $2}' | sort | uniq -c | sort -nr | head -1 | awk '{print $2}'
T
chown student:student count.sh worst.sh; chmod 755 count.sh worst.sh
