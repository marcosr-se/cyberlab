# The program: tomorrow somebody will leave something in the folder again
U=http://localhost; P=/srv/site/public; code() { curl -s -m 5 -o /dev/null -w '%{http_code}' "$U/$1"; }
T=lab-check; mkdir -p "$P/$T" "$P/.$T"; trap 'rm -rf "$P/$T" "$P/.$T" "$P/.$T.txt"' EXIT
for f in a.html a.txt a.png; do echo hello > "$P/$T/$f"; done
for f in a.html~ a.html.old a.txt.bak a.sql a.csv a.zip a.env a A.JAVA .hidden.txt; do echo hello > "$P/$T/$f"; done
echo hello > "$P/.$T/config"; echo hello > "$P/.$T/a.txt"; echo hello > "$P/.$T.txt"; chmod -R a+rX "$P/$T" "$P/.$T" "$P/.$T.txt"
for f in "" lamps.html manuals/lamp.txt photos/lamp.png robots.txt $T/a.html $T/a.txt $T/a.png; do [ "$(code "$f")" = 200 ] || { echo "The shop does not give /$f any more. Pages, photos in PNG and texts have to go on working."; exit 1; }; done
for f in $T $T/; do [ "$(code $f)" = 404 ] || { echo "Somebody asks for a folder that has no page, and the shop shows what is inside it."; exit 1; }; done
for f in .$T/config .$T/a.txt .$T.txt $T/.hidden.txt; do [ "$(code $f)" = 404 ] || { echo "Somebody leaves a hidden file or folder in public, one that begins with a dot, and the shop gives it."; exit 1; }; done
for f in a.html~ a.html.old a.txt.bak a.sql a.csv a.zip a.env a A.JAVA; do [ "$(code $T/$f)" = 404 ] || { echo "Tomorrow somebody leaves the file ${f/a./copy.} in public, and the shop gives it. Is it a page, a photo or a text?"; exit 1; }; done
echo "The shop only gives what a shop has to give."
