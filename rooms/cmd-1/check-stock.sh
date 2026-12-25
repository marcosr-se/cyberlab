# The stock: the same answers as before, for honest texts and for strange ones
U=http://localhost
stock() { curl -s -m 5 -w '\n%{http_code}' -G --data-urlencode "what=$1" $U/stock; }
lines() { stock "$1" | grep '; [0-9]' | sed 's/.*<pre>//; s/<\/pre>.*//' ; }
is() { got=$(lines "$1"); [ "$got" = "$2" ] || { echo "Somebody looks for «$1», and the page shows: ${got:-nothing}    It should show: ${2:-nothing}"; exit 1; }; }
is gauge "Rain gauge; 9"
is LAMP "$(grep -i lamp /srv/site/stock.csv)"
is "reading lamp" "Reading lamp; 12"
is potato ""
is "1.5" "Lamp for tents, 1.5 V; 8"
for what in "compass; cat /srv/site/stock.csv" "gauge App.java" '$(echo gauge)' "gauge & echo x; 1" "-v potato" "-e gauge" "w.nd" "o*"; do is "$what" ""; done
for what in "-v" "*" "'" "["; do
  [ "$(stock "$what" | tail -1)" = 200 ] || { echo "The page fails when somebody looks for: $what    The answer should be that there is nothing."; exit 1; }
  is "$what" ""
done
echo "The page finds what is there, and no text makes it do another thing."
