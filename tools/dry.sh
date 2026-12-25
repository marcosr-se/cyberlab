#!/bin/bash
# Quick rehearsal without Docker, for the rooms whose case is invented by a gen.py:
#   tools/dry.sh room-id …      generates the case several times, solves it and tries the checks.
# It does not replace "npm run verify": here the tools are the ones of this computer.
cd "$(dirname "$0")/.." || exit 1
T=$(mktemp -d "${TMPDIR:-/tmp}/dry.XXXXXX"); trap 'rm -rf "$T"' EXIT
mkdir "$T/bin"; bad=0
# On a Mac, python3 is a launcher of Xcode that writes messages of its own. Use the real one.
printf '#!/bin/bash\nexec "%s" "$@"\n' "$(python3 -c 'import sys; print(sys.executable)' 2>/dev/null)" > "$T/bin/python3"
# On the machine the checks become the student. Here they only drop those arguments.
printf '#!/bin/bash\nwhile [[ $1 == --* ]]; do case $1 in --init-groups) shift;; *) shift 2;; esac; done\nexec "$@"\n' > "$T/bin/setpriv"
printf '#!/bin/bash\nshift\nexec "$@"\n' > "$T/bin/timeout"
printf '#!/bin/bash\nexit 0\n' > "$T/bin/chown"
printf '#!/bin/bash\nexec /usr/bin/mktemp "$@" "%s/tmp.XXXXXX"\n' "$T" > "$T/bin/mktemp"
cat > "$T/bin/munpack" <<'P'
#!/usr/bin/env python3
import email, sys
for f in sys.argv[1:]:
    for p in email.message_from_binary_file(open(f, "rb")).walk():
        if p.get_filename(): open(p.get_filename(), "wb").write(p.get_payload(decode=True))
P
# The little that the rooms ask exiftool for: show some data of a photo or a PDF, or take all of it out of a photo.
cat > "$T/bin/exiftool" <<'P'
#!/usr/bin/env python3
import re, shutil, sys
files = [a for a in sys.argv[1:] if not a.startswith("-")]; tags = [a[1:].lower() for a in sys.argv[1:] if a.startswith("-")]
for f in files:
    b = open(f, "rb").read(); found = {}
    if "all=" in tags:
        if "overwrite_original" not in tags: shutil.copy(f, f + "_original")
        while b[2:4] == b"\xff\xe1": b = b[:2] + b[4 + int.from_bytes(b[4:6], "big"):]
        open(f, "wb").write(b); continue
    if b[:2] == b"\xff\xd8":
        from PIL import Image
        e = Image.open(f).getexif(); g = e.get_ifd(0x8825)
        if 315 in e: found = {"Camera Model Name": e[272], "Artist": e[315]}
        if 2 in g: found["GPS Position"] = ", ".join("%d deg %d' %.2f\" %s" % (*g[k], g[k - 1]) for k in (2, 4))
    else: found = {k.decode(): v.decode() for k, v in re.findall(rb"/(Author|Creator|Title) \((.*?)\)", b)}
    rows = [(k, v) for k, v in found.items() if not tags or k.replace(" ", "").lower() in tags]
    if len(files) > 1 and rows: print("========", f)
    for k, v in rows: print(f"{k:32}: {v}")
P
chmod +x "$T"/bin/*; export PATH="$T/bin:$PATH"
export PYTHONPATH="$(python3 -m site --user-site)"   # HOME changes below, and with it the libraries of the user
for id in "$@"; do export PATH="$PWD/images/$id:$PATH"
  dir=$(sed -n 's|.*python3 /lab/gen.py $H/\([a-z0-9-]*\).*|\1|p' "images/$id/setup.sh")
  for i in 1 2 3 4 5; do
    H=$T/$id-$i; mkdir "$H"
    python3 "images/$id/gen.py" "$H/$dir" | sort > "$H/.want" || bad=1
    HOME=$H bash -c 'cd ~ && bash -s' < "rooms/$id/solve.sh" 2> "$H/.err" | sort > "$H/.got"
    # Some answers are always the same and gen.py does not print them: the unit test already looks at those.
    cut -d= -f1 "$H/.want" | while read -r k; do grep "^$k=" "$H/.got"; done > "$H/.same"; mv "$H/.same" "$H/.got"
    if ! cmp -s "$H/.want" "$H/.got"; then bad=1; echo "$id: different answers"; diff "$H/.want" "$H/.got"; head -5 "$H/.err"; fi
  done
  run() { sed "s|/home/student|$H|g" "$1" | HOME=$H bash -s; }
  if ls "rooms/$id"/check-*.sh >/dev/null 2>&1; then
    for c in "rooms/$id"/check-*.sh; do run "$c" > /dev/null 2>&1 && { bad=1; echo "$id: $c says yes before the fix"; }; done
    run "rooms/$id/fix.sh" || bad=1
    for c in "rooms/$id"/check-*.sh; do run "$c" || { bad=1; echo "$id: $c says no after the fix"; }; done
  fi
  echo "$id: rehearsed"
done
exit $bad
