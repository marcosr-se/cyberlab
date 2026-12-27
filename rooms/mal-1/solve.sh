cd ~/samples
echo "static=static"
echo "server=$(grep '^X=' update.sh | cut -d'"' -f2 | base64 -d | grep SERVER | sed 's|.*//||; s|/.*||')"
grep '^key' invoice.py > ~/mine.py; grep '^settings' invoice.py >> ~/mine.py; echo 'print("".join([chr(n ^ key) for n in settings]))' >> ~/mine.py
echo "config=$(python3 ~/mine.py | sed 's/server=//; s/;.*//')"
echo "mutex=$(strings viewer.bin | grep '^Global')"
# These are worked out from the lesson, not from the machine.
echo "paper=BC"
