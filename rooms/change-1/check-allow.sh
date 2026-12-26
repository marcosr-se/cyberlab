cd /home/student/change || exit 1
no() { echo "$1"; exit 1; }
addr() { grep "^$1," machines.csv | cut -d, -f2; }
old=$(addr orders-db); new=$(addr orders-db-new)
rules=$(sed 's/#.*//' allow.txt | awk 'NF {print $1, $2, $3, $4, $5}' | sed 's/ *$//')
while read -r w a b p more; do
  [ "$w" = allow ] && [ -n "$p" ] && [ -z "$more" ] || no "This line needs the word allow and three more: from, to, port. It says: $w $a $b $p $more"
  [[ " $a $b $p " == *" any "* ]] && no "'any' opens the machine to everybody. The list has to say who."
done <<< "$rules"
o=$(grep -wF "$old" <<< "$rules"); [ "$(sort -u <<< "$o" | wc -l)" -eq 7 ] || no "The seven lines of the old machine have to stay as they were. Without them there is no way back."
w=$(sed "s/$old/$new/" <<< "$o")
while read -r r; do grep -qxF "$r" <<< "$rules" || no "Something that worked with the old machine does not get through with the new one. Look at denied.log."; done <<< "$w"
while read -r r; do grep -qxF "$r" <<< "$o"$'\n'"$w" || no "This line opens something that nobody had before: $r"; done <<< "$rules"
echo "All that worked with the old machine works with the new one, and nobody else has come in with it."
