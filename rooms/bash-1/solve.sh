cd ~
echo 'quotes=$name'
echo "door=$(for i in $(seq 1 500); do ./door $i && echo $i; done)"
echo "missing=$(while read -r p; do [ -d "/srv/badges/$p" ] || echo "$p"; done < people.txt)"
