# The folder: what the pages use is there, and what nobody uses is somewhere else
U=http://localhost; code() { curl -s -m 5 -o /dev/null -w '%{http_code}' "$U/$1"; }
for f in "" lamps.html tools.html contact.html manuals/lamp.txt manuals/compass.txt photos/lamp.png photos/compass.png photos/barometer.png robots.txt; do
  [ "$(code "$f")" = 200 ] || { echo "A page of the shop uses /$f, and it is not there any more. Only what nobody uses has to go."; exit 1; }
done
while read -r f; do
  [ -e "/srv/site/public/$f" ] && { echo "There is still a file in the public folder that no page uses. Look for them again, also the hidden ones. It is in: public/$(dirname "$f" | sed 's/^\.$//')"; exit 1; }
  name=$(basename "$f"); [ -n "$(find /srv/ /root/ -name "$name" 2>/dev/null | head -1)" ] || { echo "The file $name is not in the public folder any more. But it is not in /srv or in /root either. Somebody may need it: move it, and do not delete it."; exit 1; }
done < /srv/.forgotten
grep -q staff /srv/site/public/robots.txt && { echo "The folder staff is not public any more, but robots.txt still tells everybody that it exists."; exit 1; }
echo "In the public folder there is only what is public."
