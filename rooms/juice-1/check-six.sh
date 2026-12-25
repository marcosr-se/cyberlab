# At least six solved, and not all of the same kind
all=$(curl -s -m 10 http://localhost/api/Challenges/ | sed 's/},{/}\n{/g')
[ -n "$all" ] || { echo "The shop does not answer. Wait ten seconds, and try again."; exit 1; }
done=$(echo "$all" | grep '"solved":true'); n=$(echo "$done" | grep -c '"key"'); kinds=$(echo "$done" | grep -o '"category":"[^"]*"' | sort -u | wc -l)
[ "$n" -ge 6 ] || { echo "The shop says that you have solved $n. You need six."; exit 1; }
[ "$kinds" -ge 3 ] || { echo "You have solved $n, but they are of $kinds kinds. Try something from another room: you need three."; exit 1; }
echo "$n solved, of $kinds different kinds."
