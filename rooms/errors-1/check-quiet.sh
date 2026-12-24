T=http://localhost; D=/srv/site/visits; L=/var/log/site/error.log; P=$(mktemp)
no() { echo "$*"; exit 1; }
# ask ADDRESS …: leaves the whole answer in $P, and its status in $code
ask() { curl -s -i -m 10 "$@" > "$P"; code=$(head -1 "$P" | cut -d' ' -f2 | tr -d '\r'); [ -n "$code" ] || no "The site does not answer. Is it running? Look at what restart-site says."; }
talks() { grep -qE 'Exception|\.java|Cannot (invoke|parse)|For input string|No file for|/srv/site|/status|java\.(base|lang|nio)' "$P"; }
text() { sed '1,/^.\{0,1\}$/d; /^<style>/d; /^<title>/d; s/<[^>]*>/ /g' "$P"; }

# Normal use first
good=; n=0
for d in $(seq 31); do
  read -r hour places < "$D/$d.txt" || continue
  case "$places" in ''|*[!0-9]*) continue;; esac
  ask "$T/visit?day=$d"
  [ "$code" = 200 ] && grep -q "$hour" "$P" && grep -q ">$places<" "$P" || no "The page of day $d does not show its hour and its places. The site must keep working."
  good=$d; n=$((n + 1)); [ $n = 6 ] && break
done
[ -n "$good" ] || no "I cannot find any good file in $D."
ask $T/; [ "$code" = 200 ] || no "The front page does not work."

# Values that nobody imagined: the visitor's mistake
for v in day=soon day= dia=$good day=-1 day=0 day=32 day=99 day=1.5 day=99999999999 day=%20 'day=%3Ci%3Esoon%3C/i%3E'; do
  ask "$T/visit?$v"
  talks && no "/visit?$v still shows what is inside: the visitor can read the exception, or a part of it."
  case $code in
    400|404|422) ;;
    5??) no "/visit?$v answers $code. The visitor has written something impossible, so it is a 400 and not our failure.";;
    *) no "/visit?$v answers $code. The visitor has written something impossible: say so, with a 400.";;
  esac
  grep -q '<i>soon' "$P" && no "Your page repeats what the visitor wrote, exactly as it is. Leave it out."
  [ "$(text | wc -w)" -ge 3 ] || no "/visit?$v answers $code, but it does not say what is wrong. Write a clear text for the visitor."
done

# Our own mistakes: a day that exists, and a file that is damaged or lost
cp -p "$D/$good.txt" "$P.day"; trap 'cp -p "$P.day" "$D/$good.txt"; rm -f "$P"*' EXIT
for damage in rubbish lost empty; do
  case $damage in rubbish) echo "x x" > "$D/$good.txt";; lost) rm -f "$D/$good.txt";; empty) : > "$D/$good.txt";; esac
  before=$(wc -l < $L); ask "$T/visit?day=$good"
  tail -n +$((before + 1)) $L > "$P.log.$damage"; cp -p "$P.day" "$D/$good.txt"
  talks && no "I have damaged a file of the site to see what happens, and the visitor can read the exception, or a part of it."
  case $code in 5??) ;; *) no "I have damaged the file of day $good and the site answers $code. The visitor asked well, so it is our failure: 500.";; esac
  grep -q Exception "$P.log.$damage" || no "The visitor sees nothing, and that is right. But $L does not say what has failed either, and the team needs it."
  text | tr -c 'A-Za-z0-9_.:-' '\n' | sed 's/[.:]*$//' | grep . | sort -u > "$P.words.$damage"
done
# The reference is what one page has and the others do not, and it must be in the log of that same failure.
for pair in "rubbish lost" "lost empty" "empty rubbish"; do
  set -- $pair; found=
  for w in $(comm -23 "$P.words.$1" "$P.words.$2"); do grep -qwF -- "$w" "$P.log.$1" && found=$w; done
  [ -n "$found" ] || no "I have made the site fail three times, and I cannot match the page with the log. Each failure needs its own number, the same on the page and in $L."
done
# The other pages
for d in x=1 user=admin password=x; do ask -d $d $T/login; talks && no "The page /login still shows an exception when a value is missing. Repair the place where every page that fails ends."; done
echo "The visitor gets a short answer, and the team finds the detail in the log with the same number."
