#!/bin/bash
# Quick rehearsal without Docker, for the rooms whose machine is a website in Java:
#   tools/dry-site.sh room-id …      starts the site, solves the room, and tries the checks before and after the fix.
#   tools/dry-site.sh -k room-id     the same, and leaves you inside it to try things (curl, restart-site).
#   DRY_JARS="a.jar b.jar" …         for a machine that has more libraries, such as a database.
# There is no network: the site and curl talk through files. It does not replace "npm run verify".
# setup.sh runs here with the bash of this computer: on a Mac that is 3.2, without "declare -A".
cd "$(dirname "$0")/.." || exit 1
keep=; [ "$1" = -k ] && { keep=1; shift; }
if ! java -version >/dev/null 2>&1; then
  J=$(ls -d "$HOME"/Library/Java/JavaVirtualMachines/*/Contents/Home 2>/dev/null | head -1); export PATH="$J/bin:$PATH"
fi
unset JAVA_TOOL_OPTIONS
bad=0
for id in "$@"; do
  T=$(mktemp -d "${TMPDIR:-/tmp}/site.XXXXXX"); mkdir -p "$T"/{bin,srv/site,log,lab,run,lib,home,wire}
  export DRY=$T DRY_WIRE=$T/wire
  # The paths of the machine, moved into the folder of the rehearsal
  move() { /usr/bin/sed "s|/srv/|@T/srv/|g; s|/var/log/site|@T/log|g; s|/usr/local/lib/lab|@T/lib|g; s|/run/lab|@T/run|g; s|/lab/|@T/lab/|g; s|/home/|@T/home/|g; s|/root|@T/home|g; s|/tmp/|@T/|g; s|@T|$T|g"; }
  for f in "images/$id"/*; do [ -f "$f" ] && move < "$f" > "$T/lab/${f##*/}"; done
  cp "$T"/lab/*.{java,csv,txt,json} "$T/srv/site/" 2>/dev/null
  sed 's|^\( *\)HttpServer server = .*|\1Dry.serve(this::answer);|; /^ *server\./d' images/base/Web.java | move > "$T/lib/Web.java"; for j in Json Table Card Street; do move < "images/base/$j.java" > "$T/lib/$j.java"; done
  for j in $DRY_JARS; do unzip -qo "$j" -d "$T/lib"; done
  for j in "images/$id"/*.java; do [ "${j##*/}" = App.java ] || move < "$j" > "$T/lib/${j##*/}"; done     # the libraries of that room
  cp tools/dry/Dry.java "$T/lib/"; javac --release 17 -d "$T/lib" "$T"/lib/*.java || exit 1
  py=$(python3 -c 'import sys; print(sys.executable)')
  { echo "#!$py"; tail -n +2 tools/dry/curl; } > "$T/bin/curl"
  tool() { cat > "$T/bin/$1"; }
  tool lab-flag <<< $'#!/bin/bash\nf="FLAG{$(od -An -N6 -tx1 /dev/urandom | tr -d \' \\n\')}"; echo "$1=$f" >> $DRY/run/answers; echo "$f"'
  tool lab-answer <<< $'#!/bin/bash\necho "$1=$2" >> $DRY/run/answers'
  tool shuf <<P
#!$py
import random, sys
a = sys.argv[1:]; n = None; echo = rng = False; rest = []
while a:
    x = a.pop(0)
    if x == "-n": n = int(a.pop(0))
    elif x.startswith("-n"): n = int(x[2:])
    elif x == "-e": echo = True
    elif x == "-i": rng = a.pop(0)
    elif x.startswith("-i"): rng = x[2:]
    else: rest.append(x)
l = [str(i) for i in range(int(rng.split("-")[0]), int(rng.split("-")[1]) + 1)] if rng else rest if echo else (open(rest[0]) if rest else sys.stdin).read().splitlines()
random.shuffle(l); print(*l[:n], sep="\n")
P
  # GNU sed: -i without an ending, and \n in the replacement
  tool sed <<P
#!$py
import os, sys
a = [x.replace("\\\\n", "\\\\\\n") if x[:1] in "s/0123456789" and not os.path.exists(x) else x for x in sys.argv[1:]]
if "-i" in a: a.insert(a.index("-i") + 1, "")
os.execv("/usr/bin/sed", ["sed"] + a)
P
  tool install <<< $'#!/bin/bash\na=(); while [ $# -gt 0 ]; do case $1 in -o|-g) shift 2;; *) a+=("$1"); shift;; esac; done; exec /usr/bin/install "${a[@]}"'
  tool mktemp <<< $'#!/bin/bash\nexec /usr/bin/mktemp "$@" "$DRY/tmp.XXXXXX"'
  tool chown <<< $'#!/bin/bash\nexit 0'
  tool timeout <<< $'#!/bin/bash\nshift; exec "$@"'
  tool setpriv <<< $'#!/bin/bash\nwhile [[ $1 == --* ]]; do case $1 in --init-groups) shift;; *) shift 2;; esac; done; exec "$@"'
  tool restart-site <<< $'#!/bin/bash
o=$(mktemp -d); javac --release 17 -d "$o" -cp "$DRY/lib" "$DRY/srv/site/App.java" || { echo "It does not compile, so the site was NOT restarted."; exit 1; }
[ -f "$DRY/pid" ] && kill "$(cat "$DRY/pid")" 2>/dev/null; rm -f "$DRY/wire/up"
(cd "$DRY/srv/site" && exec java -XX:TieredStopAtLevel=1 -cp "$DRY/lib" App.java) >> "$DRY/log/error.log" 2>&1 & echo $! > "$DRY/pid"
for _ in $(seq 100); do [ -e "$DRY/wire/up" ] && { echo "Site restarted with your changes."; exit 0; }; sleep 0.1; done
echo "The site is not answering."; tail -5 "$DRY/log/error.log"; exit 1'
  chmod +x "$T"/bin/*
  OLD=$PATH; export PATH=$T/bin:$PATH
  say() { [ "$1" = ok ] || bad=1; printf '  %-4s %s\n' "$1" "$2"; }
  run() { move < "$1" | (cd "$T/home" && HOME=$T/home bash -s) 2> "$T/err"; }
  echo "$id"
  bash -e "$T/lab/setup.sh" || say FAIL "setup.sh"
  restart-site > "$T/out" || { say FAIL "the site starts"; cat "$T/out"; }
  if [ -n "$keep" ]; then cd "$T/home" && HOME=$T/home bash --norc -i; kill "$(cat "$T/pid")"; exit; fi
  for c in "rooms/$id"/check-*.sh; do [ -e "$c" ] || continue; o=$(run "$c") && say FAIL "${c##*/} says yes before the fix: $o" || say ok "${c##*/} says no before the fix: $o"; done
  for s in solve.sh solve-target.sh; do [ -e "rooms/$id/$s" ] && run "rooms/$id/$s"; done > "$T/got"
  while IFS='=' read -r k v; do g=$(grep "^$k=" "$T/got" | cut -d= -f2-); [ "$g" = "$v" ] && say ok "$k" || { say FAIL "$k: got $g, expected $v"; cat "$T/err"; }; done < "$T/run/answers"
  [ -e "rooms/$id/fix.sh" ] && { o=$(run "rooms/$id/fix.sh") || { say FAIL "fix.sh: $o"; cat "$T/err"; }; }
  for c in "rooms/$id"/check-*.sh; do [ -e "$c" ] || continue; o=$(run "$c") && say ok "${c##*/} says yes after the fix: $o" || say FAIL "${c##*/} says no after the fix: $o"; done
  kill "$(cat "$T/pid")" 2>/dev/null; export PATH=$OLD; rm -rf "$T"
done
exit $bad
