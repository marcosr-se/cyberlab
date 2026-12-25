# The photos: the same six, without anything written inside, and without copies beside them
cd /home/student/company/website || { echo "I cannot find the folder company/website."; exit 1; }
for n in reading-lamp storm-lamp compass pocket-compass barometer wall-barometer; do
  [ -s "$n.jpg" ] && [ "$(head -c 2 "$n.jpg" | od -An -tx1 | tr -d ' \n')" = ffd8 ] || { echo "The photo $n.jpg is not there, or it is not a photo any more. The website needs the six."; exit 1; }
  [ -z "$(exiftool -Artist -Model -GPSPosition "$n.jpg" 2>/dev/null)" ] || { echo "Somebody downloads $n.jpg, and they can still read who took it, with which telephone, or where."; exit 1; }
done
for f in * .[!.]*; do case $f in *.jpg|*.html|*.pdf|".[!.]*") ;; *) echo "The photos are clean. But everything in this folder goes to the street tonight, and there is a file that no page needs: $f"; exit 1 ;; esac; done
echo "Six photos, and in them only what you see."
