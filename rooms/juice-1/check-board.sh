# The shop itself knows what has been solved
all=$(curl -s -m 10 http://localhost/api/Challenges/ | sed 's/},{/}\n{/g')
[ -n "$all" ] || { echo "The shop does not answer. Wait ten seconds, and try again."; exit 1; }
echo "$all" | grep '"key":"scoreBoardChallenge"' | grep -q '"solved":true' || { echo "The shop says that nobody has opened its Score Board yet."; exit 1; }
echo "You have found the Score Board."
