#!/bin/bash
set -e
cd /srv/site
mkdir -p uploads /root/pictures /srv/last-night
while read -r name data; do echo "$data" | base64 -d > "/root/pictures/$name.png"; done < /lab/pictures.txt
P=/root/pictures
cp $P/lamp.png uploads/reading-lamp.png; cp $P/barometer.png uploads/my-barometer.png
cp $P/dog.png uploads/photo.png   # Ada sent her compass with this name on Monday, and Omar his dog on Tuesday
printf '%s\n' "Mia;reading-lamp.png" "Ada;photo.png" "Tom;my-barometer.png" "Omar;photo.png" > photos.csv
chown -R www:www uploads photos.csv
echo '<h1>Hello from a visitor</h1>' > /root/hello.html

# What arrived last night. All of them say that they are PNG.
cd /srv/last-night
pics=(lamp compass dog barometer)
nums=($(shuf -i 1000-9900 -n 24))
for i in $(seq 0 20); do cp "$P/${pics[$((RANDOM % 4))]}.png" "IMG_${nums[$i]}.png"; done
: > "IMG_${nums[21]}.png"                                                        # one that stopped half way
printf '\xff\xd8\xff\xe0\x00\x10JFIF\x00\x01\x01\x00\x00\x48\x00\x48\x00\x00\xff\xd9' > "IMG_${nums[22]}.png"   # somebody changed the ending by hand
odd="IMG_${nums[23]}.png"
printf '<!doctype html>\n<html>\n<title>Lantern Supplies</title>\n<h1>Your session has ended</h1>\n<form action="//lantern-gifts.example/in">Your password again: <input name="p" type="password"></form>\n</html>\n' > "$odd"
chmod 644 ./*
lab-answer odd "$odd"
