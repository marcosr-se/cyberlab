cd /home/student/devices || exit 1
cryptsetup isLuks vera.img || { echo "I cannot find vera.img as an encrypted disk. Press Reset, and use cryptsetup erase."; exit 1; }
cryptsetup luksDump omar.img | grep -q ': luks2' || { echo "You have erased the keys of omar.img, and Omar was working. Press Reset. This is why you look at the name twice."; exit 1; }
n=$(cryptsetup luksDump vera.img | grep -c ': luks2'); [ "$n" = 0 ] || { echo "The disk of Vera still has $n slots, so somebody can still open it."; exit 1; }
echo "Nobody will ever open it again, not even Vera. Now it can be sold."
