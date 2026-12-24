cd ~/samples
echo "static=static"
echo "server=$(grep '^X=' update.sh | cut -d'"' -f2 | base64 -d | grep SERVER | sed 's|.*//||; s|/.*||')"
{ grep -E '^(key|settings)' invoice.py; echo 'print("".join(chr(n ^ key) for n in settings))'; } > ~/mine.py
echo "config=$(python3 ~/mine.py | sed 's/server=//; s/;.*//')"
echo "mutex=$(strings -a viewer.bin | grep '^Global')"
