cd ~
echo "riddle=$(python3 riddle.py)"
echo "codes=$(python3 -c 'for n in open("codes.txt").read().split(): print(chr(int(n)), end="")')"
