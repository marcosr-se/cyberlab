cd ~
echo "kernel=b"
echo "walls=c"
echo "predict=yes"
# each layer, in order, looking for a file that a later one deletes
mkdir -p image && tar -xf shop-image.tar -C image
for layer in $(python3 -c 'import json; print(*json.load(open("image/manifest.json"))[0]["Layers"])'); do
  name=$(tar -tf "image/$layer" | grep '\.key$' | grep -v '\.wh\.')
  [ -n "$name" ] && mkdir -p opened && tar -xf "image/$layer" -C opened && echo "secret=$(grep -o 'FLAG{.*}' "opened/$name")"
done
awk '{print $3, $5}' night/last-night.log | sort -u > ran.txt
while read -r line; do grep -q "$line" night/programs.txt || echo "odd=$(echo "$line" | awk '{print $2}')"; done < ran.txt
echo "cyberlab=NET_ADMIN"
