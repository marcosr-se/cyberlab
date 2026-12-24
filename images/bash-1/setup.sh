#!/bin/bash
set -e
H=/home/student
sensors=(wind rain light pressure humidity)
for i in $(seq 400); do
  s=${sensors[$((RANDOM % 5))]}
  [ $((RANDOM % 6)) = 0 ] && echo "ERROR $s" || echo "INFO $s"
done > $H/station.log

# a door that only says yes or no, through its exit code
n=$(shuf -i 120-480 -n1); salt=$RANDOM$RANDOM
sum=$(printf '%s' "$salt$n" | sha256sum | cut -d' ' -f1)
cat > $H/door <<T
#!/bin/bash
# Opens with the right number between 1 and 500. It says nothing: look at its exit code.
[ "\$(printf '%s' "$salt\$1" | sha256sum | cut -d' ' -f1)" = "$sum" ]
T
chmod 755 $H/door
lab-answer door "$n"

# everybody has a badge folder, except one
mapfile -t people < <(shuf -e "Ada Ruiz" "Bruno Vega" "Carla Mora" "Diego Sanz" "Elena Gil" "Farid Amin" "Greta Holm" "Hugo Paz" "Iris Leal" "Jon Azpi" "Karim Saadi" "Lola Prieto")
printf '%s\n' "${people[@]}" > $H/people.txt
for p in "${people[@]:1}"; do mkdir -p "/srv/badges/$p"; done
shuf -o $H/people.txt $H/people.txt
lab-answer missing "${people[0]}"
chown -R student:student $H
