# Runs as the student, only with what the lesson teaches. Prints task=answer.
cd ~
echo "who=$(whoami)"
echo "where=$(pwd)"
echo "walk=$(cat notes/*/flag.txt)"
echo "hidden=$(grep FLAG .old-operator)"
echo "spaces=$(grep FLAG "read me first.txt")"
echo "grep=$(grep -o 'FLAG{.*}' station.log)"
echo "errors=$(grep ERROR station.log | wc -l)"
echo "top=$(sort visitors.txt | uniq -c | sort -nr | head -1 | grep -o '[a-z]*$')"
echo "find=$(cat "$(find / -name lantern.key 2>/dev/null)")"
