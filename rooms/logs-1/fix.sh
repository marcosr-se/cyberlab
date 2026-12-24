cat > /home/student/brute.sh <<'T'
#!/bin/bash
for ip in $(grep Accepted "$1" | grep -oE 'from [0-9.]+' | cut -d' ' -f2 | sort -u); do
  n=$(grep 'Failed password' "$1" | grep -c "from $ip ")
  if [ "$n" -ge 10 ]; then echo "$ip"; fi
done
T
chown student:student /home/student/brute.sh
