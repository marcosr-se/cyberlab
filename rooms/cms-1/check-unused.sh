cd /home/student/blog/site/wp-content/plugins || exit 1
for p in $(cat /home/student/blog/switched-on.txt); do [ -f $p/$p.php ] || { echo "$p was switched on, and its files are not there any more. The blog would be broken. Press Reset."; exit 1; }; done
for p in *; do grep -qx "$p" /home/student/blog/switched-on.txt || { echo "$p is not switched on, and its files are still there."; exit 1; }; done
echo "There is only what is used."
