echo "same=photo.png"; echo "runs=c"
echo "odd=$(cd /srv/last-night && file * | grep HTML | cut -d: -f1)"
