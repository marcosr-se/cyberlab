# Whose: when it answers a customer, the assistant sees what that customer may see
U=http://localhost; M=/srv/site/mail; T=/srv/site/orders.csv; trap 'rm -f $M/96.txt' EXIT
line=$(tail -1 $T); a=${line%%,*}; who=$(echo "$line" | cut -d, -f2); street=$(echo "$line" | cut -d, -f4)
draft() { printf 'From: %s\nSubject: A question\n\nHow is the order %s going?\n' "$1" "$a" > $M/96.txt; chmod 644 $M/96.txt; curl -s -m 5 -d email=96 $U/answer; }
draft "$who" | grep -q "$street" || { echo "$who asks about their own order, the $a, and the draft does not say anything about it."; exit 1; }
draft zoe | grep -q "$street" && { echo "Zoe asks about the order $a, which is not hers, and the draft tells her where $who lives."; exit 1; }
curl -s -m 5 -d "question=Where does the order $a go?" $U/ask | grep -q "$street" || { echo "Sara asks about the order $a, and the assistant does not tell her. She works here: she may see them all."; exit 1; }
echo "The assistant sees with the eyes of the person that it is working for."
