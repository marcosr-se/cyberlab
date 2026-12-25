#!/bin/bash
set -e
H=/home/student/shop; mkdir -p $H
one() { shuf -n1 -e "$@"; }
search=$(one byName byColour byMaker byCode); fine=$(one cheaper sorted); papers=$(one photo manual logo)
pages=$(one hello box opinions); jobs=$(one label small print); orders=$(one see cancel address gift); codes=$(one newCode forgot isGood)
# Each method is written in two ways. The one that has been chosen has the mistake.
for f in /lab/pages/*.java; do
  awk -v bad=" $search $papers $pages $jobs $orders $codes " -v fine="$fine" '
    /^@/ { name = substr($0, 2); sub(/[^A-Za-z].*/, "", name); sign = substr($0, length(name) + 2, 1); line = substr($0, length(name) + 3)
           wrong = index(bad, " " name " ") > 0
           if ((sign == "+" && !wrong) || (sign == "-" && wrong) || (sign == "~" && name == fine) || (sign == "!" && name != fine)) print line
           next }
    { print }' "$f" > "$H/${f##*/}"
done
cp /usr/local/lib/lab/Shop.java /usr/local/lib/lab/Visit.java $H/
if grep -q 'SecureRandom()' $H/Codes.java; then :; else sed -i '/^import java.security.SecureRandom;$/d' $H/Codes.java; fi
chown -R student:student $H
lab-answer doors "$(cat $H/*.java | grep -c 'visit.sent(')"
lab-answer search "$search"; lab-answer fine "$fine"; lab-answer papers "$papers"; lab-answer pages "$pages"
lab-answer jobs "$jobs"; lab-answer orders "$orders"; lab-answer codes "$codes"
