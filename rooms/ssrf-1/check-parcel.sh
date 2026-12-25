# The parcel: only our partner, and never an address that the visitor chooses
U=http://localhost; L=/var/log/site/outgoing.log; touch $L; from=$(wc -l < $L)
link=$(curl -s -m 5 $U/ | grep -o '/parcel?[^"]*1042' | head -1)
[ -n "$link" ] && curl -s -m 5 "$U$link" | grep -q 'Parcel 1042: on its way' || { echo "In the front page there has to be a link to the parcel 1042, and it has to say that it is on its way."; exit 1; }
other=${link/1042/77}; curl -s -m 5 "$U$other" | grep -q 'Parcel 77: on its way' || { echo "Mia looks for her parcel, the 77, and she does not see where it is."; exit 1; }
name=$(echo "$link" | sed 's/.*?\([a-z]*\)=.*/\1/')
for a in http://192.168.1.20/ http://localhost:9000/ http://parcels.example@192.168.1.20/ http://parcels.example.my-lamps.example/ http://my-lamps.example/parcels.example/ "http://192.168.1.20/?parcels.example/track/1042" http://photos.example/lamp.png; do
  for p in from "$name"; do curl -s -m 5 -o /dev/null -G --data-urlencode "$p=$a" $U/parcel; done
  tail -n +$((from + 1)) $L | grep -v ' 192.0.2.44 ' | grep -q . && { echo "Somebody writes $a in the address of the page of the parcel, and the shop goes there."; exit 1; }
done
for a in ../track/77 "77/../../track/5" "77?x=1" "7 7" abc ""; do [ "$(curl -s -m 5 -o /dev/null -w '%{http_code}' -G --data-urlencode "$name=$a" $U/parcel)" != 500 ] || { echo "Somebody writes «${a}» as the number of a parcel, and the page fails."; exit 1; }; done
echo "The page of the parcel only talks to our partner."
