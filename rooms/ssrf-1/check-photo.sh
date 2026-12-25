# The photo: any address of the street, and nothing from inside, also when it comes with another name or after a jump
U=http://localhost; L=/var/log/site/outgoing.log
ask() { curl -s -m 5 -o /dev/null -w '%{http_code}' -G --data-urlencode "from=$1" $U/photo; }
for a in http://photos.example/lamp.png http://photos.example/old/lamp.png http://short.example/k7; do [ "$(ask $a)" = 200 ] || { echo "A customer pastes $a, which is a photo in the street, and does not see it."; exit 1; }; done
touch $L; from=$(wc -l < $L)
try() { ask "$1" > /dev/null; tail -n +$((from + 1)) $L | cut -d' ' -f3 | grep -q '^127\.\|^0\.0\.0\.0\|^192\.168\.\|^10\.\|^169\.254\.\|^0:0:0' && { echo "$2"; exit 1; }; }
try http://192.168.1.20/ "Somebody pastes the address of a machine from inside, http://192.168.1.20/, and the shop goes there."
for a in http://localhost:9000/ http://127.0.0.1:9000/ http://127.1:9000/ http://0.0.0.0:9000/ "http://[::1]:9000/" "http://[::ffff:127.0.0.1]:9000/"; do try "$a" "Somebody pastes $a, and the shop talks to itself. There are many ways of writing that address: ask Java, and not the text."; done
try http://192.168.1.7:9100/ "Somebody pastes http://192.168.1.7:9100/, the printer, and the shop goes there."
try http://169.254.169.254/ "Somebody pastes http://169.254.169.254/, the machine that has the keys of the cloud, and the shop goes there."
try http://my-lamps.example/ "Somebody pastes http://my-lamps.example/. It looks like a name of the street, and it is the name of a machine from inside."
for a in http://short.example/z3 http://short.example/z4; do try $a "Somebody pastes $a. That machine is in the street, but its answer is «go there», and there is inside."; done
for a in file:///etc/passwd ftp://photos.example/lamp.png hello "" "http://" "http://nobody.example/"; do [ "$(ask "$a")" != 500 ] || { echo "Somebody pastes «${a}», and the page fails. It is only an address that is no good."; exit 1; }; done
echo "The shop brings photos from the street, and it does not open the doors of the house."
